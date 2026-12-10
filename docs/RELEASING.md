# 发布步骤

## 准备版本

1. 更新 `VERSION`、`build.sh` 的构建号、`CHANGELOG.md`。
2. 为此版本补充 `docs/releases/<版本号>.md`，同步 README 中的下载地址。
3. 在 Mac 执行 `bash scripts/test.sh`，确认所有测试通过。
4. 执行 `zsh scripts/package.sh`，检查产物和私密数据排除结果。

## 产物

默认生成到 `dist/release/`：

| 文件 | 内容 |
| --- | --- |
| `redefine-value-<版本>-macos-universal.dmg` | App、Applications 快捷入口、中文安装说明 |
| `redefine-value-<版本>-macos-universal.zip` | 可直接解压的 Universal App |
| `redefine-value-<版本>-source.zip` | 源码、文档、资源、测试和构建脚本 |
| `SHA256SUMS.txt` | 三个压缩或镜像文件的 SHA-256 |

打包脚本会构建两种架构、检查签名、验证 DMG，再重新只读挂载检查其中的 App、版本号及源码资源一致性。源码压缩只收录明确的项目目录，排除本机状态、缓存、账目、Token、私钥、Git 元数据和开发产物。

## 在 GitHub 发布

把已验证源码提交到此独立仓库。Release 标签使用 `v<版本号>`，例如 `v0.10.28`，并固定到已检查的提交。

先创建 Draft Release，上传上述四个产物，核对文件名、大小和哈希后再发布。发布后的说明应包含产品用途、系统要求、安装方式、飞书可选连接、签名状态及本次验证范围。

已有版本不要静默覆盖；修复后递增版本重新发布。发布产物仍为临时签名时，要在 README 和 Release 明确标记，不能写成已获得 Apple 签名或公证。

## 可选：GitHub Actions 自动打包

仓库包含手动触发的 `Publish Mac release` 工作流。先将版本标签推送到 GitHub，再在 Actions 中选择此工作流，填写与 `VERSION` 一致的标签。工作流将重新测试、构建、检查安装包，先创建草稿并上传文件，再发布。它仅对本仓库申请 `contents: write`，使用 GitHub 提供的临时 Token，无需把个人 Token 写进仓库。已有同名 Release 会拒绝覆盖。
