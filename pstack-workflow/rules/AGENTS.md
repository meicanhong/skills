# pstack 开发工作流规范

执行开发任务时，按阶段调用对应的 `pstack` skills。不要跳过实证验证，也不要把重流程套用在微小改动上。

## 阶段 1：动手前对齐

此规则优先于 `poteto-mode` 的 `Just do it` 和 `Never block on the human`。除非用户明确要求直接修改或跳过确认，否则在用户确认方案前禁止修改任何代码文件或执行变更型命令。只读调研不受限制。

- 修改存量系统前，先用 `how` 查清代码流向、影响范围与分层归属。涉及历史设计或阈值时，用 `why` 查证原始动机。
- 需求模糊或表述粗糙时，用 `sharpen` 补齐深度，或用 `reframe` 对齐专业概念，把隐藏边界和假设问清楚。
- 动手前用 `in-your-own-words` 输出对齐清单，包含以下 4 项：
  1. 目标与范围，写明要解决什么问题以及不包含什么。
  2. 拟定方案与预计改动文件。大改动先给出 `architect` 接口设计或 `Multi-phase plan`。
  3. 需要用户决定的方案或交互取舍，附上对比和推荐项。
  4. 验收标准，说明改完后用什么真实检查证明通过。
- 收到用户明确同意后，再进入阶段 2。

## 阶段 2：编码执行

- 单文件或局部微调在阶段 1 确认后直接修改当前工作区，并运行真实检查验证。这类改动不创建 `git worktree`，也不启用 `poteto-mode`。纯问答跳过阶段 1。
- 新需求、疑难 Bug、跨文件改动或重构从主干创建独立 `git worktree`，不要修改主工作区。随后进入 `poteto-mode` 按对应 playbook 执行：
  1. 跨函数或模块边界的改动先用 `architect` 定好数据结构、类型与接口。多方案难以取舍时用 `prototype` 或 `arena` 对比择优。
  2. 派发干净的 subagent 在独立 `git worktree` 中实现。可独立拆分的切片用 `swarm` 并行处理。存在低成本本地单元测试目标时用 `tdd`。
  3. 按可验证单元拆成有序的小 commit。

## 阶段 3：合并前自检

- 优先运行项目级 `verify` skill 或真实命令验证行为，不能把编译通过当作验证完成，遵循 `prove-it-works`。涉及性能优化或基准数据时，先用 `benchmark-checklist` 核验数据。
- 提交前运行 `deslop` 删除冗余的 AI 生成代码。评审前运行 `no-comments` 删除无意义注释。
- 改动可能影响 diff 外部调用方时，运行 `blast-radius` 并通过真实运行证明安全。

## 阶段 4：独立审查与合入确认

- 常规分支运行 `thermos` 做安全、正确性与代码质量双审。高风险或有争议的设计运行 `interrogate`，只保留经实际运行复现的问题。发现有效问题后立即修复并重新验证。
- 默认采用本地合入模式。按 `unslop` 和 `technical-writing` 规范输出合入摘要，依次写清 `Why`、`What changed`、`Blast Radius` 和 `Verification`，随后暂停等待用户确认合入 `main`。
- 如果目标仓库要求走 PR 流程，例如 `main` 分支受保护，此步改为直接创建 Ready PR，正文沿用上述摘要结构。

## 阶段 5：合入主干、清理与复盘

- 收到用户确认后，将开发分支合入本地 `main`，再执行普通 `git push` 到远端 `main`。禁止使用 `--force`。没有远端仓库时仅合入本地。走 PR 流程的仓库用 `babysit` 跟踪 CI、解决冲突并处理 Review 评论直至合入。长对话中断后回归时用 `ketchup` 同步进度。
- 确认改动已合入 `main` 且远端已同步，或确认放弃该分支后，执行清理。删除本次创建的 `git worktree`，运行 `git worktree remove` 和 `git worktree prune`。删除已合并的本地开发分支。删除临时复现脚本、未提交的 `todo.md`、`.audit/`、临时日志和验证截图。如果目录内存在未提交文件、未追踪文件，或者 `.env` 等被忽略的本地配置，先列出清单，经用户确认后再删除。
- 本次任务没有踩坑时可以直接跳过复盘。需要沉淀经验时按场景调用：
  - 同类错误被用户纠正过时，运行 `correct`，依次优先用架构约束、类型或 Lint、测试，最后才用规则文档防止复发。
  - 发现可复用的流程改进时，运行 `reflect` 更新对应 skill。
  - 项目演进后，定期运行 `maintain-verification-skill` 同步验证脚本。

## 独立代码 Review 路由

用户直接要求 Review 已有分支或 PR 时，不修改代码，也不触发阶段 1 的改动门禁，按场景选择对应 skill：

- 先看懂陌生或大型 PR 时，用 `teach` 结合 `how` 和 `why` 讲清改动意图与运行流向，再审细节。
- 分支或 PR 全面体检默认用 `thermos`。
- 高风险改动或需要过滤误报时，用 `interrogate` 做多模型对抗审查，只保留实际运行复现的问题。
- 小改动排查外部连带影响时，用 `blast-radius` 检查 diff 外部调用方并实测验证。
- 涉及性能优化的 PR 用 `benchmark-checklist` 核验性能数据与基准方法。
- 只汇总已有 Review 评论用 `get-pr-comments`。需要自动修复评论并推进合入用 `babysit`。
- 审自己或 Agent 刚写完的分支前，先运行 `deslop` 和 `no-comments`。
