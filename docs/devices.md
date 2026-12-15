# Android 设备适配 · Android device testing

[简体中文首页](../README.md) · [English README](../README.en.md) · [English below](#english)

## 当前验证范围

| 环境 | 覆盖范围 | 结果 |
| --- | --- | --- |
| Dart | 时间、费用、区域与可参与状态组合 | 1 项通过 |
| Flutter 手机窗口 | 320 × 700、360 × 640、390 × 844 逻辑像素 | 3 项流程通过 |
| Flutter 大屏窗口 | 841 × 701、1280 × 800 逻辑像素 | 2 项流程通过 |
| Android 15 / API 35，x86_64 | 1080 × 2400，420 dpi，Google APIs 镜像 | APK 安装与启动通过 |
| 品牌真机、折叠切换、iOS | 待逐项实测 | 未认证 |

窗口测试使用模拟存储和固定窗口。它能发现布局溢出及按钮无法点击等问题。字体渲染、屏幕开孔、铰链、输入法和厂商后台策略需另测。

## 复现与扩展

1. 按[运行说明](../README.md)准备项目。执行 `rtk flutter test --no-pub`。要回归其他尺寸，在 [radar_test.dart](../test/radar_test.dart) 的元组列表添加逻辑宽高。
2. 在 Android Studio 的 [Device Manager](https://developer.android.com/studio/run/managing-avds) 创建小屏手机、Pixel Fold 和 Pixel Tablet，也可以复制硬件配置并修改分辨率与密度。使用相同 API 比较屏幕差异，再固定机型，分别验证最低 API 24、基准 API 35 和目标 API 36。三者是此版本的测试计划，仅 API 35 完成了模拟器启动。
3. 开启 USB 调试并授权自己的测试机，或启动选定虚拟设备。运行 `rtk flutter devices` 后用 `rtk flutter run -d DEVICE_ID` 精确选择目标。请使用测试数据。
4. 逐台检查大字体和手势导航下的底栏、发布页键盘遮挡、横竖屏切换、收藏后的冷启动、折叠展开时的页面状态和可触摸区域。记录品牌、型号、系统版本、字号、显示比例、复现步骤和实际结果。
5. 调整布局时优先根据可用宽度和安全区域决定列数、边距与滚动范围。用最小失败尺寸补测试，修复后在同一台设备复查。

## 按问题选设备

| 目标 | 推荐环境 |
| --- | --- |
| 小屏、长屏、折叠屏、平板与 API 差异 | Android SDK 的 AVD。配置外形和密度即可复现许多排版问题。 |
| 不依赖 Google 服务的另一套 Android 系统 | [LineageOS QEMU](https://github.com/jqssun/android-lineage-qemu)，x86_64 Linux 可选同架构镜像。 |
| ARM64 通用系统镜像实验 | [TeBox](https://github.com/opencecs/tebox)。优先用受支持的 ARM64 主机。上游将 x86_64 Linux 主要用于交叉编译。 |
| 小米 HyperOS、OPPO ColorOS、vivo、三星 One UI | 使用对应型号及系统的自有真机或授权云真机，例如 [三星 Remote Test Lab](https://developer.samsung.com/remote-test-lab)。重点检查系统返回、权限弹层、字体和进程恢复。接入推送、定位后再测后台限制。 |

模拟器换皮或通用系统镜像无法完整复现厂商服务。不要把窗口测试记为特定品牌通过。上传云真机前，请检查包内数据和平台条款。

## English

**Verified for 0.1.0.** One filter test and five Flutter interaction tests passed at 320 × 700, 360 × 640, 390 × 844, 841 × 701 and 1280 × 800 logical pixels. APK installation and launch were verified on Android 15, API 35, x86_64, Google APIs, 1080 × 2400 at 420 dpi. Physical vendor devices, fold transitions and iOS remain unverified.

1. Follow the [setup guide](../README.en.md) and run `rtk flutter test --no-pub`. Add failing logical dimensions to [the test matrix](../test/radar_test.dart). Fixed-size tests use mocked preferences and do not exercise vendor services or actual hinges.
2. In [Device Manager](https://developer.android.com/studio/run/managing-avds), create a small phone, Pixel Fold and Pixel Tablet. Compare screen profiles at the same API level, then hold the device constant and test API 24 (minimum), 35 (baseline) and 36 (target). Only API 35 has been boot-tested for this build.
3. Start an AVD or authorize a test phone. Use `rtk flutter devices` and `rtk flutter run -d DEVICE_ID`. Test bottom navigation at large font sizes, keyboard insets, rotation, fold transitions and saved items after a cold start.
4. Record model, OS build, font and display scales, steps and actual behavior. Base layout changes on available width and safe areas. Add a regression test and recheck on the affected device.
5. [LineageOS QEMU](https://github.com/jqssun/android-lineage-qemu) provides an alternative Android guest on x86_64 Linux. [TeBox](https://github.com/opencecs/tebox) targets ARM64 generic system images and describes x86_64 Linux mainly as a cross-build host. Neither recreates a vendor ROM by selecting a skin.
6. For HyperOS, ColorOS, vivo and One UI, verify the specific model and OS on a physical device or authorized remote hardware such as [Samsung Remote Test Lab](https://developer.samsung.com/remote-test-lab). Check system back gestures, prompts, fonts and process recovery. Retest background limits when adding notifications or location. Review the package and service terms before uploading.
