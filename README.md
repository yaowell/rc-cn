# RemoteCompanion 5.0.0 中文汉化（外挂式）

对应上游：https://github.com/saihgupr/remotecompanion  **tag v5.0.0**

---

## 一、这版做了什么

在 4.7.0 汉化的基础上，按 4.8.0 → 5.0.0 的源码差量补齐新文案，原生界面与网页界面仍用同一套术语。

数据对照：

| 项目 | 4.7.0 | 本次 5.0.0 |
|---|---|---|
| 精确映射 | 2048 条 | **2774 条** |
| 动态正则（带 %@ / %ld 的运行时拼接串） | 203 条 | **305 条** |
| Web UI | 4.7.0 汉化页 | **按 5.0.0 新页重做** |

本次新增覆盖的主要是 4.8–5.0.0 的这些模块：

- **规则（Rules）**：触发条件、执行方式（代替 / 另外）、命令规则与日志规则、规则编辑器
- **RC 助手（RC Assistant）**：`rc ask` / `rc chat` / 网页端对话、例程（Routines）、默认音乐播放器、允许解锁
- **从菜单选择（Choose from Menu）**、**身份验证（Authenticate）**、锁屏 / 主屏条件
- **链式触发器**、**多指手势（2–5 指）**、位置触发器
- **App 菜单项**、**Holiday Mode**、**What's New / 版本历史**、**Test Kit 覆盖与报告**
- **iOS Tweaks 新增开关**（锁屏时保持音频、隐藏辅助触控按钮、移除控制中心顶部空隙等）
- **网页端**：规则页、助手面板、Test Kit、变量 / 手势管理、Safari 历史记录、亮度步进、撤销重做等

### 1.1 5.0.0 首版发出去之后补的修订

| 问题 | 原因 | 修法 |
|---|---|---|
| 带 `%@` / `%ld` 的文案整批退成英文 | 生成器把「格式串 → 正则模板」的模板取自英文 key，译文没参与 | `fmt_to_regex(key, value)` 改为用译文生成 `{0} {1}` 模板 |
| 5.0 表里 15 条带引号的文案匹配不上 | 上次写表时把 `"` 写成了 `\"`，运行时对不上 | 表里的转义统一还原成真字符（`\"` → `"`、`\n` → 换行） |
| 长句被短前缀规则啃成半中半英（如 "Run a trigger when…" → "运行 a trigger when…"、"Open the address…" → "打开 the address…"） | 4.7 基础表里 `^Open (.+)$`、`^Run (.+)$`、`^Swipe (.+)$` 这类规则无限长 | 全部收紧成 30 字以内、且不含句点的短标题才套用 |
| 基础表里 54 条规则模板只剩 `{0}`（会把整句截剩一个词，如 "Trigger Icons" → "Icons"） | 4.7 表的历史遗留 | 逐条补上真正的译文 |
| 多指手势列表显示 "Tap / Swipe Left …"、弹窗显示 "2 Fingers" | 运行时是 `Finger %@`、`%ld Fingers` 拼出来的 | 补齐 9 种手势 + 2~5 指的组合译文 |
| 截图里那几段长说明、iOS Tweaks 页脚、备份页说明留英文 | 旧扫描脚本把 >220 字的串和带引号的串过滤掉了 | 扫描条件放宽到 600 字并修正转义，补齐全部漏项 |

---

## 二、交付文件

```
rc-cn/
├── RemoteCompanionCN.x      ← 翻译表 + 运行时 Hook（Theos 唯一要编的源文件）
├── Makefile                 ← 已配好 rootless / roothide
├── control                  ← 包信息（Version: 500）
├── RemoteCompanionCN.plist  ← 注入范围
├── layout/
│   ├── DEBIAN/postinst      ← 安装时把汉化网页覆盖到本体目录
│   └── Library/Application Support/RemoteCompanionCN/rc_webui.html  ← 5.0.0 汉化版网页
├── .github/workflows/build.yml  ← 推上去自动出 deb（macos runner + Theos）
└── gen/
    ├── gen.py               ← 翻译表生成器（可重复跑）
    └── data/
        ├── tables_base.json ← 4.4.0 基础表（1012 + 107）
        ├── cn470.json       ← 4.7.0 新增的翻译（1325 条，含网页端）
        └── cn500.json       ← 5.0.0 新增/修订的翻译（870 条）
```

