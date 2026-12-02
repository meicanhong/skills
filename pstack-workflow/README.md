# pstack-workflow

面向 Antigravity 和 `pstack` 的 5 阶段开发工作流插件，包含 3 个文件组件：

- `rules/AGENTS.md` 定义全局常驻的 5 阶段开发规范和独立代码 Review 路由。阶段 1 在改代码前强制确认方案。阶段 2 对新需求使用独立 `git worktree`。阶段 3 只跑受影响范围的增量验证，并直接过 diff 做 `deslop` 与注释清理。阶段 4 常规需求跑单通道 `thermo-nuclear-review`，高风险或跨模块大改动再跑完整 `thermos` 或 `interrogate`。阶段 5 负责合入 `main`、推送远端、清理 `git worktree` 与临时产物。
- `skills/pstack-next/SKILL.md` 提供 `/pstack-next` 命令。它会检查当前进度和前置门禁，在不需要人工决策时自动连续推进阶段 2 到阶段 4，只在阶段 1 确认方案、阶段 4 确认合入或遇到取舍和阻塞时暂停。
- `pstack-models.md` 提供推荐的 Antigravity 角色模型配置。主力角色设为 `auto` 以继承主会话选定的模型与思考档位，验证和注释清理角色设为 `flash`，仅保留 `strongest judgment` 为 `pro`。

## 前提条件

- 已安装 Antigravity。
- 已安装 `pstack` 插件。尚未安装时，可以用仓库根目录的 `./install.sh --with-pstack` 一起安装。

## 安装

在仓库根目录执行对应命令：

```bash
# 已安装 pstack，默认以软链接方式安装 pstack-workflow
./install.sh

# 尚未安装 pstack，一次安装 pstack 和 pstack-workflow
./install.sh --with-pstack

# 需要覆盖本地已有的 ~/.gemini/config/pstack-models.md 为团队推荐配置
./install.sh --reset-models

# 需要独立拷贝而非软链接
./install.sh --copy
```

安装完成后，插件位于 `~/.gemini/config/plugins/pstack-workflow`。如果本机尚未存在 `~/.gemini/config/pstack-models.md`，脚本会自动写入团队推荐配置，已存在时默认保留你的个人配置。新开 Antigravity 对话即可生效。你也可以在 Antigravity 的 Customizations 或 Plugins 页面启用或停用该插件。

## 日常使用

1. 直接提出需求。Agent 先执行阶段 1 只读调研并给出 4 项对齐清单，等你确认方案后再修改代码。
2. 方案确认后发送 `/pstack-next` 或要求继续。Agent 自动连续执行阶段 2 编码、阶段 3 自检清理和阶段 4 独立审查，在阶段 4 结束处停下等你确认合入。确认后执行阶段 5，合入 `main`、推送远端并清理 `git worktree`。如需在中途查看结果，在消息里指定停靠阶段即可，例如先做到阶段 2 暂停。
3. 审查他人代码时，直接提供分支名或 PR 链接要求 Review。Agent 按独立代码 Review 路由选用 `teach`、`thermos`、`interrogate` 或 `blast-radius`。
