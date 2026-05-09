# Checklist

## 新会话启动
- [ ] 读取 `.ai/PROJECT_MEMORY.json`
- [ ] 读取 `.ai/SESSION_HANDOFF.md`
- [ ] 检查 `git status`
- [ ] 复杂任务：先创建 task_plan.md / findings.md / progress.md（planning-with-files）

## 编码前
- [ ] 检查是否有匹配的 skill
- [ ] 前端界面：加载 frontend-design + ui-ux-pro-max
- [ ] 功能需求：先用 brainstorming skill 分析
- [ ] 新功能/修复：先用 test-driven-development
- [ ] 多步骤任务（3+ 步）：必须用 planning-with-files
- [ ] 批量自动化任务：用 ralph 设置循环执行

## 编码后
- [ ] 运行验证命令（verification-before-completion）
- [ ] 更新 TODO.md
- [ ] 更新 CHANGELOG.md
- [ ] 更新 `.ai/SESSION_HANDOFF.md`

## 安全
- [ ] 不提交密钥/密码
- [ ] 不删除用户内容
- [ ] 先读后写连续性文件
