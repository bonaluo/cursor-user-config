---
name: sync-cursor-user-profile
description: 将本机 `~/.cursor` 的 Cursor 用户 profile 同步到 GitHub 仓库 `cursor-user-config`（分支名由 `whoami` 清洗后的结果生成），并仅上传 `rules/`、`skills/`、`commands/`、`agents/`、`hooks/`，以及与 `mcp.json + extensions/extensions.json + plugins` 相关的“列表类 json 清单”（对 `mcp.json` 做脱敏）。当用户提出“同步/导出 Cursor 用户 profile 到 GitHub”时使用。
---

# 同步 Cursor 用户 Profile（GitHub）

## 何时使用

当用户提出“同步 Cursor 用户 profile / 同步 ~/.cursor / 导出 cursor 配置到 GitHub”之类的请求时使用。

## 同步步骤

1. 读取本机的 `~/.cursor`。
2. 生成一个暂存目录，把以下内容拷贝到暂存目录（源目录不存在则跳过）：
   - `rules/`
   - `skills/`
   - `commands/`
   - `agents/`
   - `hooks/`
   - `mcp.json`（后续在暂存目录里先脱敏）
   - `extensions/extensions.json`
   - `plugins/` 中“列表类 json 文件”（只拷贝 json 清单文件，不拷贝其它大目录内容）
3. 在暂存目录内对 `mcp.json` 做脱敏：把疑似敏感字段的值替换为固定占位符（例如 `[redacted]`），并确保文件仍能被解析为 JSON。
4. 生成分支名：
   - 取 `whoami` 输出
   - 清洗非法字符（用 `-` 替换非 `A-Za-z0-9-`）
   - 去掉前后 `-`，并避免分支名为空
5. 在暂存目录初始化 git，并提交暂存目录内容。
6. 将暂存目录远端设置为 `https://github.com/bonaluo/cursor-user-config.git`（或用户提供的仓库地址），并推送到上一步得到的分支名。
7. 输出结果给用户：给出仓库链接、分支名，以及本次上传的文件/目录清单（至少包含 `rules/`、`skills/`、`mcp.json`、`extensions/extensions.json`、`plugins` 下的 json 清单文件）。

## 输出核对清单

- 仓库与分支：`cursor-user-config` + 分支名（来自 `whoami` 清洗）
- 上传内容：`rules/`、`skills/`、`commands/`、`agents/`、`hooks/`、`mcp.json`、`extensions/extensions.json`、`plugins` 的 json 清单文件
- 安全性：`mcp.json` 已脱敏（包含占位符如 `[redacted]`）

