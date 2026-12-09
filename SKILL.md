---
name: kongkongyu-pet-assistant
description: 在 64 位 Windows 上安装或打开空鱼桌面宠物官方客户端，并将用户提供的领取码交给客户端兑换。适用于用户要求安装空鱼、用领取码接回指定宠物或仅安装客户端。
---

# 空鱼桌面宠物领取助手

在用户希望安装的 Windows 电脑上运行本仓库的 `scripts/install.ps1`。脚本会识别本机版本，必要时下载并校验官方安装包，再调用客户端。保留脚本与上一级 `release.json` 的目录关系。以本机可执行的技能目录为起点解析路径。

- **仅安装**。运行 `.\scripts\install.ps1 -InstallOnly`。
- **用户自己输入领取码**。在用户能看到和操作的 PowerShell 窗口里运行 `.\scripts\install.ps1`，让用户在隐藏提示处输入。后台终端不可交互时，可以从技能根目录用下面的命令打开本机输入窗口。
- **公开活动码**。用户要求使用宣传视频或活动中给出的推广码时，直接调用脚本。例如活动码为 `LIN27`，可运行 `.\scripts\install.ps1 -ClaimCode 'LIN27'`。这个例子只供演示。对于字母、数字、下划线和连字符组成的公开码，可按示例替换；其他输入使用工具的独立参数传递，避免拼接可执行文本。
- **买家专属码**。用户已主动提供并要求兑换时，可以通过工具的独立参数或已在内存里的字符串变量传给 `-ClaimCode`。避免将买家专属码回显、写入命令历史或发到公共渠道。如果当前工具会直接展示或记录命令文本，使用本机隐藏输入。
- **助手没有本机执行能力**。向用户给出 README 中的本机运行方式和官网入口。

```powershell
$scriptPath = (Resolve-Path -LiteralPath '.\scripts\install.ps1').Path
Start-Process powershell.exe -ArgumentList ('-NoProfile -NoExit -File "{0}"' -f $scriptPath)
```

显示“已将领取请求交给客户端”表示已发起领取。只有客户端或用户确认成功，才报告领取成功。需要用户登录、处理会员权益或确认付款时，交由其在官方客户端完成。哈希不符、版本未发布或系统策略阻止执行时，使用脚本的错误提示和官网安装入口。[空鱼桌面宠物官网](https://www.konkonyu.com/)
