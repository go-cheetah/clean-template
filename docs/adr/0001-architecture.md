# ADR 0001：模块化单体与简洁功能分层

日期：2026-12-30
状态：已接受

## 背景

项目由 cheetah `clean` 模板生成，面向业务模块较多、但希望保持单体简单部署的中小型 Go 服务。目标是职责清晰、依赖单向、易测试，不套用 DDD 术语。

## 决策

1. **顶层按业务模块组织**：`internal/module/<module>` 收口一个业务模块；`internal/app` 是应用组合根，负责创建模块、注入跨模块依赖、注册迁移与挂载 HTTP 路由。
2. **模块内分层**：`api`（HTTP 参数、DTO、handler、路由、错误码）、`application`（用例编排与所需接口）、`core`（稳定数据结构、通用规则、仓储接口）、`infra`（数据库与外部服务适配）、`contract`（仅在被其他模块使用时提供的最小稳定接口）、`mock`（测试替身）、`module.go`（内部装配及对外入口）。
3. **依赖方向**：`api -> application -> core`；`infra -> application/core`；跨模块 `consumer/infra -> provider/contract`。禁止 handler 临时创建依赖或全局变量。
4. **手动依赖注入**：装配集中在 `internal/app` 与 `module.go`，不引入 wire/dig 框架。
5. **技术栈**：Gin、GORM + SQLite/MySQL、Cobra、Viper、Zap + Lumberjack、swaggo。统一响应通过 `internal/pkg/response` 的 code/message/data 表达。
6. **架构守护**：分层依赖方向由 `scripts/check-layers.sh` 检查，`make verify` 强制执行；详细 `contract` 用法见 `docs/design.md`。

## 后果

- 模块边界清晰，跨模块耦合收敛到最小 `contract`，便于以后拆分服务。
- 新增用例优先放入现有模块的 `application`，只有稳定且与技术设施无关、被多处使用的模型才放入 `core`。
