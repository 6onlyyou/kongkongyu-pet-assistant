#!/bin/bash
# Works with the Bash 3.2 supplied by macOS.
set +x
set -euo pipefail
PATH=/usr/bin:/bin:/usr/sbin:/sbin
export PATH

name='空鱼桌面宠物'
bundle_id='com.konkonyu.petsjicwu.macos'
minimum='1.1.10'
website='https://www.konkonyu.com/'
requirement='identifier "com.konkonyu.petsjicwu.macos" and anchor apple generic and certificate 1[field.1.2.840.113635.100.6.2.6] and certificate leaf[field.1.2.840.113635.100.6.1.13] and certificate leaf[subject.OU] = "TDY9DZB5HZ"'
script_dir=$(cd "$(dirname "$0")" && pwd -P)
work='' mount='' stage=''
install_only=0 provided=0 code='' invite_args=()

die() { printf '%s\n' "$*" >&2; exit 1; }
usage() { printf '%s\n' '用法: bash scripts/install-mac.sh [--share 桌宠分享口令 | --claim-code 活动码 [--invite-code 好友邀请码] | --install-only]'; }
cleanup() {
    if [[ -n $stage ]]; then rm -rf -- "$stage"; fi
    if [[ -n $mount ]] && ! hdiutil detach "$mount" >/dev/null; then
        printf '可在 Finder 中推出安装映像：%s\n' "$mount" >&2
        return
    fi
    if [[ -n $work ]]; then rm -rf -- "$work"; fi
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

validate_code() {
    case "$1" in ''|*[[:space:][:cntrl:]]*|*\"*|*\\*) die '请检查领取码：不允许空白、控制字符、英文双引号或反斜杠。' ;; esac
    local bytes
    bytes=$(printf '%s' "$1" | iconv -f UTF-8 -t UTF-16LE | wc -c)
    (( bytes <= 40 )) || die '领取码不能超过 20 个字符。'
}
at_least() {
    awk -v v="$1" -v min="$2" 'BEGIN {
        if (v !~ /^[0-9]+(\.[0-9]+)*$/ || min !~ /^[0-9]+(\.[0-9]+)*$/) exit 1
        n=split(v,a,"."); m=split(min,b,".")
        for (i=1; i<=n || i<=m; i++) {
            if (a[i]+0>b[i]+0) exit 0
            if (a[i]+0<b[i]+0) exit 1
        }
    }'
}
info() { /usr/libexec/PlistBuddy -c "Print :$2" "$1/Contents/Info.plist"; }
official() {
    [[ ! -L $1 && -d $1 ]] &&
        [[ $(info "$1" CFBundleIdentifier 2>/dev/null) == "$bundle_id" ]] &&
        [[ $(info "$1" CFBundleExecutable 2>/dev/null) == "$name" ]] &&
        codesign --verify --deep --strict "$1" >/dev/null 2>&1 &&
        codesign --verify "-R=$requirement" "$1" >/dev/null 2>&1
}
native_build() {
    file -b "$1/Contents/MacOS/$name" | grep -qw "$arch"
}
compatible() {
    at_least "$(info "$1" CFBundleShortVersionString)" "$minimum" && native_build "$1"
}
running_apps() {
    osascript -l JavaScript -e '
        ObjC.import("AppKit");
        function run(argv) {
            var apps = $.NSRunningApplication.runningApplicationsWithBundleIdentifier(argv[0]);
            var paths = [];
            for (var i=0; i<apps.count; i++) paths.push(ObjC.unwrap(apps.objectAtIndex(i).bundleURL.path));
            return paths.join("\n");
        }' "$bundle_id"
}
running_check() {
    running=$(running_apps) || die '无法检查客户端运行状态。请在已登录的 Mac 桌面上重试。'
}
usable_running_app() {
    [[ $running != *$'\n'* && $running != */AppTranslocation/* ]] &&
        ! [[ $running == /Volumes/* && ! -w $(dirname "$running") ]] &&
        official "$running" && compatible "$running" ||
        die '请先从应用菜单正常退出旧版、安装映像中或来源不明的同名客户端，再运行领取助手。'
    client=$running
}
choose_install() {
    local dir path stale='' conflict=''
    for dir in "$HOME/Applications" /Applications; do
        path="$dir/$name.app"
        if [[ ! -e $path && ! -L $path ]]; then continue; fi
        if ! official "$path"; then conflict=$path; continue; fi
        if compatible "$path"; then client=$path; return; fi
        if [[ -z $stale && -w $dir ]]; then stale=$path; fi
    done
    if [[ -n $stale ]]; then dest=$stale; expected=$(stat -f '%d:%i' "$dest"); return; fi
    if [[ -n $conflict ]]; then die "已有同名应用，无法验证来源。请在 Finder 检查后重试：$conflict"; fi
    dir=/Applications
    if [[ ! -w $dir || -e "$dir/$name.app" ]]; then dir="$HOME/Applications"; fi
    [[ ! -L $dir ]] || die "请在 Finder 中确认应用程序目录：$dir"
    mkdir -p "$dir"
    dest="$dir/$name.app"
    [[ -w $dir && ! -e $dest && ! -L $dest ]] || die "当前用户无法安装到 $dest，请使用官网安装方式。$website"
}
publish_app() {
    # renamex_np uses RENAME_EXCL on a new install and RENAME_SWAP on an update.
    # Both paths share a volume. Failure leaves the destination intact.
    osascript -l JavaScript -e '
        ObjC.bindFunction("renamex_np", ["int", ["char *","char *","unsigned int"]]);
        function run(argv) {
            if ($.renamex_np(argv[0],argv[1],Number(argv[2])) !== 0) throw Error("install rename failed");
        }' "$1" "$2" "$3"
}
install_client() {
    local version url hash digest source prepared mode
    work=$(mktemp -d "${TMPDIR:-/tmp}/kongkongyu-install.XXXXXX")
    plutil -convert xml1 -o "$work/release.plist" "$script_dir/../release.json"
    version=$(/usr/libexec/PlistBuddy -c 'Print :macos:version' "$work/release.plist")
    url=$(/usr/libexec/PlistBuddy -c 'Print :macos:url' "$work/release.plist")
    hash=$(/usr/libexec/PlistBuddy -c 'Print :macos:sha256' "$work/release.plist")
    if ! at_least "$version" "$minimum" || ! [[ $hash =~ ^[[:xdigit:]]{64}$ ]]; then
        die "可校验的 Mac 版本尚未发布，请更新本助手或稍后查看官网。$website"
    fi
    [[ $url == https://qiniu.konkonyu.com/* ]] || die '发布清单中的安装包地址无效。'
    printf '正在下载官方 macOS 安装包 %s…\n' "$version"
    curl --fail --silent --show-error --proto '=https' --tlsv1.2 --max-time 600 -o "$work/client.dmg" "$url" ||
        die "无法下载官方安装包，请稍后重试。$website"
    digest=$(shasum -a 256 "$work/client.dmg")
    [[ ${digest%% *} == "$(printf '%s' "$hash" | tr '[:upper:]' '[:lower:]')" ]] ||
        die "安装包 SHA-256 不符，已停止。请更新助手或等待官网发布对应版本。$website"
    mkdir "$work/mount"
    hdiutil attach -readonly -nobrowse -noautoopen -mountpoint "$work/mount" "$work/client.dmg" >/dev/null ||
        die '无法挂载已校验的安装映像。'
    mount="$work/mount"
    source="$mount/$name.app"
    official "$source" || die '无法验证安装包内客户端的签名、开发者或应用标识。'
    [[ $(info "$source" CFBundleShortVersionString) == "$version" ]] || die '安装包版本与发布清单不符。'
    native_build "$source" || die "当前发布的安装包不含这台 Mac 所需的 $arch 版本。$website"
    spctl --assess --type execute "$source" >/dev/null || die 'macOS 未通过对此客户端的安全评估。'
    stage=$(mktemp -d "$(dirname "$dest")/.kongkongyu-install.XXXXXX")
    prepared="$stage/$name.app"
    ditto --rsrc --extattr --qtn "$source" "$prepared"
    official "$prepared" || die '复制后的客户端未通过签名校验，已停止安装。'

    running_check
    [[ -z $running ]] || die '客户端正在运行，请从应用菜单正常退出，然后重新运行助手。'
    mode=4
    if [[ -n $expected ]]; then
        [[ ! -L $dest && -d $dest && $(stat -f '%d:%i' "$dest") == "$expected" ]] && official "$dest" ||
            die '安装期间原有应用发生了变化，请重新运行助手。'
        mode=2
    fi
    publish_app "$prepared" "$dest" "$mode" || die '无法写入应用程序目录。请检查权限或从官网手动安装。'
    client=$dest
}

case "$#" in
    0) ;;
    1) case "$1" in
        --install-only) install_only=1 ;;
        --help|-h) usage; exit 0 ;;
        *) usage >&2; exit 2 ;;
    esac ;;
    4) [[ $1 == --claim-code && $3 == --invite-code && $4 =~ ^[a-zA-Z0-9]{1,16}$ ]] || { usage >&2; exit 2; }
       provided=1; code=$2; invite_args=("--invite-code=$4"); minimum='1.1.11' ;;
    2) case "$1" in
           --share)
               [[ $2 =~ ^([a-zA-Z0-9_-]{1,20})\.([a-zA-Z0-9]{1,16})$ ]] || die '请复制完整的桌宠分享口令。'
               code=${BASH_REMATCH[1]}; invite_args=("--invite-code=${BASH_REMATCH[2]}"); minimum='1.1.11' ;;
           --claim-code) code=$2 ;;
           *) usage >&2; exit 2 ;;
       esac
       provided=1 ;;
    *) usage >&2; exit 2 ;;
esac
[[ $(uname -s) == Darwin ]] || die "此脚本需要 macOS。$website"
if (( provided )); then validate_code "$code"; fi
arch=$(uname -m)
if [[ $(sysctl -n hw.optional.arm64 2>/dev/null || true) == 1 ]]; then arch=arm64; fi
[[ $arch == arm64 || $arch == x86_64 ]] || die "暂不支持这台 Mac 的处理器。$website"

client='' dest='' expected='' running=''
running_check
if [[ -n $running ]]; then
    usable_running_app
else
    choose_install
    if [[ -z $client ]]; then install_client; fi
fi
printf '已确认空鱼桌面宠物 %s：%s\n' "$(info "$client" CFBundleShortVersionString)" "$client"
if (( install_only )); then exit 0; fi
if (( ! provided )); then
    [[ -t 0 ]] || die '请在可交互的终端运行此脚本，以便在本机隐藏输入领取码。'
    printf '请输入领取码（输入隐藏）：' >&2
    IFS= read -rs code || die '已取消输入。'
    printf '\n' >&2
    validate_code "$code"
fi
# A user may have opened another copy while the private code prompt was waiting.
running_check
if [[ -n $running && $running != "$client" ]]; then usable_running_app; fi
open -n -a "$client" --args "--claim-pet=$code" ${invite_args[@]+"${invite_args[@]}"} || die '未能唤起官方客户端，请在客户端输入领取码。'
unset code
printf '%s\n' '已将领取请求交给客户端。请在空鱼窗口查看领取结果。'
