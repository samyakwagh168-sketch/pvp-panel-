
#!/usr/bin/env bash
# ==========================================
#          PVP PANEL INSTALLER
# ==========================================

set -Eeuo pipefail

APP_NAME="PVP Panel"
REPO="https://github.com/samyakwagh168-sketch/Pvp-panel.git"
INSTALL_DIR="/opt/pvp-panel"
PM2_NAME="pvp-panel"

PURPLE='\033[1;35m'
CYAN='\033[1;36m'
GREEN='\033[1;32m'
RED='\033[1;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

info() { echo -e "${CYAN}[INFO]${NC} $*"; }
success() { echo -e "${GREEN}[SUCCESS]${NC} $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*"; }
warning() { echo -e "${YELLOW}[WARNING]${NC} $*"; }

if [[ $EUID -ne 0 ]]; then
    error "Please run as root:"
    echo "sudo bash install.sh"
    exit 1
fi

if [[ ! -f /etc/os-release ]]; then
    error "Cannot detect operating system."
    exit 1
fi

. /etc/os-release

if [[ "$ID" != "ubuntu" && "$ID" != "debian" ]]; then
    error "Supported OS: Ubuntu and Debian."
    exit 1
fi

banner() {
    clear || true
    echo -e "${PURPLE}"
    cat <<'EOF'
 ____  __     __ ____  
|  _ \ \ \   / /|  _ \
| |_) | \ \_/ / | |_) |
|  __/   \   /  |  __/
|_|       \_/   |_|
EOF
    echo -e "${CYAN}          PVP PANEL${NC}"
    echo "======================================"
    echo -e "${GREEN}        PANEL INSTALLER v1.0${NC}"
    echo "======================================"
}

pause() {
    echo
    read -rp "Press Enter to continue..." _
}

install_dependencies() {
    info "Installing dependencies..."

    apt-get update
    apt-get install -y curl git ca-certificates

    if ! command -v node >/dev/null 2>&1 || \
       [[ "$(node -p 'process.versions.node.split(".")[0]')" -lt 20 ]]; then
        curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
        apt-get install -y nodejs
    fi

    npm install -g pm2

    success "Dependencies installed."
}

install_docker() {
    info "Installing Docker..."

    apt-get update
    apt-get install -y docker.io

    systemctl enable --now docker

    success "Docker installed."
}

download_panel() {
    info "Downloading PVP Panel..."

    if [[ -d "$INSTALL_DIR/.git" ]]; then
        git -C "$INSTALL_DIR" pull --ff-only
    elif [[ -e "$INSTALL_DIR" ]]; then
        error "$INSTALL_DIR already exists and is not a Git repository."
        return 1
    else
        git clone "$REPO" "$INSTALL_DIR"
    fi

    success "Panel downloaded."
}

prepare_panel() {
    cd "$INSTALL_DIR"

    if [[ ! -f package.json ]]; then
        error "package.json not found in repository!"
        return 1
    fi

    info "Installing panel packages..."
    npm install

    if node -e "process.exit(require('./package.json').scripts?.build ? 0 : 1)"; then
        info "Building panel..."
        npm run build
    fi

    success "Panel prepared."
}

start_panel() {
    cd "$INSTALL_DIR"

    if ! node -e "process.exit(require('./package.json').scripts?.start ? 0 : 1)"; then
        error "No start script found in package.json."
        return 1
    fi

    pm2 delete "$PM2_NAME" >/dev/null 2>&1 || true
    pm2 start npm --name "$PM2_NAME" -- start
    pm2 save
    pm2 startup systemd -u root --hp /root >/dev/null 2>&1 || true

    success "PVP Panel started."
}

install_panel() {
    install_dependencies
    install_docker
    download_panel
    prepare_panel
    start_panel

    success "PVP Panel installation completed!"
}

update_panel() {
    if [[ ! -d "$INSTALL_DIR/.git" ]]; then
        error "Panel is not installed."
        return 1
    fi

    download_panel
    prepare_panel
    start_panel

    success "Panel updated."
}

stop_panel() {
    pm2 stop "$PM2_NAME"
    success "Panel stopped."
}

restart_panel() {
    pm2 restart "$PM2_NAME" || start_panel
    success "Panel restarted."
}

status_panel() {
    pm2 status "$PM2_NAME" || true
    echo
    systemctl status docker --no-pager || true
}

logs_panel() {
    pm2 logs "$PM2_NAME" --lines 100
}

uninstall_panel() {
    echo -e "${RED}This will remove the panel files and PM2 process.${NC}"
    read -rp "Type REMOVE to confirm: " answer

    if [[ "$answer" != "REMOVE" ]]; then
        warning "Uninstall cancelled."
        return
    fi

    pm2 delete "$PM2_NAME" >/dev/null 2>&1 || true
    pm2 save >/dev/null 2>&1 || true
    rm -rf "$INSTALL_DIR"

    success "PVP Panel removed."
}

menu() {
    while true; do
        banner

        echo -e "${GREEN}[1]${NC} Install PVP Panel"
        echo -e "${GREEN}[2]${NC} Start Panel"
        echo -e "${GREEN}[3]${NC} Stop Panel"
        echo -e "${GREEN}[4]${NC} Restart Panel"
        echo -e "${GREEN}[5]${NC} Panel Status"
        echo -e "${GREEN}[6]${NC} Update Panel"
        echo -e "${GREEN}[7]${NC} View Logs"
        echo -e "${GREEN}[8]${NC} Install Docker"
        echo -e "${RED}[9]${NC} Uninstall Panel"
        echo -e "${YELLOW}[0]${NC} Exit"

        echo
        read -rp "Select Option: " choice

        case "$choice" in
            1) install_panel; pause ;;
            2) start_panel; pause ;;
            3) stop_panel; pause ;;
            4) restart_panel; pause ;;
            5) status_panel; pause ;;
            6) update_panel; pause ;;
            7) logs_panel; pause ;;
            8) install_docker; pause ;;
            9) uninstall_panel; pause ;;
            0) exit 0 ;;
            *) warning "Invalid option."; pause ;;
        esac
    done
}

menu
