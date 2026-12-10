<p align="center"><img src="assets/AppIcon.png" width="96" alt="重新定义价值 App 图标"></p>

# 重新定义价值 · Redefine Value

**留在 Mac 桌面上的日程与个人工作台。**

把要做的事、推进中的项目和每天的思考，放在同一个随时能看到的小窗里。上方是整月日历，点击一天就展开当天安排；下方是一览、待办、项目、商务、开发、复盘、财务和备忘。飞书日历可以按需连接，本机记录独立保存。

[下载 Mac 安装包](https://github.com/haoyun8665/redefine-value/releases/latest) · [安装指南](docs/INSTALL.md) · [完整使用说明](docs/USAGE.md) · [从源码构建](docs/DEVELOPMENT.md)

macOS 13+ · Apple Silicon / Intel 通用版本 · MIT 开源 · 当前版本 **0.10.28**

## 它解决什么问题

你可能同时在跟进客户、排开发任务、记录项目进展，还想每天留下一点复盘。这个应用把这些内容放回桌面：日历回答“这一天安排了什么”，累计列表回答“还有什么没做完”。

适合个人使用，也适合需要同时推进多个项目的自由职业者、顾问和独立开发者。下载后即可记录工作；连接飞书属于可选功能。

<p align="center"><img src="docs/images/day-details.png" width="500" alt="月历及按时间混排的当天安排，全部为虚构演示数据"></p>
<p align="center"><sub>日程明细示意：蓝色为飞书，红色为本机安排。图中全部为虚构演示数据。</sub></p>

## 下载与安装

| 文件 | 用途 |
| --- | --- |
| [DMG 安装包](https://github.com/haoyun8665/redefine-value/releases/download/v0.10.28/redefine-value-0.10.28-macos-universal.dmg) | 打开后，把 App 拖进 Applications |
| [App ZIP](https://github.com/haoyun8665/redefine-value/releases/download/v0.10.28/redefine-value-0.10.28-macos-universal.zip) | 解压后把 App 放入“应用程序” |
| [源码 ZIP](https://github.com/haoyun8665/redefine-value/releases/download/v0.10.28/redefine-value-0.10.28-source.zip) | 阅读、修改和自行构建 |
| [SHA256SUMS.txt](https://github.com/haoyun8665/redefine-value/releases/download/v0.10.28/SHA256SUMS.txt) | 核对下载文件的完整性 |

1. 下载 DMG，把「重新定义价值.app」拖到右侧 Applications。
2. 从“应用程序”打开，窗口默认出现在桌面右上角。
3. 拖动顶部空白处摆放；设置里可选择桌面模式、普通浮窗或置顶，锁图标用于锁定位置。

运行 App 不需要安装 Xcode、Swift 或 Node.js。当前安装包使用临时签名，尚未经过 Apple Developer ID 签名和公证；遇到系统拦截时请按[安装指南](docs/INSTALL.md)处理，无需关闭系统保护。

## 一天怎么用

1. **安排未来**：先点月历日期，再新增待办。表单和底部快捷输入都使用选中的日期，可以填写时间。
2. **看当天安排**：日程明细只显示所选日期的飞书、本机待办、商务和开发安排，按时间排列；可展开、收起和滚动。
3. **继续推进**：下方各分页累计保留记录。一览把待办、项目、商务、开发、复盘和备忘合在一条时间线上；未完成工作继续显示，完成后自动排到末尾。
4. **记下进展**：单击待办、项目、商务的名称或备注即可编辑；项目和商务右侧显示进度备注，待办右侧显示时间。
5. **留下复盘**：每次“新增”是一条独立记录，写完可以提交、再次修改；同一天可提交多条。
6. **做好备份**：点击“导出全部”，保存包含各模块、历史内容和已缓存日程的 ZIP。

## 八个分页

| 分页 | 放什么 | 主要规则 |
| --- | --- | --- |
| 一览 | 六类工作与个人记录 | 今天到未来；保留类型标签；支持长短列表 |
| 待办 | 有日期、可带时间的具体事项 | 默认选中日期；过期未完成仍保留；完成自动置底 |
| 项目 | 项目名称、日期、进度备注 | 可完成、编辑、归档和恢复 |
| 商务 | 客户、事项、推进状态和备注 | 可查看进展、完成、归档和恢复 |
| 开发 | 所属项目、日期、时间段和开发说明 | 记录计划及验收目标 |
| 复盘 | 每天的总结与思考 | 多条新增、提交、修改、搜索、独立 Markdown 归档 |
| 财务 | 收支、阶段和往来备注 | 密码解锁；阶段推进；加密保存；删除后可恢复 |
| 备忘 | 灵感、资料和临时想法 | 支持换行、自动保存、归档和恢复 |

财务独立显示，不进入一览。收入阶段为“待接洽 → 待交付 → 待结算 → 已结算”；预估营收合计所有收入阶段，实际营收只计已结算收入，均排除支出、归档和已删除账目。它是个人记账与跟进工具。

## 飞书怎么接

1. 按[飞书官方 CLI 说明](https://github.com/larksuite/cli/blob/main/README.zh.md)安装和配置 `lark-cli`。
2. 打开 App 设置，点击“连接飞书 CLI”。
3. 在飞书官方授权页面完成本人日历授权，回到 App 等待同步。

连接后应用每分钟检查日历，也可手动刷新；读取当前月、下个月和正在查看的月份，展示新增、修改、取消和删除的变化。飞书为蓝色，本机为红色。本机记录不会写回飞书。

仅申请 `calendar:calendar:readonly offline_access`；CLI 凭据由官方 CLI 管理。自建应用 API 连接与权限细节见[使用说明](docs/USAGE.md)。同步范围取决于账号可读取的主日历和共享日历，睡眠或退出期间不会同步。

## 数据与隐私

数据保存在本机 `~/Library/Application Support/在场/`。旧目录名用于兼容已有版本，升级时无需迁移。

- 待办、项目、商务、开发、复盘、备忘和日历缓存保存在本机文件中，普通记录不加密。
- 财务使用 AES-256-GCM 加密，密码通过 PBKDF2-HMAC-SHA256 派生密钥；切换分页、收起、闲置或锁屏时锁定。
- 项目不运行工作记录上传服务。飞书连接只访问飞书服务；公开仓库、安装包和演示图不包含个人日程、账目或凭据。
- 完整导出会包含解锁后的明文财务，请自行妥善保管；当前不提供应用内一键导入。忘记财务密码没有恢复后门。

详见[安全与隐私说明](SECURITY.md)。

## 提醒与当前边界

- 支持每日复盘系统提醒，以及已同步飞书日程的提前提醒；送达受 macOS 通知权限、专注模式和休眠影响。
- 待办和开发填写的时间用于展示与排序，不单独创建本机系统提醒。
- 当前只提供 macOS App，未提供 Windows、iOS、Android 或多人协作版。
- 连续编辑合并保存。财务与备忘保存失败会保留窗口，退出前保存失败会取消退出；损坏记录不会当作空数据覆盖。

## 开发与发布

```sh
git clone https://github.com/haoyun8665/redefine-value.git
cd redefine-value
bash scripts/test.sh               # Mac：网页逻辑与四组原生测试
RV_ARCHS="arm64 x86_64" zsh build.sh
zsh scripts/package.sh            # DMG、App ZIP、源码 ZIP、校验文件
```

技术结构为 Swift / AppKit / WKWebView 与原生 HTML、CSS、JavaScript。网页端处理界面与列表，Swift 负责窗口、私有文件、钥匙串、财务加密、飞书读取、通知与导出。

[开发说明](docs/DEVELOPMENT.md) · [发布步骤](docs/RELEASING.md) · [更新记录](CHANGELOG.md) · [贡献说明](CONTRIBUTING.md) · [MIT 许可证](LICENSE)
