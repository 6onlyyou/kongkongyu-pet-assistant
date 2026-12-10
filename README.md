# 空鱼桌面宠物领取助手

把这句话发给能操作本机的 AI 助手：

> 帮我用 GitHub 上的 6onlyyou/kongkongyu-pet-assistant#LIN27.FISH88 安装并召唤桌宠。

推广者将 `#` 后两段依次换成可公开分享的宠物兑换码和自己的好友邀请码，保留中间的点。AI 从原消息读取后缀，安装并绑定到当前账号。

Windows 用户把整句发给能操作本机的 AI 即可。助手按本仓库 [SKILL.md](SKILL.md) 的 Windows 步骤直接下载、校验并运行官方 EXE；已安装兼容版本会直接打开客户端。用户无需手动运行 PowerShell。只想安装时去掉后缀，并把“安装并召唤桌宠”换成“仅安装桌宠”。

双码领取需要 Windows 1.1.42 或 macOS 1.1.11 及以上版本。Mac 首次安装需要下载源提供对应版本。账号、会员、支付和宠物资源均由官方客户端处理。

**买家专属码**建议只在本机输入。可以对助手说“请使用 kongkongyu-pet-assistant，打开本机输入窗口，让我自己填领取码”。请勿把专属码发到公开评论或 GitHub Issue。

## 手动运行（可选）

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
