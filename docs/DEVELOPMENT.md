# 开发说明

## 原始结构

这是独立的 macOS 桌面应用，使用系统框架构建，无前端构建链和运行时 Node.js 依赖。开发测试使用 Node.js；可选飞书 CLI 需按官方说明另行安装。

```mermaid
flowchart LR
  UI[HTML / CSS / JavaScript] -->|受控消息桥| Native[Swift / AppKit / WKWebView]
  Native --> Store[本机记录与复盘归档]
  Native --> Vault[AES-GCM 财务保险箱]
  Native --> CLI[飞书官方 CLI / 可选 API]
  Native --> OS[窗口 / Dock / 通知 / 导出]
```

| 路径 | 责任 |
| --- | --- |
| `Native.swift` | 生命周期、窗口、消息桥、私有存储和系统功能 |
| `Integration.swift` | 飞书 CLI、有界进程输出、复盘 Markdown 归档 |
| `FinanceVault.swift` | 财务密码、加密文件、会话锁定和阶段变更 |
| `Export.swift` | 全部记录的 ZIP、JSON 与可阅读文档导出 |
| `web/core.js` | 日期、汇总、筛选和排序的纯逻辑 |
| `web/app.js` | 界面、编辑状态、串行保存与飞书缓存展示 |
| `tests/` | 纯逻辑、故障、模拟接口、加密和导出测试 |
| `scripts/package.sh` | 双架构构建、DMG / ZIP 与校验文件 |

## 构建

需要 macOS 13+、Xcode Command Line Tools；先用 `xcode-select --install` 安装工具。

```sh
zsh build.sh                     # 本机架构
RV_ARCHS="arm64 x86_64" zsh build.sh
```

结果为 `dist/重新定义价值.app`，最低部署系统为 macOS 13，使用临时签名。更换版本时同时更新 `VERSION`、`build.sh` 中的 `CFBundleVersion` 与更新说明。

## 验证

```sh
bash scripts/test.sh --web-only  # Node.js 18+，Mac / Linux
bash scripts/test.sh             # Mac：再执行四组 Swift 测试
```

原生测试使用独立临时目录、虚构账目和本机模拟飞书服务，覆盖分页去重、OAuth 回调、保存失败、CLI 超时、财务加密和完整导出。不要把它们改为读取真实账户或用户数据。

网页预览只用于界面开发：

```sh
python3 -m http.server 8080 --bind 127.0.0.1 --directory web
```

财务解锁、桌面层级、钥匙串和系统通知需在 Mac App 中验证。界面修改要检查窄窗、长文本、中文输入和滚动。

## 保持兼容

保留 `local.zaichang.desktop` 应用标识和 `~/Library/Application Support/在场/` 数据目录。新版本读取旧记录时应保留未知字段；敏感财务不得写回普通 `state.json`。新功能需要实际边界测试，不能只替换示例数据验证。

见[贡献说明](../CONTRIBUTING.md)与[发布步骤](RELEASING.md)。
