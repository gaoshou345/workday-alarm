# 大小周闹钟（WorkdayAlarm）

个人自用的 iOS 闹钟 App：仿系统时钟风格，支持「仅工作日（大小周 + 法定节假日 + 调休）」智能重复规则。不上架 App Store，通过 GitHub Actions 云构建无签名 IPA，再用 SideStore 在手机上用免费 Apple ID 签名安装。

## 界面预览（无需安装）

直接用浏览器打开 `preview/index.html`：手机外框内可点击切换列表页、添加/编辑闹钟、重复设置、铃声选择，开关和滚轮可操作，保存后列表更新。页面内嵌同一套大小周/递延/节假日算法，会实时显示「今天 / 本周大周小周」。仅为静态示意，不会真实响铃。

## 规则说明

- 一周为周一至周日；**2026-12-14 这一周为基准大周**。
- 大周：周六、周日休；小周：周六上班、周日休。
- 某一周内只要有**法定节假日**或**调休上班日**，这一周就视为特殊周，不参与大小周轮流（递延）：下一周接着排这一周本应轮到的大/小，之后再正常交替。
- 每天判断优先级：法定节假日 → 休；调休上班日 → 上班；周一至周五 → 上班；周六 → 大周休 / 小周上班；周日 → 休。
- 内置 2026、2027 年国务院办公厅节假日安排。

## 目录结构

```
AlarmCore/                    核心逻辑（纯 Swift，可独立测试）
  Sources/AlarmCore/
    CivilDay.swift            日期（无时区歧义）
    HolidayData.swift         2026/2027 官方节假日 + 调休数据
    WorkdayCalculator.swift   大小周递延 + 每日类型判断
  Tests/AlarmCoreTests/       单元测试
AlarmApp/
  Sources/                    SwiftUI 界面 + 本地通知调度
  Resources/                  图标、铃声（chime/radar/classic.wav）
scripts/make_sounds.py        重新生成铃声
project.yml                   XcodeGen 工程描述
.github/workflows/ios.yml     CI：测试 → 构建无签名 IPA → 发布到 latest Release
```

## 每年更新节假日数据

国务院办公厅通常每年 11 月发布下一年安排。编辑 `AlarmCore/Sources/AlarmCore/HolidayData.swift`：

1. 在 `holidays` 里按月份加入放假日期区间（如 `set.formUnion(days(2028, 1, 1...3))`）。
2. 在 `makeUpWorkdays` 里加入调休上班日（如 `set.insert(CivilDay(2028, 1, 29))`）。
3. 把年份加进 `coveredYears`。
4. 在 `AlarmCore/Tests/AlarmCoreTests/WorkdayCalculatorTests.swift` 补几条断言，推送后 CI 会自动跑测试并重新出包。

## 构建与安装

1. 推送到 `main` 分支后，GitHub Actions 自动：
   - 运行 `swift test`（核心规则测试）；
   - 用 XcodeGen 生成工程并 `xcodebuild` 构建无签名包；
   - 上传 artifact `WorkdayAlarm-unsigned-ipa`，并更新 Release `latest`。
2. 下载 IPA：
   - 方式 A：手机 Safari 打开 `https://github.com/<用户名>/workday-alarm/releases/latest/download/WorkdayAlarm-unsigned.ipa` 直接下载；
   - 方式 B：电脑上下载后 AirDrop 给手机。
3. 用 SideStore（免费 Apple ID）签名安装。免费账号的 App 7 天过期，SideStore 会在过期前自动刷新；**请保持 SideStore 的自动刷新可用**，否则闹钟 App 过期后不会响。

## 注意

- 本地通知上限 64 条：App 每次启动/回前台/增删改闹钟时，会重新规划未来 60 天内的最近 60 次响铃。如果超过 60 天没有打开过 App，之后的闹钟不会被预排，打开一次即可恢复。
- 「稍后提醒」固定 9 分钟，通过通知上的操作按钮触发。
- 自定义铃声文件必须在 App 包根目录且不超过 30 秒。
