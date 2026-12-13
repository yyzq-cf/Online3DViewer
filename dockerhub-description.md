# Online 3D Viewer · Docker 镜像

浏览器里直接查看、测量、转换 3D 模型的免费开源 Web 应用 —— 这是它的**开箱即用容器镜像**。

底层项目：[yyzq-cf/Online3DViewer](https://github.com/yyzq-cf/Online3DViewer)（上游 [kovacsv/Online3DViewer](https://github.com/kovacsv/Online3DViewer)，MIT 许可）。

![Start Page](https://raw.githubusercontent.com/yyzq-cf/Online3DViewer/master/assets/images/3dviewer_net_start_page.png)

## ✨ 特点

- **零依赖**：纯静态前端 + nginx 托管，无后端、无数据库，一个容器就是一套完整站点
- **格式超全**：可导入 3dm、3ds、3mf、amf、bim、brep、dae、fbx、fcstd、gltf/glb、ifc、iges、step、stl、obj、off、ply、wrl；可导出 3dm、bim、gltf、obj、off、stl、ply
- **多架构**：`linux/amd64` + `linux/arm64` 原生构建（非 QEMU 模拟），群晖/威联通/树莓派/ARM VPS 都能跑
- **自带界面**：模型树、材质列表、尺寸/体积/表面积测量、明暗主题、环境贴图、截图导出
- **可嵌入**：`/embed.html` 供第三方网页 iframe 直接引用（未设 `X-Frame-Options`）
- **优化过**：gzip 压缩 + 静态资源 30 天强缓存 + HTML 不缓存，套 CDN / 反代即用

## 🚀 快速开始

### docker run

```bash
docker run -d --name online3dviewer \
  -p 8090:80 \
  --restart always \
  ywsj/online3dviewer:latest
```

打开 `http://<你的服务器IP>:8090` 即可。

### docker compose

```yaml
services:
  online3dviewer:
    image: ywsj/online3dviewer:latest
    container_name: online3dviewer
    restart: always
    ports:
      - "8090:80"   # 左边改成你宿主机上没被占用的端口
    environment:
      - TZ=Asia/Shanghai
```

```bash
docker compose up -d
```

## 🏷️ 镜像标签

| 标签 | 说明 |
|------|------|
| `latest` | 最新多架构镜像（amd64 + arm64 合并 manifest） |
| `vYYYYMMDD-HHMM` | 北京时间构建号，每次构建固定版本，**生产建议锁这个** |
| `latest-amd64` / `latest-arm64` | 单架构子镜像（一般不用手动拉） |

## ⚙️ 运行参数

| 项目 | 值 |
|------|-----|
| 容器端口 | `80` |
| 数据卷 | 无（纯静态，无需持久化） |
| 环境变量 | `TZ`（仅日志时区用） |
| 基础镜像 | `nginx:1.27-alpine`（多阶段：`node:22-alpine` 编译 → nginx 托管） |
| 镜像大小 | 约 115 MB（含示例模型与环境贴图资源） |
| 健康检查 | 每 30s `wget --spider http://127.0.0.1/` |
| 内存占用 | 极低，几十 MB 级别 |

## 🔧 反向代理 / CDN

纯 HTTP 静态站点，无 WebSocket、无长连接、无特殊头要求。套 Nginx / Caddy / Traefik / EdgeOne / Cloudflare 直接 `proxy_pass http://容器:80` 即可。

> ⚠️ 不要在反代层加 `X-Frame-Options: DENY/SAMEORIGIN` 或 `CSP frame-ancestors 'self'`，否则 `/embed.html` 的 iframe 嵌入功能会失效。

## 🩺 常见问题

**页面打开一片空白？**
浏览器控制台看是否有资源 404。反代若改写了路径前缀（如 `/3d/`），需同时改写前端资源路径，本镜像默认按站点根路径部署。

**模型打不开 / 一直转圈？**
首次加载 `.gltf`、`.ifc`、`.step` 会按需拉取 Draco / web-ifc / occt 解码器，需要浏览器能访问网络。内网完全离线场景需自行把这些解码器本地化。

**想换成自己的站点内容？**
Fork [仓库](https://github.com/yyzq-cf/Online3DViewer)，改 `website/` 下静态资源后 push 到 `master`，GitHub Actions 会自动构建多架构镜像并发布新版本标签。

## 📄 许可

镜像内代码遵循上游 MIT 许可。本项目仅做容器化打包，未修改任何业务逻辑。

- 源码与文档：<https://github.com/yyzq-cf/Online3DViewer>
- 上游项目官网：<https://3dviewer.net>
- 问题反馈：<https://github.com/yyzq-cf/Online3DViewer/issues>
