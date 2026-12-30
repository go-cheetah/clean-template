# 项目架构约定

模块化单体 + 模块内简洁功能分层（不套用 DDD 术语）。

## 常用命令

- `make fmt` / `make lint` / `make test` / `make verify` / `make generate` / `make run`
- `make verify` 含 fmt 检查、vet、lint、测试与分层检查；`make generate` 生成 Swagger

## 架构边界

模块内：`api -> application -> core`；`infra -> application/core`；
跨模块：`consumer/infra -> provider/contract`（统一在 `internal/app` 装配）。

- `api` 不直接访问数据库或其他模块
- `application` 不依赖 Gin、GORM、数据库模型或其他模块内部包
- `core` 不依赖 api / application / infra 或其他模块
- `infra` 实现 application / core 定义的接口
- 跨模块只导入提供方的 `contract`，不得导入其他模块内部包
- 分层违规由 `make verify` 强制检查

## 禁区

- 不要手改 `docs/` 下 swag 生成文件，改注解后跑 `make generate`
- 不要在 handler 中临时创建依赖或使用全局变量
- 不要绕过 `internal/pkg/response` 的统一响应格式

## 文档与验收

- 新需求先复制 `docs/specs/_template/` 到 `docs/specs/<需求名>/`，按 01-spec / 02-tasks / 03-verify 留痕
- `02-tasks.md` 按阶段拆分，每条写明验证方式；`make verify` 通过后，在 `03-verify.md` 记一笔实际结果
- 没跑过的写「未验证」，不许写成通过
- 其他文档：`README.md`、`docs/README.md`、`docs/design.md`、`docs/adr/`
