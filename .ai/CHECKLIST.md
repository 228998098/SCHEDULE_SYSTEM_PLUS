# Checklist

## 新 session 启动（硬性约束 · 不可跳过）

- [ ] 读取 `.trae/rules/continuity-state-enforcement.md`
- [ ] 读取 `.ai/SESSION_HANDOFF.md`
- [ ] 读取 `PROJECT_STATUS.md` 和 `TODO.md`
- [ ] 读取 `.ai/PROJECT_MEMORY.json`
- [ ] `cd .worktrees/phase1-foundation`
- [ ] `git status` 检查有无未提交修改
- [ ] `flutter analyze` 验证项目状态
- [ ] **以上全绿才能动手**

## 每次修改后
- [ ] `flutter analyze` — 0 issue
- [ ] 如有新增/修改测试：`flutter test`
- [ ] 如有新增文件：`git add` + `git commit`

## 每个 Phase 结束时
- [ ] `flutter analyze` 全绿
- [ ] `flutter test` 全绿
- [ ] `flutter build windows --release` 构建成功
- [ ] 更新 `.ai/PROJECT_MEMORY.json`
- [ ] 更新 `.ai/SESSION_HANDOFF.md`
- [ ] 更新 `PROJECT_STATUS.md`
- [ ] 更新 `TODO.md`

## 安全
- [ ] 绝不提交 secrets 或 keys
- [ ] `git diff` 审查后再 commit
- [ ] 不 push 除非明确要求

## 回合结束前自检（硬性约束）

- [ ] `PROJECT_MEMORY.json` `lastUpdated` 为当前日期
- [ ] `SESSION_HANDOFF.md` 已反映本轮所有改动
- [ ] `TODO.md` 已反映当前进度
- [ ] 如有 Git 提交，提交信息与改动一致
- [ ] **缺任何一项，不结束回合**
