#!/bin/bash
set -euo pipefail

# 独立安装请求查看器，避免修改 Surge.app 导致外层签名失效。
PATCHER_URL='https://dl.nssurge.com/mac/Surge-Dashboard-Patcher-27.2.zip'
PATCHER_SHA256='d91e8f2a9e67a6248ded5c44989b4bf0f5dfc7481e9af36201b57a58f37f6d8a'
SURGE_TEAM_ID='YCKFLA6N72'
DASHBOARD_BUILD='12580'

fail() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

if (( $# > 2 )); then
    fail 'Usage: bash install.sh [Surge.app path] [installation directory]'
fi
[[ "$(uname -s)" == 'Darwin' ]] || fail 'This script requires macOS.'

surge_app="${1:-/Applications/Surge.app}"
install_dir="${2:-$HOME/Applications/Surge 5 Dashboard}"
surge_version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$surge_app/Contents/Info.plist")
case "$surge_version" in
    5|5.*) ;;
    *) fail "This project targets Surge 5.x; found $surge_version." ;;
esac
if [[ "$surge_version" != '5.10.5' ]]; then
    printf 'Note: Surge %s has not been tested; the verified version is 5.10.5.\n' "$surge_version"
fi

# 校验原签名及官方身份，不修改文件、不重新签名。
verify_component() {
    /usr/bin/codesign --verify --strict \
        -R="anchor apple generic and certificate leaf[subject.OU] = \"$SURGE_TEAM_ID\"" \
        "$1"
}

verify_installation() {
    local root="$1"
    local dashboard="$root/Contents/Applications/Surge Dashboard.app"
    local build
    verify_component "$dashboard" || return 1
    verify_component "$root/Contents/Frameworks/Bugsnag.framework" || return 1
    build=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$dashboard/Contents/Info.plist") || return 1
    [[ "$build" == "$DASHBOARD_BUILD" ]] || return 1
    [[ -L "$root/Surge Dashboard.app" ]] || return 1
    [[ "$(/usr/bin/readlink "$root/Surge Dashboard.app")" == 'Contents/Applications/Surge Dashboard.app' ]]
}

print_launcher() {
    printf 'Keep Surge running, then open this independent app in Finder:\n%s\n' "$install_dir/Surge Dashboard.app"
    printf 'The request viewer entry inside Surge 5 still opens its original Dashboard.\n'
}

if [[ -e "$install_dir" || -L "$install_dir" ]]; then
    if verify_installation "$install_dir"; then
        printf 'Reusing the existing Dashboard installation.\n'
        print_launcher
        exit 0
    fi
    fail "Installation directory already exists and was left unchanged: $install_dir. Choose another directory."
fi

framework="$surge_app/Contents/Frameworks/Bugsnag.framework"
verify_component "$framework" || fail 'The installed Bugsnag framework did not pass the Surge signature check.'

install_parent="$(dirname "$install_dir")"
mkdir -p "$install_parent"
install_parent="$(cd "$install_parent" && pwd -P)"
install_dir="$install_parent/$(basename "$install_dir")"
work_dir="$(mktemp -d "$install_parent/.surge5-dashboard-fix.XXXXXX")"
trap 'rm -rf -- "$work_dir"' EXIT

printf 'Downloading the official Dashboard package...\n'
/usr/bin/curl --fail --location --silent --show-error \
    --proto '=https' --proto-redir '=https' \
    --output "$work_dir/patcher.zip" "$PATCHER_URL"
actual_sha256=$(/usr/bin/shasum -a 256 "$work_dir/patcher.zip")
[[ "${actual_sha256%% *}" == "$PATCHER_SHA256" ]] || fail 'The official archive differs from the verified release. No Dashboard was installed.'

/usr/bin/ditto -x -k "$work_dir/patcher.zip" "$work_dir/patcher"
dashboard_zip="$work_dir/patcher/Surge Dashboard Patcher.app/Contents/Resources/Surge Dashboard.zip"
staged_install="$work_dir/install"
mkdir -p "$staged_install/Contents/Applications" "$staged_install/Contents/Frameworks"
/usr/bin/ditto -x -k "$dashboard_zip" "$staged_install/Contents/Applications"
# 保留框架的 Versions/Current 等符号链接，让原始 rpath 正常解析。
/usr/bin/ditto "$framework" "$staged_install/Contents/Frameworks/Bugsnag.framework"
ln -s 'Contents/Applications/Surge Dashboard.app' "$staged_install/Surge Dashboard.app"
verify_installation "$staged_install" || fail 'The staged Dashboard or framework did not pass verification.'

# 最后才创建目标；下载期间若出现同名目录，mkdir 会停止安装。
mkdir "$install_dir"
mv "$staged_install/Contents" "$staged_install/Surge Dashboard.app" "$install_dir/"
printf 'Installed the independent Dashboard for Surge %s.\n' "$surge_version"
print_launcher
