---
alwaysApply: true
---

# 项目状态持续性硬性约束

## 核心铁律

**每次完成任何有意义的修改后，必须立即更新状态文件。** 不允许延迟、不允许积累、不允许因为"改动太小"而跳过。

违反此约束的精神就是违反约束本身。

## 状态文件体系

| 文件 | 更新时机 | 不可协商 |
|------|---------|---------|
| `.ai/PROJECT_MEMORY.json` | 任何文件创建/修改/删除 | ✅ |
| `.ai/SESSION_HANDOFF.md` | 每次完成任务或阶段性暂停 | ✅ |
| `PROJECT_STATUS.md` | 每个 Phase 结束 | ✅ |
| `TODO.md` | 任务增删或状态变更 | ✅ |
| `CHANGELOG.md` | 功能增删修（非琐碎改动） | — |
| `.ai/DECISIONS.md` | 任何架构/技术选型决定 | ✅ |

## 触发条件（何时必须更新）

以下任一操作发生后，必须在当前回合结束前更新 `PROJECT_MEMORY.json` 和 `SESSION_HANDOFF.md`：

- 创建新文件
- 修改现有文件（哪怕一行）
- 删除文件
- 执行 `flutter analyze` 或 `flutter test` 或 `flutter build`
- 添加依赖
- 修改 `pubspec.yaml`
- 修改任何 `.ai/` 文件本身
- Git commit

**"改动太小"不是跳过借口。** 如果你改了代码，就必须更新。

## 更新内容

### PROJECT_MEMORY.json 必须更新

- `lastUpdated` 时间戳
- `lastVerified` 为最近一次 `flutter analyze` 结果
- `implemented` 数组追加本次新增项
- `importantFiles` 如有新增关键文件则追加
- `currentStage` 如阶段推进则更新
- `knownLimitations` 增减

### SESSION_HANDOFF.md 必须更新

- **上次完成的工作**（具体到文件级别）
- **当前代码状态**（Git 状态、有无未提交修改）
- **下一步推荐任务**（按优先级排序）
- **已知风险**
- **千万别忘记**（路径、命令、依赖）

### TODO.md 必须更新

- 已完成项打勾 `[x]`
- 新发现的任务追加
- 优先级调整

## 新会话恢复协议

**任何新窗口/新会话必须首先执行以下步骤（优先级最高）：**

1. 读取 `.ai/SESSION_HANDOFF.md`
2. 读取 `.ai/PROJECT_MEMORY.json`
3. 读取 `PROJECT_STATUS.md`
4. 读取 `TODO.md`
5. 执行 `cd .worktrees/phase1-foundation`
6. 执行 `flutter analyze` 验证当前状态
7. 查看 `git status` 确认无遗留修改

**未执行以上步骤前，不得进行任何代码修改。**

## 窗口无关性

- 无论哪个窗口、哪个 Agent、哪个模型
- 无论上下文长短
- 无论之前是否有过对话

**一律：先读状态文件，再动手。**

## 红线 — 停下来

以下任一情况意味着违规，必须停下来补全状态文件：

- 修改了代码但 `PROJECT_MEMORY.json` 的 `lastUpdated` 不是今天
- `SESSION_HANDOFF.md` 中"上次完成的工作"与 git log 最近一次提交不匹配
- `TODO.md` 中已完成项未打勾
- 新文件未出现在 `importantFiles` 中

**以上所有都意味着：放下手头工作，先补全状态文件。**

## 防绕过条款

| 合理化借口 | 现实 |
|-----------|------|
| "改动太小不值得更新" | 小改动积累 = 状态断裂。立即更新。 |
| "我后面一起更新" | 后面你忘了。立即更新。 |
| "先做完这个功能再更新" | 做完功能你可能被新窗口接替。立即更新。 |
| "只是改了个常量" | 常量会影响编译。立即更新。 |
| "只是格式化/注释" | 那也是文件变更。立即更新。 |
| "这个窗口马上就关了" | 那更应该留清楚状态。立即更新。 |
| "我已经在这轮对话里说过做了什么" | 对话记录新窗口不可见。写到文件里。 |
| "这个约束太严格了" | 严格 = 安全。遵守它。 |

## 每次回合结束前自检

- [ ] `PROJECT_MEMORY.json` `lastUpdated` 为当前日期
- [ ] `SESSION_HANDOFF.md` 已反映本轮所有改动
- [ ] `TODO.md` 已反映当前进度
- [ ] 如有 Git 提交，提交信息与改动一致

**缺任何一项，不结束回合。**
