# BeLumia

BeLumia 的 Flutter 客户端，包名为 `vela`。当前源码版本为 `1.0.2+30`。

仓库同时包含 iOS 与 Android 工程。应用标识均为 `com.huaodong.vela`，显示名为 BeLumia。

在 `app/` 下执行 `flutter pub get` 后，可用 `flutter run` 启动。`SUPABASE_URL` 和 `SUPABASE_ANON_KEY` 都不传入时，客户端以本地模式启动，不连接云端。连接云端需要同时提供这两个参数。只传入其中一个时，启动会失败。

Android v1.0.2 下载、安装与校验见[根目录说明](../README.md#android-下载与安装)，其中保留 v1.0.1 原版说明。

检查与测试：`dart format lib test`、`flutter analyze`、`flutter test`。

源码许可与品牌、美术素材的使用范围见仓库根目录的 [LICENSE](../LICENSE) 和 [NOTICE](../NOTICE)。
