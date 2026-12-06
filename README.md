<p align="center">
  <img src="https://yiming-space.github.io/flight-footprint/assets/logo.png" alt="航迹 App 图标" width="92">
</p>

<h1 align="center">航迹 · Flight Footprint</h1>

<p align="center"><strong>记录航班，在地图上回看飞过的航线。</strong></p>

<p align="center">
  <a href="https://yiming-space.github.io/flight-footprint/">官方网站</a>
  · <a href="https://github.com/yiming-space/flight-footprint/releases/latest/download/app-release.apk">下载 Android APK</a>
  · <a href="https://github.com/yiming-space/flight-footprint/releases">发布记录</a>
  · <a href="https://github.com/yiming-space/flight-footprint/issues">反馈与建议</a>
</p>

航迹是一款本地优先的飞行记录应用。你可以点亮到访的城市和地区、查看飞行里程和搭乘过的机型，也可以把一年的航迹保存成一张飞行护照。核心记录可离线使用，无需注册账号。

## 界面预览

| 航迹地图 | 年度飞行护照 | 机型图鉴 |
| :---: | :---: | :---: |
| <img src="https://yiming-space.github.io/flight-footprint/assets/map.png" alt="航迹地图与机场标点" width="200"> | <img src="https://yiming-space.github.io/flight-footprint/assets/passport.webp" alt="年度飞行护照卡" width="245"> | <img src="https://yiming-space.github.io/flight-footprint/assets/aircraft.webp" alt="机型插画与搭乘统计" width="200"> |

## 下载

| 平台 | 安装包 |
| --- | --- |
| **Android** | [下载最新通用 APK](https://github.com/yiming-space/flight-footprint/releases/latest/download/app-release.apk) · [在官网查看版本](https://yiming-space.github.io/flight-footprint/#download) |
| **macOS** | [下载 v1.1.5 开发版 DMG](https://github.com/yiming-space/flight-footprint/releases/download/v1.1.5/flight_footprint-macos-v1.1.5.dmg) |

Android 安装时按系统提示允许浏览器或文件管理器安装 APK。macOS 开发版未进行 Apple Developer 签名与公证。下方功能以 Android 版为准。

## 主要功能

| 功能 | 可以做什么 |
| --- | --- |
| **航迹地图** | 在平面地图或地球模式查看飞过的航线。平面地图支持方向箭头、定位和简洁／极繁航线显示。 |
| **旅行足迹** | 点亮到访地区，查看城市、国家／地区、大洲，以及最远足迹和常飞航线。 |
| **飞行护照** | 按年份汇总飞行里程、时间、机场及航线，在护照卡上查看地图并保存或分享图片。 |
| **航班记录与导入** | 管理待出行和已结束航班，搜索航线、航司或机型。支持 Excel、系统日历和航班截图导入，核对后保存。 |
| **机型与统计** | 查看搭乘过的机型插画，以及航司、机型、机场和航线排行。 |
| **备份与恢复** | 导出和导入 JSON，或通过自建的 Cloudflare Worker + D1 手动同步。 |

支持中文和 English，以及深色、浅色主题。未记录实测轨迹时，地图弧线为航线示意。

## 数据与隐私

航班和足迹保存在设备的 SQLite 数据库。机场坐标、行政区边界和备用地图随安装包提供。详细底图、可选的在线航班补全、版本检查及云端同步需要联网。在线地图瓦片请求会透露所查看的区域，飞行记录与足迹数据保存在本地，除非你主动启用同步。

[查看官网隐私说明](https://yiming-space.github.io/flight-footprint/privacy.html)

## 开发与自托管

```bash
flutter pub get
flutter test
flutter run
```

<details>
<summary>设置可选云同步</summary>

1. 部署项目的 Cloudflare Worker + D1 模板，在 Worker Secret 中设置独立的 `BOOTSTRAP_SECRET`。
2. 在「我的 → 云端同步」新建资料库，填入 Worker 地址和初始化密钥，并保存恢复码。
3. 在其他设备选择「恢复已有云端」，用 Worker 地址和恢复码配对。
4. 可手动选择「本地覆盖云端」或「云端恢复到本地」。统计结果在设备端重新计算。

初始化密钥、恢复码与设备令牌应由自己保管。

</details>

<details>
<summary>反馈服务与开发资料</summary>

- 「我的 → 反馈与建议」可在确认后提交公开 GitHub Issue。提交内容包括填写的标题、描述及可选的版本与平台信息，App 不会自动附上行程、定位、日志或设备标识。
- 自托管反馈服务时，将仓库限定 Token 存为 Worker Secret，构建时传入 `--dart-define=FLIGHT_FOOTPRINT_FEEDBACK_URL=<你的反馈接口>`。见[反馈 Worker 文档](services/feedback-worker/README.md)。
- [机场时区数据](docs/airport-timezone-data.md) · [机型查询能力与限制](docs/free-aircraft-lookup.md) · [本地变更记录](CHANGELOG.md)

</details>

## 致谢

本项目参考并使用了以下开源项目与公开数据：

- [Flutter](https://flutter.dev/)：应用开发框架。
- [PaddleOCR](https://github.com/PaddlePaddle/PaddleOCR)：本地图片文字识别能力，遵循 Apache-2.0 许可。
- [ONNX Runtime](https://github.com/microsoft/onnxruntime)：本地模型推理，遵循 MIT 许可。
- [OpenCV](https://opencv.org/)：图像预处理，遵循 Apache-2.0 许可。
- [flag-icons](https://github.com/lipis/flag-icons)：国家和地区旗帜素材，遵循 MIT 许可；许可文本见 `assets/flags/FLAG-ICONS-LICENSE`。
- [Natural Earth](https://www.naturalearthdata.com/)：世界地图数据，公共领域。
- [MapLibre for Flutter](https://github.com/josxha/flutter-maplibre)：可选详细底图渲染，BSD-3-Clause 许可。
- [OpenFreeMap](https://openfreemap.org/) / [OpenMapTiles](https://openmaptiles.org/) / [OpenStreetMap](https://www.openstreetmap.org/copyright)：可选在线矢量底图；地图内保留来源署名。
- [OurAirports](https://ourairports.com/data/)：机场索引数据，公共领域。

产品交互与视觉方向参考过 Flighty 等飞行记录产品，仅作为设计参考，不包含其代码或素材。

## 许可证

[MIT](LICENSE)
