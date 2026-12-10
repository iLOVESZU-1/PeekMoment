# PeekMoment 部署

Docker Compose 一起启动 Vue Web、Spring Boot 和 MySQL 8.4。Web 和 API 使用同一个访问地址，Nginx 将 `/api/` 转发给 Spring Boot。

## 启动

安装 Docker 和 Docker Compose。在仓库根目录将 `.env.example` 复制为 `.env`，填写 `PEEK_MYSQL_ROOT_PASSWORD`、`PEEK_DB_PASSWORD` 和 `PEEK_ADMIN_PASSWORD`。管理员账号可通过 `PEEK_ADMIN_USERNAME` 设置。密码含有 `$` 等符号时，在 `.env` 中用单引号包住整个值。

```bash
docker compose up -d --build --wait
```

| 地址 | 用途 |
| --- | --- |
| `http://localhost:8080/` | Web 管理端 |
| `http://localhost:8080/moment` | 动态管理页 |
| `http://localhost:8080/api/health` | Spring Boot 和数据库连通性 |
| `http://localhost:8080/api/moments` | 公开动态列表 |

如果本机的 8080 端口已占用，修改 `PEEK_WEB_PORT`。默认仅在部署机器本机可访问。接到团队已有的反向代理时，可以通过 `PEEK_WEB_BIND` 和 `PEEK_WEB_PORT` 设置 Web 监听地址和端口。

目前 Web 登录页和动态管理页是页面骨架。可直接用 `POST /api/admin/login` 验证 Spring Boot 管理员登录，传入 JSON 字段 `username` 和 `password`。

## 数据和更新

Spring Boot 首次启动时会在 MySQL 的 `peekmoment` 库中自动建表。MySQL 数据保存在 Compose 的 `mysql-data` 卷中，普通的 `docker compose down` 和重建服务会保留数据。MySQL 账号在空卷首次初始化时创建，已有数据卷的数据库密码需要在 MySQL 中修改，再同步更新 `.env`。

已有的本地 H2 数据文件仍可通过 `local` 配置打开。MySQL 使用自己的数据卷。后端脱离 Docker 的启动方式见[后端说明](backend/README.md)。
