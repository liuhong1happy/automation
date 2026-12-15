#!/usr/bin/env bash
#
# 终端一键安装：node 检查 → ops-runner → sidecar（playwright + sharp）→ 注册 → 后台服务。
#
#   bash scripts/install-terminal.sh                       # 从 GitHub Releases 安装
#   bash scripts/install-terminal.sh --from-repo /path/to/automation   # 从本地仓库安装
#   bash scripts/install-terminal.sh --server https://automation.17ued.top --name mac-mini-02
#
# 选项：
#   --from-repo <dir>  使用本地 automation 仓库里的 runner/sidecar（发布前自测用）
#   --server <url>     服务端地址，默认 https://automation.17ued.top
#   --name <name>      终端显示名，默认主机名
#   --version <ver>    发布版本，默认 0.1.1
#   --no-start         只注册，不安装/启动后台服务
#   --force            已有凭据也重新注册（会轮换 token）
#   -y, --yes          不交互确认
#
# 安装后用 `ops-runner doctor` 自检；`ops-runner status` 看服务状态。

set -euo pipefail

SERVER="${OPS_SERVER:-https://automation.17ued.top}"
NAME=""
VERSION="${OPS_RUNNER_VERSION:-0.2.1}"
FROM_REPO=""
START=1
FORCE=0
ASSUME_YES=0

log()  { printf '\n==> %s\n' "$*"; }
info() { printf '    %s\n' "$*"; }
warn() { printf 'WARN: %s\n' "$*" >&2; }
die()  { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

while [ $# -gt 0 ]; do
    case "$1" in
        --from-repo) FROM_REPO="$2"; shift 2 ;;
        --server) SERVER="$2"; shift 2 ;;
        --name) NAME="$2"; shift 2 ;;
        --version) VERSION="$2"; shift 2 ;;
        --no-start) START=0; shift ;;
        --force) FORCE=1; shift ;;
        -y|--yes) ASSUME_YES=1; shift ;;
        -h|--help) sed -n '2,20p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) die "unknown argument: $1" ;;
    esac
done

[ -n "$NAME" ] || NAME="$(hostname)"
OS="$(uname -s | tr '[:upper:]' '[:lower:]')"
ARCH_RAW="$(uname -m)"
case "$ARCH_RAW" in
    arm64|aarch64) ARCH="arm64" ;;
    x86_64|amd64)  ARCH="x86_64" ;;
    *) die "unsupported arch: $ARCH_RAW" ;;
esac
case "$OS" in
    darwin|linux) ;;
    *) die "unsupported OS: $OS" ;;
esac

RELEASE_BASE="https://github.com/liuhong1happy/automation/releases/download/v${VERSION}"
SIDECAR_DIR="${OPS_SIDECAR_DIR:-$HOME/ops-sidecar}"

# ------------------------------------------------------------------ node
log "检查 Node.js（发帖/采集类 skill 需要 Node 18+）"
if command -v node >/dev/null 2>&1; then
    NODE_VERSION="$(node -v)"
    info "node $NODE_VERSION"
    NODE_MAJOR="${NODE_VERSION#v}"; NODE_MAJOR="${NODE_MAJOR%%.*}"
    [ "$NODE_MAJOR" -ge 18 ] || die "node 太旧（$NODE_VERSION），需要 18+：brew install node"
else
    if command -v brew >/dev/null 2>&1; then
        info "未找到 node，尝试 brew install node"
        brew install node
    else
        die "未找到 node。macOS: brew install node；Ubuntu: curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash - && sudo apt-get install -y nodejs"
    fi
fi

# ---------------------------------------------------------------- Chrome
if [ "$OS" = "darwin" ]; then
    [ -d "/Applications/Google Chrome.app" ] \
        || warn "未找到 Google Chrome；skills 用真实 Chrome，请先安装：brew install --cask google-chrome"
else
    command -v google-chrome >/dev/null 2>&1 \
        || warn "未找到 google-chrome；请安装 Chrome 或设置 OPS_CHROME_BIN"
fi

# ---------------------------------------------------------------- runner
log "安装 ops-runner"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT INT TERM

if [ -n "$FROM_REPO" ]; then
    [ -x "$FROM_REPO/runner/target/release/ops-runner" ] \
        || die "本地仓库里没有构建好的 runner：cd $FROM_REPO/runner && cargo build --release"
    RUNNER_BIN="$FROM_REPO/runner/target/release/ops-runner"
