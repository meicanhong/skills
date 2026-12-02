# pstack-workflow

面向 Antigravity + `pstack` 的团队 5 阶段开发工作流插件，包含：

- **`rules/AGENTS.md`**：全局常驻的 5 阶段开发规范与独立代码 Review 场景路由（阶段 1 动手前强确认门禁、正经需求独立 `git worktree` 隔离、合并前实证+清理噪音、独立审查把关、合入 `main` + 推送 + 清理收尾）。
- **`skills/pstack-next/SKILL.md`**：`/pstack-next` 单阶段推进器，盘点当前进度、强制校验前置门禁，每次只推完一个阶段即停下汇报等你拍板。

## 前提条件

- 已安装 Antigravity
- 已安装 `pstack` 插件（若尚未安装，可用仓库根目录的 `./install.sh --with-pstack` 一并安装）

## 安装

在仓库根目录执行：

```bash
# 已有 pstack 的同学（默认软链接安装，后续 git pull 即自动更新）
./install.sh

# 还没装 pstack 的新同学（一次性装 pstack + pstack-workflow）
./install.sh --with-pstack

# 需要独立拷贝而非软链接
./install.sh --copy
```

安装完成后，插件位于 `~/.gemini/config/plugins/pstack-workflow`，**新开 Antigravity 对话即可生效**，也可在 Antigravity 的 Customizations / Plugins 页面一键启停。

## 日常使用

1. 直接提需求：Agent 会先按阶段 1 只读摸底并给出 4 项对齐清单，等你拍板后再写代码。
2. 推进下一步：每完成一个阶段，发 `/pstack-next` 推进到下一阶段，跑完本阶段自动停下汇报。
3. 审别人代码：直接发分支或 PR 链接要求 Review，自动按独立代码 Review 路由选用 `teach` / `thermos` / `interrogate` / `blast-radius`。
