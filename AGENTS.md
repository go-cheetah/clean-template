# 项目架构约定

模块化单体 + 模块内简洁功能分层（不套用 DDD 术语）。

## 常用命令

- `make fmt` 格式化 / `make lint` 静态检查 / `make test` 单元测试
- `make verify` 验收（fmt 检查 + vet + lint + test + 分层检查），提交前必须通过
- `make generate` 生成 Swagger 文档（新增或修改接口注解后运行）
- `make run` 本地运行（SQLite，默认端口 9000）

## 架构边界

模块内部：`api -> application -> core`；`infra -> application/core`；
跨模块：`consumer/infra -> provider/contract`（统一在 `internal/app` 装配）。

- `api` 不直接访问数据库或其他模块
- `application` 不依赖 Gin、GORM、数据库模型或其他模块内部包
- `core` 不依赖 api / application / infra 或其他模块
- `infra` 实现 application / core 定义的接口
- 跨模块只导入提供方的 `contract`，不得导入 api / application / core / infra / mock
- `contract` 按需创建，只暴露调用方需要的边界接口与 DTO

分层违规由 `make verify`（`scripts/check-layers.sh`）强制检查。

## 禁区

- 不要手改 `docs/` 下 swag 生成文件，改注解后跑 `make generate`
- 不要在 handler 中临时创建依赖或使用全局变量
- 不要绕过 `internal/pkg/response` 的统一响应格式

## 验收

改完必须本地通过 `make verify`（fmt 检查 + vet + lint + 测试 + 分层检查）。

## 文档

- `README.md`：快速开始；`docs/design.md`：架构定位与 contract 用法
- `docs/adr/`：架构决策；`skills/go-api-response-convention/SKILL.md`：按需响应约定