> 注：`gen.py` 之前生成字典用的是 `[@` … `] copy]`，不是合法的 Objective-C 写法（仓库里已提交的 `.x` 是手改过的 `@{` … `};`）。本次已一并修成 `@{` … `};`，`python3 gen/gen.py` 可以直接跑出能编译的文件。

---

## 三、怎么编译

### 方式 A：GitHub Actions（推荐，不用本地装环境）

1. 把目录推到你的仓库（保持 `.github/workflows/build.yml` 在根目录）
2. Actions 里手动跑一次 `build`，或者打个 `v*` tag
3. 产物在 Actions 的 artifact 里：`remote-companion-cn-debs`
   （rootless 与 roothide 两个 deb）

### 方式 B：本地 Theos

```bash
export THEOS=~/theos
make package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=rootless
```

需要：Theos（含 `iPhoneOS16.5.sdk`）、`ldid`、`dpkg`。
产物在 `packages/com.saihgupr.remotecompanioncn_500_iphoneos-arm64.deb`。

---

## 四、安装与验证

1. 先确保本体 RemoteCompanion **5.0.0** 已装好
2. 装这个 deb，然后 `killall -9 SpringBoard`（或 respring）
3. 打开 RC 的设置界面，应该是中文
4. 浏览器打开 `<iPhone IP>:8080` 的 Web UI，也应该是中文

Web UI 是安装时用 `postinst` 覆盖到 `Library/Application Support/RemoteCompanion/rc_webui.html` 的，不接管文件所有权。**本体一旦升级，网页会回到英文，重装这个包即可恢复**（原生界面不受影响，因为走运行时 Hook）。

卸载：

```bash
dpkg -r com.saihgupr.remotecompanioncn
```

---

## 五、机制说明（为什么是外挂而不是改源码）

- 原生界面：`RCCNTranslate()` 挂在 UILabel / UITextField / UITextView / UIButton / UIBarButtonItem / UIAlertController / UIAlertAction / UIMenu / UIListContentConfiguration / UITableViewHeaderFooterView / UISegmentedControl 的写入口上，查表替换。不碰 RC 自己的二进制。
- 动态串（`"Banner: %@ / %@"` 这种）走正则：模板用 `{0} {1}` 占位，运行时把捕获组填回去。
- 注入范围：`com.apple.springboard`、`com.apple.camera`、`com.apple.UIKit`、`com.saihgupr.remotecompanion`、`com.apple.Preferences`。

---

## 六、几个必须知道的边界

1. **没有真机验证**。这一版是静态对齐（按 5.0.0 源码逐条核对 + 网页 JS 过了 `node --check`、标签数与英文原版逐一对齐）。装到机器上如果哪句中文不对，把截图或原句发我，改表重出即可。
2. **`setAttributedText:` 取首段属性**。多 run 的富文本会被压成单 run（老版也有这个问题，本版已尽量只在该串命中翻译时才重建，未命中的原样传下去）。
3. **不翻的串**：`Import Actions` / `Export Actions` / `Other Name…` / `Shortcut names:` 这几个被源码拿去做 `isEqualToString:` 比较，翻了会改变行为，故意留在英文。
4. **CLI 输出没翻**（`rc` 命令行那一堆带 `\n` 的 `Error: ...`），那是终端工具输出，不是界面，翻了反而影响脚本解析。

---

## 七、以后本体再升级怎么办

```bash
# 1. 扫新版源码，列出还没翻的界面文案
python3 gen/gen.py --check /path/to/remotecompanion

# 2. 把新串补进 gen/data/cn500.json（英文: 中文）

# 3. 重新生成翻译表
python3 gen/gen.py

# 4. 再 make package
```

`cn500.json` 就是一张普通的 `{"英文": "中文"}` 表，加一条就多翻一句，不用改任何代码。
（如果以后要开新一版，也可以新建 `cn510.json`，在 `gen.py` 的 `load_tables()` 里把文件名加进去即可。）
