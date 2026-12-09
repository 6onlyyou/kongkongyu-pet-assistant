#Requires -Version 5.1
[CmdletBinding(DefaultParameterSetName = 'Claim')]
param(
    [Parameter(ParameterSetName = 'Claim')]
    [string]$ClaimCode,

    [Parameter(ParameterSetName = 'Claim')]
    [ValidatePattern('^[a-zA-Z0-9]{1,16}$')]
    [ValidateNotNullOrEmpty()]
    [string]$InviteCode,

    [Parameter(Mandatory = $true, ParameterSetName = 'Share')]
    [string]$Share,

    [Parameter(Mandatory = $true, ParameterSetName = 'Install')]
    [switch]$InstallOnly
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0
$minimumVersion = [version]'1.1.41'
$hasClaim = $PSBoundParameters.ContainsKey('ClaimCode')
$hasInvite = $PSBoundParameters.ContainsKey('InviteCode')
if ($PSCmdlet.ParameterSetName -eq 'Share') {
    if ($Share -cnotmatch '\A([A-Za-z0-9_-]{1,20})\.([A-Za-z0-9]{1,16})\z') { throw '请复制完整的桌宠分享口令。' }
    $ClaimCode = $Matches[1]
    $InviteCode = $Matches[2]
    $hasClaim = $true
    $hasInvite = $true
}
if ($hasInvite) { $minimumVersion = [version]'1.1.42' }
$website = 'https://www.konkonyu.com/'

function Get-InstalledClient {
    # electron-builder NSIS stores InstallLocation in the app GUID key.
    $keyName = 'Software\9aeaf418-e05a-523b-92e9-264b2ef49720'
    $best = $null
    foreach ($hive in 'CurrentUser', 'LocalMachine') {
        foreach ($view in 'Registry64', 'Registry32') {
            $base = [Microsoft.Win32.RegistryKey]::OpenBaseKey($hive, $view)
            try {
                $key = $base.OpenSubKey($keyName)
                if ($null -eq $key) { continue }
                try {
                    $directory = [string]$key.GetValue('InstallLocation')
                } finally {
                    $key.Dispose()
                }
                if ([string]::IsNullOrWhiteSpace($directory)) { continue }
                $path = Join-Path $directory '空鱼桌面宠物.exe'
                if (-not [IO.File]::Exists($path)) { continue }
                $info = [Diagnostics.FileVersionInfo]::GetVersionInfo($path)
                $version = $null
                if ($info.ProductName -ne '空鱼桌面宠物' -or $info.CompanyName -ne 'konkonyu' -or
                    -not [version]::TryParse($info.ProductVersion, [ref]$version)) { continue }
                if ($null -eq $best -or $version -gt $best.Version) {
                    $best = [pscustomobject]@{ Path = $path; Version = $version }
                }
            } finally {
                $base.Dispose()
            }
        }
    }
    return $best
}

function Install-OfficialClient {
    $releaseFile = Join-Path (Split-Path -Parent $PSScriptRoot) 'release.json'
    $release = Get-Content -LiteralPath $releaseFile -Raw -Encoding UTF8 | ConvertFrom-Json
    if ([version]$release.version -lt $minimumVersion -or
        [string]$release.sha256 -notmatch '\A[0-9a-fA-F]{64}\z') {
        throw "可校验的新版本尚未发布。请稍后更新本助手，或在官网查看发布进度。$website"
    }
    $uri = [uri]$release.url
    if (-not $uri.IsAbsoluteUri -or $uri.Scheme -ne 'https' -or
        $uri.Host -ne 'qiniu.konkonyu.com' -or -not $uri.IsDefaultPort -or $uri.UserInfo) {
        throw '发布清单中的安装包地址无效，请重新获取官方助手。'
    }
    $tempDir = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($tempDir)
    $installer = Join-Path $tempDir 'windowspet.exe'
    try {
        Write-Host "正在下载官方 Windows 安装包 $($release.version)…"
        $oldTls = [Net.ServicePointManager]::SecurityProtocol
        $ProgressPreference = 'SilentlyContinue'
        try {
            [Net.ServicePointManager]::SecurityProtocol = $oldTls -bor [Net.SecurityProtocolType]::Tls12
            Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $installer -MaximumRedirection 0
        } catch {
            throw "暂时无法下载官方安装包。请稍后重试，或查看官网。$website"
        } finally {
            [Net.ServicePointManager]::SecurityProtocol = $oldTls
        }
        $actual = (Get-FileHash -LiteralPath $installer -Algorithm SHA256).Hash
        if ($actual -ne $release.sha256) {
            throw "安装包与此版本的 SHA-256 不符，已停止安装。请更新助手或等待官网发布对应版本。$website"
        }
        Write-Host '校验通过，正在运行官方安装程序…'
        $setup = Start-Process -FilePath $installer -ArgumentList '/S' -PassThru
        try {
            $setup.WaitForExit()
            if ($setup.ExitCode -ne 0) {
                throw "官方安装程序退出，状态码 $($setup.ExitCode)。请从官网检查安装情况。$website"
            }
        } finally {
            $setup.Dispose()
        }
    } finally {
        if ([IO.File]::Exists($installer)) { [IO.File]::Delete($installer) }
        if ([IO.Directory]::Exists($tempDir)) { [IO.Directory]::Delete($tempDir) }
    }
}

function Assert-ClaimCode([string]$Value) {
    if ([string]::IsNullOrEmpty($Value) -or $Value.Length -gt 20 -or $Value -match '[\s\p{Cc}"\\]') {
        throw '领取码应为 1 至 20 个字符，不能含空白、控制字符、英文双引号或反斜杠。请核对原码。'
    }
}

if ($env:OS -ne 'Windows_NT' -or -not [Environment]::Is64BitOperatingSystem) {
    throw "这个助手适用于 64 位 Windows。其他设备请到官网下载。$website"
}
if ($hasClaim) { Assert-ClaimCode $ClaimCode }
$client = Get-InstalledClient
if ($null -eq $client -or $client.Version -lt $minimumVersion) {
    Install-OfficialClient
    $client = Get-InstalledClient
    if ($null -eq $client -or $client.Version -lt $minimumVersion) {
        throw "未找到支持领取的已安装版本（需要 $minimumVersion 或更新版本）。请查看官网或稍后重试。$website"
    }
}
Write-Host "已确认安装空鱼桌面宠物 $($client.Version)。"
if ($InstallOnly) { return }

if (-not $hasClaim) {
    $secret = Read-Host -Prompt '请在本机输入领取码（输入隐藏）' -AsSecureString
    $buffer = [IntPtr]::Zero
    try {
        $buffer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secret)
        $ClaimCode = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($buffer)
    } finally {
        if ($buffer -ne [IntPtr]::Zero) { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($buffer) }
        $secret.Dispose()
    }
    Assert-ClaimCode $ClaimCode
}
try {
    $launchArgs = @("--claim-pet=$ClaimCode")
    if ($hasInvite) { $launchArgs += "--invite-code=$InviteCode" }
    Start-Process -FilePath $client.Path -ArgumentList $launchArgs
} catch {
    throw '未能打开官方客户端，请从桌面快捷方式打开空鱼桌面宠物并在客户端输入领取码。'
} finally {
    $ClaimCode = $null
}
Write-Host '已将领取请求交给客户端。请在空鱼窗口查看领取结果。'