else
    ASSET="ops-runner-v${VERSION}-${OS}-${ARCH}.tar.gz"
    info "下载 $RELEASE_BASE/$ASSET"
    curl -fsSL "$RELEASE_BASE/$ASSET" -o "$TMP/runner.tar.gz" \
        || die "下载失败：$RELEASE_BASE/$ASSET（确认 release 已上传该资产）"
    tar xzf "$TMP/runner.tar.gz" -C "$TMP"
    RUNNER_BIN="$(find "$TMP" -type f -name ops-runner -perm -u+x | head -1)"
    [ -n "$RUNNER_BIN" ] || die "压缩包里没有 ops-runner"
fi

if [ -w /usr/local/bin ]; then
    install -m 755 "$RUNNER_BIN" /usr/local/bin/ops-runner
    BIN_DIR=/usr/local/bin
else
    mkdir -p "$HOME/.local/bin"
    install -m 755 "$RUNNER_BIN" "$HOME/.local/bin/ops-runner"
    BIN_DIR="$HOME/.local/bin"
    case ":$PATH:" in
        *":$BIN_DIR:"*) ;;
        *) warn "$BIN_DIR 不在 PATH 里，请在 shell 配置里加上 export PATH=\"$BIN_DIR:\$PATH\"" ;;
    esac
fi
info "installed $BIN_DIR/ops-runner"

# --------------------------------------------------------------- sidecar
log "安装 sidecar 到 $SIDECAR_DIR（playwright + sharp）"
if [ -n "$FROM_REPO" ]; then
    mkdir -p "$SIDECAR_DIR"
    rsync -a --delete --exclude node_modules "$FROM_REPO/sidecar/" "$SIDECAR_DIR/"
else
    ASSET="ops-sidecar-v${VERSION}.tar.gz"
    info "下载 $RELEASE_BASE/$ASSET"
    mkdir -p "$SIDECAR_DIR"
    curl -fsSL "$RELEASE_BASE/$ASSET" -o "$TMP/sidecar.tar.gz" \
        || die "下载失败：$RELEASE_BASE/$ASSET"
    tar xzf "$TMP/sidecar.tar.gz" -C "$SIDECAR_DIR" --strip-components=1
fi
[ -f "$SIDECAR_DIR/src/main.mjs" ] || die "sidecar 目录不完整（缺 src/main.mjs）：$SIDECAR_DIR"

info "npm install（会安装 playwright 与 sharp，浏览器用系统 Chrome，不下载 Chromium）"
( cd "$SIDECAR_DIR" && PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1 npm install --no-audit --no-fund )

# 让 runner 找到 sidecar：当前 shell + 持久化 + macOS 服务环境
export OPS_SIDECAR_DIR="$SIDECAR_DIR"
for RC in "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.profile"; do
    [ -f "$RC" ] || continue
    grep -q 'OPS_SIDECAR_DIR' "$RC" || printf '\nexport OPS_SIDECAR_DIR="%s"\n' "$SIDECAR_DIR" >> "$RC"
done
if [ "$OS" = "darwin" ]; then
    launchctl setenv OPS_SIDECAR_DIR "$SIDECAR_DIR" 2>/dev/null || true
fi

# -------------------------------------------------------------- register
log "注册终端"
if [ -f "$HOME/.ops/credentials" ] && [ "$FORCE" -eq 0 ]; then
    info "已有凭据，跳过 register（需要换 token 时加 --force）"
    REGISTER_ARGS=()
else
    info "将打开浏览器等待管理员审批（$SERVER）"
    if [ "$ASSUME_YES" -eq 0 ]; then
        printf '按回车继续…'; read -r _
    fi
    ops-runner register --server "$SERVER" --name "$NAME"
fi

# --------------------------------------------------------------- service
if [ "$START" -eq 1 ]; then
    log "安装并启动后台服务"
    ops-runner regist --start
else
    info "跳过后台服务；需要时运行：ops-runner regist --start"
fi

log "自检"
ops-runner doctor || true
cat <<EOF

完成。常用命令：
  ops-runner status      # 本机配置、服务、最近任务
  ops-runner doctor      # 依赖与服务自检
  ops-runner restart     # 重启后台服务
EOF
