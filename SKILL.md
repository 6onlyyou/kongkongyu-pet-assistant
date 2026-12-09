---
name: kongkongyu-pet-assistant
description: 在 64 位 Windows 或 macOS 上安装或打开空鱼桌面宠物官方客户端，并把用户提供的领取码交给客户端兑换，并按用户提供的好友邀请码绑定邀请人。适用于用户要求安装空鱼、用活动码接回指定宠物或仅安装客户端。
---

# 空鱼桌面宠物领取助手

若用户发来本仓库地址或仓库全名并带有 `#LIN27.FISH88` 形式的后缀，从用户原消息读取井号后的完整口令。克隆固定仓库时去掉后缀。向用户简述本次会领取宠物并绑定分享者，按下表将口令作为单个参数交给脚本。仅打开 GitHub 页面不会执行安装。

在用户希望安装的那台电脑上，从技能目录运行对应平台的脚本。保留 `scripts/` 与根目录 `release.json` 的位置关系。脚本负责检查已装版本、校验官方安装包并唤起客户端。

| 用户意图 | 64 位 Windows | macOS |
| --- | --- | --- |
| 仓库推广口令 | `.\scripts\install.ps1 -Share LIN27.FISH88` | `bash scripts/install-mac.sh --share LIN27.FISH88` |
| 领取并绑定邀请人 | `.\scripts\install.ps1 -ClaimCode LIN27 -InviteCode FISH88` | `bash scripts/install-mac.sh --claim-code LIN27 --invite-code FISH88` |
| 仅安装 | `.\scripts\install.ps1 -InstallOnly` | `bash scripts/install-mac.sh --install-only` |
| 使用公开活动码 | `.\scripts\install.ps1 -ClaimCode 'LIN27'` | `bash scripts/install-mac.sh --claim-code 'LIN27'` |
| 在本机隐藏输入 | `.\scripts\install.ps1` | `bash scripts/install-mac.sh` |

`LIN27` 是宠物兑换码示例，`FISH88` 是独立的好友邀请码示例。仅传用户提供的值。对于字母、数字、下划线和连字符组成的公开码，可以替换示例；其他输入通过工具的独立参数传递，避免拼接可执行文本。买家专属码由用户主动提供并要求领取时可通过独立参数传递；如果执行工具会回显或记录命令，使用本机隐藏输入。

本机输入需要用户能操作的 PowerShell 或终端。在 Windows 后台终端可从技能根目录打开可见窗口：

```powershell
$scriptPath = (Resolve-Path -LiteralPath '.\scripts\install.ps1').Path
Start-Process powershell.exe -ArgumentList ('-NoProfile -NoExit -File "{0}"' -f $scriptPath)
```

在 Mac 上将不带参数的命令交给用户在可见终端输入，或使用助手能控制的、用户可交互的终端。遇到运行中的旧版 Mac 客户端，让用户从应用菜单正常退出后重试。

只有客户端或用户确认成功，才报告领取成功。“已将领取请求交给客户端”表示已发起领取。需要登录、处理会员权益或确认付款时，由用户在客户端操作。没有本机执行能力或系统策略阻止执行时，提供 README 中对应系统的本机运行方法和官网入口。[空鱼桌面宠物官网](https://www.konkonyu.com/)
