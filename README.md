# BeLumia

项目仓库位于 [JadeSnow7/BeLumia](https://github.com/JadeSnow7/BeLumia)。

BeLumia 是一款 AI 显化日记 App，用八字周期、塔罗抽牌和长期日记记忆给用户贴合现实处境的反馈。

仓库同时包含 iOS 与 Android 客户端。Flutter 包名沿用 `vela`，当前源码版本为 `1.0.2+30`（见 `app/pubspec.yaml`）。iOS 和 Android 的应用标识均为 `com.huaodong.vela`，显示名为 BeLumia。

目前公开的 GitHub Release 提供 Android 安装包，最新为 [v1.0.2](https://github.com/JadeSnow7/BeLumia/releases/tag/v1.0.2)。本仓库没有公开的 iOS 安装包 Release。

## Android 下载与安装

[v1.0.2 发布页](https://github.com/JadeSnow7/BeLumia/releases/tag/v1.0.2) 提供 [BeLumia.apk](https://github.com/JadeSnow7/BeLumia/releases/download/v1.0.2/BeLumia.apk) 和 [SHA256SUMS.txt](https://github.com/JadeSnow7/BeLumia/releases/download/v1.0.2/SHA256SUMS.txt)。下载后将两份文件放在同一目录，保持文件名不变，运行校验。

```sh
shasum -a 256 -c SHA256SUMS.txt
```

确认 `BeLumia.apk: OK` 后，将 APK 传到 Android 设备，用系统文件管理器打开并安装。需要 Android 7.0（API 24）或更高版本。包名 `com.huaodong.vela` 和签名沿用原版，可直接覆盖安装 v1.0.1。

`BeLumia.apk` 的 SHA-256 应为 `006b651615f786bcdc0666e7ceb0c4530680cd190c61cfa3b057ab07ca700fd8`。

首次启动需联网完成匿名登录。v1.0.2 首次离线时会显示连接提示，恢复网络后可点“重试”，无需关闭应用。

### 历史原版 v1.0.1

[v1.0.1 发布页](https://github.com/JadeSnow7/BeLumia/releases/tag/v1.0.1) 提供 2026-12-13 原版附件。[下载 Vela.apk](https://github.com/JadeSnow7/BeLumia/releases/download/v1.0.1/Vela.apk) 和 [SHA256SUMS.txt](https://github.com/JadeSnow7/BeLumia/releases/download/v1.0.1/SHA256SUMS.txt) 后，将两份文件放在同一目录，保持文件名不变，再运行校验。

```sh
shasum -a 256 -c SHA256SUMS.txt
```

`Vela.apk` 的 SHA-256 应为 `46354a654c83ae11ec34498f8b9a5723939ec2e8fa94ef04a83b896a0e5ed1f8`。校验通过后，将 APK 传到 Android 设备，用系统文件管理器打开并按安装器提示安装。

安装需要 Android 7.0（API 24）或更高版本。首次启动需联网完成匿名登录。若首次断网停在空白页，请联网后关闭应用并重新打开。

这些附件未经重编译，保留 Vela 显示名、`com.huaodong.vela` 包名和原签名。主线新增的 MPL-2.0 许可声明不适用于这些历史附件。

## 环境依赖

开发时使用的版本：Flutter 3.50.1（Dart 3.14.0；`app/pubspec.yaml` 约束 `sdk: ^3.14.0`）、Xcode 27.2（含 iOS 模拟器）、Docker 28.5.2、Supabase CLI 3.5.0。

## 本地运行

客户端（在 `app/` 下执行）：

```bash
flutter pub get
flutter run -d <模拟器 ID>   # xcrun simctl list devices available 查看 ID
```

`SUPABASE_URL` 和 `SUPABASE_ANON_KEY` 都不传入时，客户端以本地模式启动，不连接云端。连接云端需要同时提供这两个编译参数。只传入其中一个时，启动会失败。

后端（在仓库根目录执行，需先打开 Docker）：

```bash
supabase start
supabase db reset
supabase functions serve
```

## 检查与测试

在 `app/` 下执行：`dart format lib test`、`flutter analyze`、`flutter test`。

## 文档

- [AGENTS.md](AGENTS.md)：项目规则、技术架构、开发约定（AI Agent 和开发者都遵守）
- [DESIGN.md](DESIGN.md)：界面设计准则
- [BeLumia 三屏设计](BeLumia-Visual-Design.svg)（与 DESIGN.md 冲突时以 DESIGN.md 为准）

## 许可

本公开版本的自有源码采用 [Mozilla Public License 2.0](LICENSE)，适用范围与 MPL Exhibit A 声明见 [NOTICE](NOTICE)。品牌、自有图片、图标、美术和设计稿保留权利，需要单独授权。第三方内容遵循原许可。

既有版本按 Apache-2.0 授权的权利保留，[原许可文本](LICENSES/Apache-2.0.txt) 仅适用于其原授权范围。
