---
name: pstack-next
description: >-
  Resume and advance the current task through the pstack-workflow stages.
  Enforces stage gates and pauses only at stage 1 approval, stage 4 merge
  approval, or unexpected tradeoffs and blockers unless the user asks to stop
  earlier. Use for /pstack-next, "按 pstack-workflow 继续推进", "继续推进",
  or "下一步该做什么".
---

# pstack-next

读取本插件的 [rules/AGENTS.md](../../rules/AGENTS.md) 作为工作流规则来源。如果用户本地存在 `~/.gemini/config/rules/pstack-workflow.md`，以用户本地文件覆盖为准。定位当前任务所处阶段并检查前置门禁。不需要用户做决定时自动连续推进，只在人工确认点暂停并汇报。用户明确要求在某个阶段暂停时，按要求停下。

## 执行步骤

### 1. 读取规则与检查现场

1. 读取相对于本 `SKILL.md` 的 `../../rules/AGENTS.md`。如果存在 `~/.gemini/config/rules/pstack-workflow.md`，同时读取并以该文件为准。
2. 结合对话进度和工作区只读状态判断现状。在 Git 仓库内只读运行 `git status`、`git branch --show-current` 和 `git log -n 5 --oneline`。涉及 PR 时只读查询 PR 状态。

### 2. 判定起点并推进到下一个确认点

- 处于阶段 1 时，即需求或方案尚未形成 4 项对齐清单，或者尚未收到用户明确同意动手且用户未要求直接修改。只读调研并输出 4 项对齐清单，禁止修改代码文件或执行变更型命令，完成后暂停等待用户确认。
- 阶段 1 已获用户同意，但尚未完成阶段 4 的独立审查与合入摘要时，从当前未完成的阶段接续，连续执行以下 3 步直到阶段 4 结束：
  1. 阶段 2 编码执行。小改动直接修改当前工作区。正经需求创建独立 `git worktree` 并按 `poteto-mode` 实现。
  2. 阶段 3 合并前自检。只跑受改动影响范围的增量验证，阶段 2 刚跑过且未改代码不重复跑，性能改动过 `benchmark-checklist`，过一遍 diff 做 `deslop` 并顺手删废话注释，大改动或用户点名时再单独跑 `no-comments`，影响外部调用方时跑 `blast-radius`。阶段 3 未通过前禁止进入阶段 4。
  3. 阶段 4 独立审查与合入确认。常规需求只跑单通道 `thermo-nuclear-review`，高风险或跨模块大改动再跑完整 `thermos` 或 `interrogate`，修复有效问题并只重跑受影响验证，输出合入摘要。要求走 PR 的仓库在此步创建 Ready PR。完成后暂停，等待用户确认合入 `main`。
- 阶段 4 已获用户确认合入 `main`，或 PR 仓库进入盯盘合入阶段时，执行阶段 5。将开发分支合入本地 `main` 并普通 `git push` 到远端，禁止 `--force`。PR 仓库用 `babysit` 盯盘合入。确认合入并同步后，清理本次 `git worktree`、已合并分支和中途临时产物。本次任务踩过坑或需要同步验证脚本时，按需运行 `correct`、`reflect` 或 `maintain-verification-skill`。
- 用户只是要求 Review 已有分支或 PR 时，不修改代码，不触发阶段 1 门禁，直接按独立代码 Review 路由跑完对应 skill 并汇报。

### 3. 提前暂停条件

仅在遇到以下 4 种情况时中途暂停并询问用户：

1. 出现需求未覆盖的产品或交互取舍。
2. 验证或检查连续失败，且同一前提下修复两次仍未解决。
3. 遇到不可逆操作或数据丢失风险，包括强推共享分支、线上部署、删除数据，以及清理 `git worktree` 时发现未提交文件、未追踪文件或 `.env` 等被忽略配置。
4. 用户在当前消息中明确要求在某个阶段停下，例如先做到阶段 2 暂停。

### 4. 启动提示与汇报

开始执行前，用不超过 3 行写明当前阶段、本轮将连续推进的阶段与 skills，以及预计暂停点，然后直接执行。

到达确认点或全部完成时，用简洁中文汇报以下 2 项：

1. 本轮完成了哪些阶段、修改了哪些文件，附上文件链接与各阶段真实运行或审查结果。如果本轮包含前端或 UI 实机验证且已产出截图，按 `/ketchup` 风格内嵌已有关键截图，不额外重跑。
2. 当前所处确认点以及下一步将执行的操作，等待用户确认。
