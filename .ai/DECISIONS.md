# Decisions

## D-001: 选用 superpowers-zh 技能框架
- **日期**: 2026-05-09
- **原因**: 提供中文开发工作流的 20 个 AI 技能，覆盖需求分析、代码审查、Git 工作流、测试驱动开发等
- **影响**: AI 助手在开发中会遵循 skill 引导流程，提升代码质量和开发效率

## D-002: 选用 ui-ux-pro-max + frontend-design 双 skill 组合
- **日期**: 2026-05-09
- **原因**: 前端界面开发需要审美方向（frontend-design）和设计系统实现（ui-ux-pro-max）两个维度的配合
- **影响**: 所有前端界面开发必须先加载这两个 skill，确保设计质量和实现一致性

## D-003: 选用 planning-with-files 文件化任务规划
- **日期**: 2026-05-09
- **原因**: 实现 Manus AI 的上下文工程模式，用持久化 Markdown 文件（task_plan.md / findings.md / progress.md）替代易失的上下文窗口，防止目标漂移和错误重复
- **影响**: 所有多步骤任务必须先创建 task_plan.md 文件

## D-004: 选用 ralph 自主化编码循环
- **日期**: 2026-05-09
- **原因**: 实现 AI 自主编码循环，支持 prototype（快速原型）和 production（全质量）两种模式，适用于批量任务和离开键盘自动编码
- **影响**: 批量开发任务可使用 ralph 配置文件进行循环执行和自动提交
