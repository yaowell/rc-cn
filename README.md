# RemoteCompanion 4.7.0 中文汉化（外挂式）

对应上游：https://github.com/saihgupr/remotecompanion  **tag v4.7.0**

---

## 一、这版做了什么

老版汉化（4.4.0）是「运行时 Hook UIKit + 一张对照表 + 一个整页汉化的 Web UI」。这套机制本身没问题，问题是 4.7.0 新增了大量界面文案。这次按 4.4.0 → 4.7.0 的源码差量全部补齐，并且两端（原生界面 / 网页界面）用同一套术语。

数据对照：

| 项目 | 4.4.0 老包 | 本次 4.7.0 |
|---|---|---|
| 精确映射 | 1012 条 | **2048 条** |
| 动态正则（带 %@ / %ld 的运行时拼接串） | 107 条 | **203 条** |
| Web UI | 460KB 手工汉化页 | **按 4.7.0 新页重做，正文中文 8600+ 字** |

新增覆盖的主要是 4.5–4.7 的这些模块：

- **Apple Watch**：全部手表触发器、表盘切换、电量阈值、影院/静音/入水锁定/常亮、抬腕唤醒、解锁时推送到手表（`Send to Watch When Unlocked`）
- **远程设备**：Remote RC 客户端、远程命令、REST API 调用、SSH 主机与 Annotate & Send
- **MCP Server / Developer Mode / OpenCode / Antigravity**：整页说明与开关
- **屏幕文字**：点按屏幕文字、等待文字、复制屏幕文字、文字过滤
- **计时器**：启动/停止/暂停/继续计时、时长表达式
- **控制中心按钮**、NFC 标签、蓝牙设备、App 长按/退出触发器
- **命令名与状态值**：Auto-Lock、Open Camera（各种焦段）、噪声控制、辅助功能快捷键等

---

## 二、交付文件

```
rc-cn-470/
├── RemoteCompanionCN.x      ← 翻译表 + 运行时 Hook（Theos 唯一要编的源文件）
├── Makefile                 ← 已配好 rootless / arm64 + arm64e
├── control                  ← 包信息（Version: 470）
├── RemoteCompanionCN.plist  ← 注入范围
├── layout/
│   ├── DEBIAN/postinst      ← 安装时把汉化网页覆盖到本体目录
│   └── Library/Application Support/RemoteCompanionCN/rc_webui.html  ← 4.7.0 汉化版网页
├── .github/workflows/build.yml  ← 推上去自动出 deb（macos runner + Theos）
└── gen/
    ├── gen.py               ← 翻译表生成器（可重复跑）
    └── data/
        ├── tables_base.json ← 4.4.0 基础表（1012 + 107）
        └── cn470.json       ← 本次新增的翻译（1325 条，含网页端）
```

---

## 三、怎么编译

### 方式 A：GitHub Actions（推荐，不用本地装环境）

1. 把这个目录推到你的仓库（保持 `.github/workflows/build.yml` 在根目录）
2. Actions 里手动跑一次 `build`，或者打个 `v*` tag
3. 产物在 Actions 的 artifact 里：`remote-companion-cn-deb`

### 方式 B：本地 Theos

```bash
export THEOS=~/theos
make package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=rootless
```

需要：Theos（含 `iPhoneOS16.5.sdk`）、`ldid`、`dpkg`。
产物在 `packages/com.saihgupr.remotecompanioncn_470_iphoneos-arm64.deb`。

---

## 四、安装与验证

1. 先确保本体 RemoteCompanion **4.7.0** 已装好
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

1. **没有真机验证**。这一版是静态对齐 + 结构化校验（网页 JS 过了 `node --check`、标签结构 2528 个与英文原版逐一对齐、翻译表 2048 条无重复无破损）。装到机器上如果哪句中文不对，把截图或原句发我，改表重出即可。
2. **`setAttributedText:` 取首段属性**。多 run 的富文本会被压成单 run（老版也有这个问题，本版已尽量只在该串命中翻译时才重建，未命中的原样传下去）。
3. **不翻的串**：`Import Actions` / `Export Actions` / `Other Name…` / `Shortcut names:` 这几个被源码拿去做 `isEqualToString:` 比较，翻了会改变行为，故意留在英文。
4. **CLI 输出没翻**（`rc` 命令行那一堆带 `\n` 的 `Error: ...`），那是终端工具输出，不是界面，翻了反而影响脚本解析。

---

## 七、以后本体再升级怎么办

```bash
# 1. 扫新版源码，列出还没翻的界面文案
python3 gen/gen.py --check /path/to/remotecompanion

# 2. 把新串补进 gen/data/cn470.json（英文: 中文）

# 3. 重新生成翻译表
python3 gen/gen.py

# 4. 再 make package
```

`cn470.json` 就是一张普通的 `{"英文": "中文"}` 表，加一条就多翻一句，不用改任何代码。
