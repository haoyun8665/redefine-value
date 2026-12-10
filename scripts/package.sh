#!/bin/zsh
set -euo pipefail
task_root="${0:A:h:h}"
task_destination="${1:-$task_root/dist/release}"
task_version="$(cat "$task_root/VERSION")"
[[ "$task_version" =~ '^[0-9]+\.[0-9]+\.[0-9]+$' ]] || { print -u2 'Invalid VERSION'; exit 2; }
mkdir -p "$task_destination"
task_destination="${task_destination:A}"
task_temporary="$(mktemp -d "$task_destination/.package.XXXXXX")"
task_mount="$task_temporary/mounted"
task_mounted=0
cleanup() {
  if (( task_mounted )); then hdiutil detach "$task_mount" -quiet || return; fi
  rm -rf "$task_temporary"
}
trap cleanup EXIT

task_app="$task_temporary/build/重新定义价值.app"
if [[ -n "${RV_PREBUILT_APP:-}" ]]; then
  ditto "$RV_PREBUILT_APP" "$task_app"
else
  RV_ARCHS="arm64 x86_64" zsh "$task_root/build.sh" "$task_temporary/build"
fi
task_archs="$(lipo -archs "$task_app/Contents/MacOS/Redefine")"
[[ "$task_archs" == *arm64* && "$task_archs" == *x86_64* ]] || { print -u2 'Universal build required'; exit 1; }
codesign --verify --deep --strict "$task_app"
[[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$task_app/Contents/Info.plist")" == "$task_version" ]]
for task_file in index.html app.js core.js style.css; do
  cmp "$task_root/web/$task_file" "$task_app/Contents/Resources/web/$task_file"
done
task_stem="redefine-value-$task_version"
ditto -c -k --sequesterRsrc --keepParent "$task_app" "$task_destination/$task_stem-macos-universal.zip"
python3 "$task_root/scripts/source_archive.py" "$task_destination/$task_stem-source.zip"

mkdir -p "$task_temporary/dmg" "$task_mount"
ditto "$task_app" "$task_temporary/dmg/重新定义价值.app"
ln -s /Applications "$task_temporary/dmg/Applications"
cat > "$task_temporary/dmg/安装说明.txt" <<'NOTICE'
重新定义价值 · Mac 桌面日程与个人工作台

把「重新定义价值.app」拖到 Applications，复制完成后从“应用程序”打开。
需要 macOS 13+，同时支持 Apple Silicon 和 Intel。

当前版本使用临时签名，尚未经过 Apple 开发者签名和公证。
请确认来源并核对 Release 的 SHA256SUMS.txt，按仓库安装指南处理系统提示。
无需关闭系统保护。普通使用无需安装开发工具；飞书连接为可选功能。

升级前先在旧版本“导出全部”备份，再退出旧 App 后替换。
原记录保存在 ~/Library/Application Support/在场/，升级时保留此目录。

项目与完整说明：https://github.com/haoyun8665/redefine-value
NOTICE
hdiutil create -volname "重新定义价值 $task_version" -srcfolder "$task_temporary/dmg" -format UDZO -imagekey zlib-level=9 -ov "$task_destination/$task_stem-macos-universal.dmg"
hdiutil verify -quiet "$task_destination/$task_stem-macos-universal.dmg"
hdiutil attach -quiet -readonly -nobrowse -noautoopen -mountpoint "$task_mount" "$task_destination/$task_stem-macos-universal.dmg"
task_mounted=1
codesign --verify --deep --strict "$task_mount/重新定义价值.app"
[[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$task_mount/重新定义价值.app/Contents/Info.plist")" == "$task_version" ]]
[[ -L "$task_mount/Applications" ]]
cmp "$task_app/Contents/MacOS/Redefine" "$task_mount/重新定义价值.app/Contents/MacOS/Redefine"
for task_file in index.html app.js core.js style.css; do
  cmp "$task_root/web/$task_file" "$task_mount/重新定义价值.app/Contents/Resources/web/$task_file"
done
hdiutil detach "$task_mount" -quiet
task_mounted=0
(
  cd "$task_destination"
  shasum -a 256 "$task_stem-macos-universal.dmg" "$task_stem-macos-universal.zip" "$task_stem-source.zip" > SHA256SUMS.txt
)
print "已验证 Universal App、DMG 内容和源码范围：$task_destination"
