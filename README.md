<p align="center"><img src="assets/logo.png" alt="西藏生活雷达雪山日出标志" width="96"></p>
<h1 align="center">西藏生活雷达</h1>
<p align="center">在拉萨，今晚有两小时、预算 50 元，一个人能去哪儿？</p>
<p align="center"><strong>简体中文</strong> · <a href="README.en.md">English</a> · <a href="docs/screens.jpg">16 个界面</a> · <a href="docs/devices.md">设备适配</a> · <a href="LICENSE">MIT</a></p>

<p align="center"><strong><a href="https://github.com/MilchstraBe-Endless10/tibet-life-radar/releases/download/v0.1.0/tibet-life-radar-v0.1.0.apk">下载 Android 体验版 APK · v0.1.0</a></strong>　·　<a href="https://github.com/MilchstraBe-Endless10/tibet-life-radar/releases/tag/v0.1.0">版本说明与 SHA-256 校验</a></p>
<p align="center">Android 7.0 及以上 · 59 MiB · 调试证书签名</p>

用安卓手机点击上方链接，下载后打开 APK，按系统提示安装。无需编译源码。

西藏生活雷达帮助在西藏生活或短暂停留的人，根据时间、地点和预算选择附近的活动与小店。拉萨试点把“发现一场街头音乐会、查看是否要预约、顺路找间茶馆”串成一段可收藏的小行程。

![从左到右依次是首页、今晚有什么、活动详情和在地创作者，均由 Flutter 页面渲染](docs/overview.jpg)

**0.1.0 · 离线交互演示**　界面语言为简体中文。演示时间固定在 3 月 15 日周五 18:45。活动、价格、天气、距离、核验状态和人物均为样例，不能据此出行或报名。地图是可联动列表的示意图。

## 试一试

1. 第一次进入可选区域、兴趣和预算，也可以跳过。点首页「今晚有什么」，在右上角选「免费」「一个人也行」。
2. 打开「八廓街 · 街头音乐会」，查看时间、地点、预约要求与来源，点爱心，再选「加入小行程」。在行程页点书签可保存路线。
3. 回到首页搜索「日落」或「今晚免费」。点「附近的小店」查看茶馆。标题旁的列表按钮可切换到分时段推荐。
4. 在「社区」关注创作者并评论，在「发布」填写、提交和撤下样例活动。到「收藏」分类查看记录，在「我的」调整偏好或查看反馈。

所有操作只影响本机。发布、纠错和订阅开关不会发送内容或推送消息。应用没有服务端、账号同步、在线 AI、定位、真实导航或支付。重装或清除应用数据可能丢失本机记录，请勿输入敏感信息。

## 怎么实现

Flutter + Dart 单客户端，Android 与 iOS 共用页面。按功能拆分界面，使用 Material 3、Flutter 自带的状态通知机制和本地键值存储。没有独立的网络层或外部 API 协议。

```mermaid
flowchart LR
  A["Root · 启动与五个入口"] --> B["页面与底部弹层"]
  B --> C["Filter.accepts · 本地筛选"]
  D["Item · 样例目录"] --> C
  C --> B
  B --> E["Radar · 修改收藏和偏好"]
  E --> F["SharedPreferences · 本机存储"]
  E --> G["Scope · 通知订阅页面"]
  G --> B
```

| 模块 | 关键实现 |
| --- | --- |
| [启动与状态](lib/main.dart) | 启动时载入 SharedPreferences。Root 决定显示启动、引导或主页。IndexedStack 保留各页状态，发布入口单独打开表单。 |
| [活动目录](lib/catalog.dart) | Item 表示活动或地点。Filter 结合日期、距离、价位、区域和关键词匹配。“今晚免费”按规则拆解，默认排除取消、满员和待核实活动。 |
| [界面组件](lib/ui.dart) | 统一颜色、手写标题、卡片、标签和按钮。详情使用 Navigator，选项使用底部弹层。 |
| [首页](lib/home.dart) · [发现](lib/discover.dart) · [详情](lib/detail.dart) | 提供快捷入口、搜索与时间视图、地图、活动与地点信息、小行程。 |
| [社区](lib/community.dart) · [个人功能](lib/personal.dart) | 组织作者、内容、收藏、发布和个人资料页面。 |
| [回归测试](test/radar_test.dart) | 用内存模拟偏好存储，检查组合筛选和五种窗口下的主要操作。 |

例如，点击爱心时，页面把活动 ID 交给 `Radar.toggle`，更新本机列表并调用 `notifyListeners()`。订阅 `Scope` 的详情页和收藏页因此显示同一状态。要扩充样例，可在目录增加有唯一 ID 的 Item，在 assets 中放入同名 WebP，并为新的筛选规则补测试。

## 本地运行

开发环境使用 Flutter 3.50.3、Dart 3.14.3、JDK 21、Android SDK 36 与 NDK 28.2.13676358。先配置 Flutter 和 Android 工具链，启动一台模拟器或连接已授权的测试手机。下列命令在项目根目录执行，使用 [RTK](https://github.com/rtk-ai/rtk) 前缀。未安装 RTK 时去掉每行的 `rtk` 即可。

```sh
rtk flutter doctor -v
rtk flutter pub get
rtk flutter devices
rtk flutter run
```

多台设备在线时用 `rtk flutter run -d DEVICE_ID` 指定上一步列出的设备。iOS 需要 macOS 和 Xcode，当前只提供 iOS 工程，未验证构建。

```sh
rtk flutter analyze --no-pub
rtk flutter test --no-pub
rtk flutter build apk --release
```

APK 位于 `build/app/outputs/flutter-apk/app-release.apk`。包名为 `com.nuolingkang.tibet_life_radar`。此版本使用本地调试证书签名，仅供开发体验。上架前须配置自己的正式签名。常规测试不依赖外部字体，截图模式另需开发机的字体文件。

## 授权与素材

原创代码采用 [MIT 许可证](LICENSE)。Logo、应用图标、演示图片和截图不在 MIT 许可范围内。[字体许可](assets/MaShanZheng-OFL.txt)和[图片、品牌及第三方依赖说明](NOTICE.md)单列。欢迎通过 Issue 反馈，请附设备型号、系统、复现步骤及已隐去个人信息的截图。
