---
name: pstack-next
description: >-
  Resume and continuously advance the current task according to the
  pstack-workflow rules, enforcing stage gates and pausing only at human
  decision checkpoints (stage 1 approval, stage 4 merge approval, or
  unexpected tradeoffs/blockers) unless the user asks to stop earlier. Use for
  /pstack-next, "按 pstack-workflow 继续推进", "继续推进", "下一步该做什么".
---

# pstack-next

以本插件自带的 [rules/AGENTS.md](../../rules/AGENTS.md)（若用户本地存在覆盖规则 `~/.gemini/config/rules/pstack-workflow.md` 则优先读取该文件）为唯一事实源，定位当前任务所处阶段、强制核查门禁，**在不需要人类决策时自动连续推进**，只在真正的人工卡点停下汇报并等待拍板（若用户明确指定“做到某阶段先停”，则按指定位置停靠）。

## 执行步骤

### 1. 读取规则与盘点现场（只读）
1. 读取本插件目录中的 `../../rules/AGENTS.md`（相对于本 `SKILL.md` 所在目录；若存在 `~/.gemini/config/rules/pstack-workflow.md` 则一并参考并以用户个人覆盖为准），确认各阶段职责、skill 选型与硬门禁（不凭记忆猜测）。
2. 结合当前对话进展与工作区只读状态判断现状（如果在 Git 仓库内，只读检查 `git status`、`git branch --show-current`、`git log -n 5 --oneline`；涉及 PR 时只读检查 PR 状态）。

### 2. 判定起点并按卡点连续推进
根据当前现状，直接按对应区段推进到**下一个人工卡点**：

- **区段 A（阶段 1：动手前对齐 → 停在卡点 1）**
  - 适用：需求/方案尚未形成 4 项对齐清单，或尚未拿到用户明确同意动手（且用户未说“直接改 / 不用确认”）。
  - 动作：只读摸底并补齐 4 项对齐清单，**严禁修改任何代码或执行变更型命令**，停下等待用户拍板。
- **区段 B（阶段 2 → 阶段 3 → 阶段 4 自动连推 → 停在卡点 2）**
  - 适用：阶段 1 已获明确同意，但尚未完成阶段 4 的独立审查与合入摘要。
  - 动作：从当前未完成的阶段接续，**无需中间停顿**，按顺序连续执行：
    1. **阶段 2（编码执行）**：小改动直接改；正经需求切独立 `git worktree` 并完整进入 `poteto-mode` 实现；
    2. **阶段 3（合并前自检）**：完成真实运行验证（`verify` / 实测输出 / 性能 `benchmark-checklist`）、`deslop`、`no-comments` 及必要的 `blast-radius`（未通过严禁进入阶段 4）；
    3. **阶段 4（独立审查与合入把关）**：执行 `thermos` / `interrogate` 独立审查，修掉确认问题并复验，输出合入摘要（PR 仓库则开 Ready PR）。
  - 停靠：**在阶段 4 结束处停下**，等待用户明确确认合入 `main`。
- **区段 C（阶段 5：合入、清理与按需复盘 → 收工）**
  - 适用：阶段 4 已获用户明确确认合入 `main`（或 PR 仓库进入盯盘合入与收尾）。
  - 动作：合入本地 `main` 并普通 `git push` 到远端（严禁 `--force`；PR 仓库走 `babysit`），确认同步后清理本次 `git worktree`、已合并分支与中途临时产物，按需执行 `correct` / `reflect` / `maintain-verification-skill`（本次未踩坑可直接跳过）。
- **独立代码 Review 路由**
  - 适用：用户只是在审某个已有分支或 PR（无需改代码）。
  - 动作：不触发阶段 1 改动门禁，直接按 Review 路由跑完对应 skill 并汇报。

### 3. 中途提前暂停条件（仅以下情况才中途打断用户）
1. 遇到规范/需求未覆盖的产品或交互取舍，需要用户做偏好决策；
2. 实证或检查持续失败且无法自行排除（例如同一前提修两次仍失败）；
3. 遇到不可逆操作或破坏性风险（`force-push` 共享分支、线上部署、删数据、清理 `worktree` 时发现未提交/未追踪改动或 `.env` 等本地配置）；
4. 用户在当轮明确要求在某个具体阶段提前停下（如“先做到阶段 2 停”）。

### 4. 开跑提示与卡点汇报
- **开跑前**：先用不超过 3 行亮明「当前定位 / 本轮将连续推进的阶段与 skills / 预计停靠卡点」，随后直接执行。
- **停在卡点或收工时**：用简洁中文汇报：
  1. **本轮完成了什么**：跨过了哪些阶段、改了哪些文件（带链接）以及各阶段真实运行/审查证据；若包含前端/UI 实机验证且已产出截图，直接按 `/ketchup` 风格内嵌关键证据截图（只嵌本轮已有产物，不额外重跑）。
  2. **当前卡点与需要你拍板的项**：明确告知下一步将执行什么（如进入阶段 2 写代码，或进入阶段 5 合入并 `git push` 到 `main` + 清理 `worktree`），等你确认继续。
