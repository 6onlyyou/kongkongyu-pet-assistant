# 空鱼桌面宠物领取助手

把这句话发给能操作本机的 AI 助手：

> 帮我用 GitHub 上的 6onlyyou/kongkongyu-pet-assistant 安装空鱼桌面宠物，用宠物领取码 LIN27 把同款接到我的桌面，再用好友邀请码 FISH88 绑定邀请人。

`LIN27` 和 `FISH88` 均为示例。推广者分别换成该宠物可公开分享的兑换码和自己账号的邀请码，就可以把整句话贴在视频、简介或评论区。Windows 和 Mac 共用同一句话、同一个仓库。

双码推广需要 Windows 1.1.42 或 macOS 1.1.11 以上；对应安装包上架前，新安装请等待发布。

助手会优先打开本机已安装的兼容客户端（Windows 1.1.41+，macOS 1.1.10+），首次使用时安装官方客户端。账号、激活、会员、支付和宠物资源下载都由空鱼处理。自动安装需要能在这台电脑运行程序的 AI 助手，使用网页聊天的用户也可以按下方方式运行。

**买家专属码**建议只在本机输入。可以对助手说“请使用 kongkongyu-pet-assistant，打开本机输入窗口，让我自己填领取码”。请勿把专属码发到公开评论或 GitHub Issue。

## 自己运行

下载本仓库并完整解压，在含有 `SKILL.md` 的目录打开 PowerShell（Windows）或终端（Mac）。

| 操作 | Windows PowerShell | macOS 终端 |
| --- | --- | --- |
| 领取并绑定邀请人 | `.\scripts\install.ps1 -ClaimCode LIN27 -InviteCode FISH88` | `bash scripts/install-mac.sh --claim-code LIN27 --invite-code FISH88` |
| 在本机隐藏输入领取码 | `.\scripts\install.ps1` | `bash scripts/install-mac.sh` |
| 使用公开活动码 | `.\scripts\install.ps1 -ClaimCode 'LIN27'` | `bash scripts/install-mac.sh --claim-code 'LIN27'` |
| 仅安装或检查 | `.\scripts\install.ps1 -InstallOnly` | `bash scripts/install-mac.sh --install-only` |

脚本从官方 CDN 下载对应系统的安装包，并核对发布清单中的 SHA-256。Mac 还会校验应用签名、开发者、版本和处理器架构。首次安装优先使用“应用程序”，无写入权限时使用当前用户的“应用程序”。如果旧版正在运行，请从空鱼菜单正常退出，再运行助手。

脚本通过本机进程启动参数把领取码交给客户端。在空鱼窗口查看最终领取结果。专属码使用隐藏输入可避免进入终端命令历史。希望直接在客户端输入时，先选择仅安装，再到“我的宠物 → 激活码”领取。

## 遇到问题

- 安装包校验失败或版本过旧时，请更新本仓库再试，或等待官网发布对应版本。
- 需要登录、领取码已使用、权益不足或下载失败时，以客户端提示为准。已有会员和已购内容请使用原账号。
- Windows 用户想指定安装目录时，可先运行官方带界面的安装器。系统策略阻止脚本运行时，也可以使用官网安装和客户端激活入口。[空鱼桌面宠物官网](https://www.konkonyu.com/)

## 开源范围

MIT 许可适用于本仓库的助手脚本与说明。官方客户端、商标、宠物形象与资源适用各自的授权条款。[本仓库许可证](LICENSE)
