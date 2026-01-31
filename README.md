---
title: Go Web Demo
emoji: 🐠
colorFrom: green
colorTo: indigo
sdk: docker
pinned: false
short_description: go-web-demo
---

# Go Web Demo

一个前后端同容器部署的示例项目：Go(Gin) + Vue(Vite)。

## API

- `GET /api/items`
- `POST /api/items`
- `GET /api/items/:id`
- `PUT /api/items/:id`
- `DELETE /api/items/:id`

## Docker

```bash
docker build -t go-web-demo .
docker run -p 7860:7860 go-web-demo
```

服务默认监听 `PORT`，未设置时为 `7860`。
