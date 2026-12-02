---
name: pstack-next
description: >-
  Resume and advance the current task by one stage according to the
  pstack-workflow rules. Use for /pstack-next, "按 pstack-workflow 继续推进",
  "继续推进", "下一步该做什么", or whenever the user wants the agent to check
  the current development stage, enforce stage gates, invoke the matching
  pstack skills, and stop after finishing that single stage.
---

# pstack-next

以本插件自带的 [rules/AGENTS.md](../../rules/AGENTS.md)（若用户本地存在覆盖规则 `~/.gemini/config/rules/pstack-workflow.md` 则优先读取该文件）为唯一事实源，定位当前任务所处阶段、核查前置门禁，**每次只推进一个阶段**，完成后停下汇报并等待用户确认下一步。

## 执行步骤

### 1. 读取规则与盘点现场（只读）
1. 读取本插件目录中的 `../../rules/AGENTS.md`（相对于本 `SKILL.md` 所在目录；若存在 `~/.gemini/config/rules/pstack-workflow.md` 则一并参考并以用户个人覆盖为准），确认各阶段职责、skill 选型与硬门禁（不凭记忆猜测）。
2. 结合当前对话进展与工作区只读状态判断现状（如果在 Git 仓库内，只读检查 `git status`、`git branch --show-current`、`git log -n 5 --oneline`；涉及 PR 时只读检查 PR 状态）。

### 2. 判定当前阶段与核查门禁
将现状映射到以下 6 个位置之一：
- **阶段 1（动手前对齐）**：需求/方案尚未形成 4 项对齐清单，或尚未收到用户明确同意动手。
- **阶段 2（编码执行）**：阶段 1 已获明确同意，但代码实现或对应改动尚未完成。
- **阶段 3（合并前自检）**：代码已改完，但尚未完成实证验收（`verify` / 真实运行输出 / 性能 `benchmark-checklist`）、`deslop`、`no-comments` 或必要的 `blast-radius`。
- **阶段 4（独立审查与合入把关）**：阶段 3 已通过，待执行 `thermos` / `interrogate` 独立审查并输出合入摘要等待用户确认（PR 仓库则开 Ready PR）。
- **阶段 5（合入主干、清理与按需复盘）**：阶段 4 已获用户确认，执行合入本地 `main` 并普通 `git push` 到远端（PR 仓库则 `babysit` 盯盘合入），随后清理本次 `git worktree`、已合并分支与中途临时产物，按需执行 `correct` / `reflect` / `maintain-verification-skill`。
- **独立代码 Review 路由**：用户只是在审某个已有分支或 PR（无需改代码，直接按 Review 路由执行，不触发阶段 1 改动门禁）。

**门禁硬规则（不得跳过）**：
- 若阶段 1 尚未拿到用户明确拍板（且用户未说“直接改 / 不用确认”），**严禁**跳入阶段 2 修改任何代码或执行变更型命令；先停在阶段 1 补齐对齐清单。
- 若阶段 3 未完成真实运行验证或噪音清理，**严禁**直接进入阶段 4 审查或合入；先补完阶段 3。
- 阶段 5 合入并 `git push` 到 `main` 前必须已获阶段 4 的用户明确确认；其他不可逆操作（force-push 共享分支、线上部署、删数据）必须暂停并征得用户明确确认。

### 3. 亮明定位并推进“这一个阶段”
先用不超过 3 行告诉用户本次推进计划：
- **当前定位**：所处阶段 + 已完成项 / 未满足的门禁（如有）
- **本步动作**：本阶段将读取并调用哪些 `pstack` skills（按工作流规则路由）

随后直接执行**仅此一个阶段**的工作（按对应 `pstack` skill 的 `SKILL.md` 执行；若进入阶段 2 的非微小改动，完整读取并进入 `poteto-mode`；单文件局部微调则按规则不启用 `poteto-mode`）。

### 4. 单阶段收尾与停靠
完成当前阶段后**立即停止，不要自动跨入下一个阶段**，用简洁中文汇报：
1. **本阶段结果**：做了什么、改了哪些文件（带链接）及真实运行/检查证据；若本阶段包含前端/UI 实机验证且已产出截图，直接按 `/ketchup` 风格内嵌关键证据截图（只嵌本轮已有产物，不额外重跑）。
2. **下一阶段预告**：接下来按工作流规则应进入哪个阶段、预计调用哪些 skills。
3. **等待确认**：请用户确认继续（或直接发 `/pstack-next` 进入下一阶段）。
