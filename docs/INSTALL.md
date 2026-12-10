# 安装「重新定义价值」

## 下载前

需要 macOS 13 或更新系统。一个 Universal 安装包同时支持 Apple Silicon 和 Intel Mac；运行 App 不需要开发工具，也不要求连接飞书。

从本仓库的 [Releases](https://github.com/haoyun8665/redefine-value/releases/latest) 下载 `.dmg`。同页提供 App ZIP、源码 ZIP 和 `SHA256SUMS.txt`。

## 第一次安装

1. 双击 DMG。
2. 把「重新定义价值.app」拖到 Applications 图标。
3. 等待复制完成，推出安装磁盘。
4. 到“应用程序”打开 App。

窗口默认在右上角。可拖动顶部空白处；设置中选择桌面模式、普通浮窗或始终置顶，再按需锁定位置。

## macOS 拦截时

当前发布包使用临时签名，尚未完成 Apple Developer ID 签名和公证，因此系统可能提示无法验证开发者。

先确认文件来自本仓库的 Release，并核对 SHA-256：

```sh
shasum -a 256 redefine-value-0.10.28-macos-universal.dmg
```

与 Release 中 `SHA256SUMS.txt` 的同名条目比较。确认来源后，可尝试在 Finder 右键 App → 打开；若系统仍拦截，在“系统设置 → 隐私与安全性”中处理刚才的 App 提示。具体按钮以系统版本为准。不要关闭 Gatekeeper 或系统完整性保护。

## 升级已有版本

先在旧 App 使用“导出全部”保存一份备份，再选择菜单栏“退出重新定义价值”。按安装步骤用新版替换“应用程序”中的同名 App。原有数据继续保存在 `~/Library/Application Support/在场/`，替换 App 不需要删除这个目录。

## 最小化、关闭与退出

- 顶部减号或 Command-M：最小化，Dock 图标保留，点击图标恢复。
- 关闭窗口：应用仍在后台，Dock 和菜单栏可唤回。
- 菜单栏退出或 Command-Q：先保存再退出，Dock 图标消失；保存失败时取消退出并提示。

## 删除 App

退出后，将 App 移到废纸篓即可。本机数据不会随 App 自动删除；保留它可以在重新安装后继续使用。需要处理记录时先备份，再自行管理上述数据目录。
