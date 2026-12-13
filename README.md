# Online 3D Viewer

[![Build status](https://github.com/kovacsv/Online3DViewer/actions/workflows/build.yml/badge.svg)](https://github.com/kovacsv/Online3DViewer/actions/workflows/build.yml)
[![npm version](https://badge.fury.io/js/online-3d-viewer.svg)](https://badge.fury.io/js/online-3d-viewer)
[![DeepScan grade](https://deepscan.io/api/teams/16586/projects/19893/branches/524595/badge/grade.svg)](https://deepscan.io/dashboard#view=project&tid=16586&pid=19893&bid=524595)

Online 3D Viewer (https://3dviewer.net) is a free and open source web solution to visualize and explore 3D models in your browser. This repository contains the source code of the website and the library behind it.

[Live website](https://3dviewer.net) &nbsp;-&nbsp; [Website documentation](https://3dviewer.net/info) &nbsp;-&nbsp; [Developer documentation](https://kovacsv.github.io/Online3DViewer) &nbsp;-&nbsp; [Discord server](https://discord.gg/C7x9u833yN)

## 🐳 Docker 部署 / Docker Deployment

本 fork 额外提供了 `Dockerfile`、`docker-compose.yml` 和多架构镜像（amd64 + arm64），**不用装 Node/Python，一条命令即可自托管**。

### 方式一：docker compose（推荐）

```bash
git clone https://github.com/yyzq-cf/Online3DViewer.git
cd Online3DViewer
docker compose up -d          # 可先改 docker-compose.yml 里 ports 的宿主机端口（默认 8090）
# 打开 http://<你的服务器IP>:8090
```

### 方式二：直接拉预构建镜像

```bash
docker run -d --name online3dviewer \
  -p 8090:80 \
  --restart always \
  ywsj/online3dviewer:latest
```

### 镜像说明

| 项目 | 说明 |
|------|------|
| 镜像地址 | `ywsj/online3dviewer:latest`（Docker Hub，多架构 `linux/amd64` + `linux/arm64`） |
| 版本标签 | `ywsj/online3dviewer:vYYYYMMDD-HHMM`（北京时间构建号，每次构建自动打） |
| 构建方式 | 多阶段：`node:22-alpine` 编译站点 → `nginx:1.27-alpine` 托管，最终镜像约 115 MB |
| 容器端口 | `80`（无后端、无数据库，纯静态） |
| 能力 | 支持 `index.html` 主站 / `embed.html` iframe 嵌入 / `info/` 文档 / `assets/` 示例模型 |
| 缓存 / 压缩 | 静态资源 30 天强缓存 + gzip；HTML 不缓存，改版立即可见 |
| 健康检查 | 每 30s `wget --spider http://127.0.0.1/` |
| 反代 / CDN | 直接套即可，无需 WebSocket；**未设置 `X-Frame-Options`**，`embed.html` 可被任意第三方网页 iframe 引用 |

### 自行构建

```bash
docker build -t online3dviewer:local .
docker run -d -p 8090:80 online3dviewer:local
```

### CI 自动出镜像

`.github/workflows/docker.yml`：push 到 `master` 触发 split-arch 构建（amd64 与 arm64 各跑原生 runner，不用 QEMU），最后用 `docker buildx imagetools` 合并多架构 manifest，并自动创建 GitHub Release。需要在仓库 Settings → Secrets and variables → Actions 配置：

| Secret | 说明 |
|--------|------|
| `DOCKERHUB_USERNAME` | Docker Hub 用户名 |
| `DOCKERHUB_TOKEN` | Docker Hub Access Token（非登录密码） |

### 本地开发（不用 Docker）

```bash
npm install
npm run start   # 开发服务器
```

## Example

![Start Page](assets/images/3dviewer_net_start_page.png?raw=true)

[Check the live version!](https://3dviewer.net/#model=https://raw.githubusercontent.com/kovacsv/Online3DViewer/dev/test/testfiles/gltf/DamagedHelmet/glTF-Binary/DamagedHelmet.glb)

## Supported file formats

* **Import**: 3dm, 3ds, 3mf, amf, bim, brep, dae, fbx, fcstd, gltf, ifc, iges, step, stl, obj, off, ply, wrl.
* **Export**: 3dm, bim, gltf, obj, off, stl, ply.

## External Libraries

Online 3D Viewer uses these wonderful libraries: [three.js](https://github.com/mrdoob/three.js), [pickr](https://github.com/Simonwep/pickr), [fflate](https://github.com/101arrowz/fflate), [draco](https://github.com/google/draco), [rhino3dm](https://github.com/mcneel/rhino3dm), [web-ifc](https://github.com/tomvandig/web-ifc), [occt-import-js](https://github.com/kovacsv/occt-import-js).
