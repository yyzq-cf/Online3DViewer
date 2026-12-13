# syntax=docker/dockerfile:1

# ---------- 构建阶段：Node + Python 生成纯静态站点 ----------
FROM node:22-alpine AS build

ARG APP_VERSION=dev

# 构建脚本 create_package.py / update_engine_exports.py 需要 python3
RUN apk add --no-cache python3

WORKDIR /app

# 先只拷依赖清单，最大化利用层缓存
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund

COPY . .

# 只构建网站所需的产物：引擎 bundle + 网站 bundle + 静态站打包
# （跳过 build_engine_module / generate_docs，它们是 npm 包与文档用的，网站不需要）
RUN npm run build_engine \
 && npm run build_website \
 && python3 tools/create_package.py \
 && test -f build/package/website/index.html

# 静态资源的 ?v=<版本> 改成镜像版本，保证每次新镜像的 CSS/JS URL 都变，避免浏览器和 CDN 缓存旧样式
RUN sed -i "s/?v=[0-9][0-9.]*/?v=${APP_VERSION}/g" build/package/website/index.html build/package/website/embed.html \
 && grep -q "?v=${APP_VERSION}" build/package/website/index.html

# ---------- 运行阶段：nginx 托管静态文件 ----------
FROM nginx:1.27-alpine

ARG APP_VERSION=dev

LABEL org.opencontainers.image.title="Online 3D Viewer" \
      org.opencontainers.image.description="Online 3D Viewer - 浏览器内查看 3D 模型（静态站，nginx 托管）" \
      org.opencontainers.image.version="${APP_VERSION}" \
      org.opencontainers.image.source="https://github.com/yyzq-cf/Online3DViewer" \
      org.opencontainers.image.licenses="MIT"

RUN rm -f /etc/nginx/conf.d/default.conf
COPY nginx.conf /etc/nginx/conf.d/app.conf

COPY --from=build /app/build/package/website /usr/share/nginx/html
# 示例模型（引擎包 zip）一并提供下载
COPY --from=build /app/build/package/engine/o3dv.zip /usr/share/nginx/html/o3dv.zip

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD wget -q --spider http://127.0.0.1/ || exit 1

STOPSIGNAL SIGQUIT
