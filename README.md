# BeLumia

项目仓库位于 [JadeSnow7/BeLumia](https://github.com/JadeSnow7/BeLumia)。

BeLumia 是一款 AI 显化日记 App，用八字周期、塔罗抽牌和长期日记记忆给用户贴合现实处境的反馈。V1 先上 iOS。

Flutter 包名沿用 `vela`，iOS 和 Android 的应用标识均为 `com.huaodong.vela`。

## 环境依赖

开发时使用的版本：Flutter 3.50.1（Dart 3.14.0；`app/pubspec.yaml` 约束 `sdk: ^3.14.0`）、Xcode 27.2（含 iOS 模拟器）、Docker 28.5.2、Supabase CLI 3.5.0。

## 本地运行

客户端（在 `app/` 下执行）：

```bash
flutter pub get
flutter run -d <模拟器 ID>   # xcrun simctl list devices available 查看 ID
```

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
