
#!/usr/bin/env bash
# PVP PANEL - Interactive Installer
set -Eeuo pipefail

APP="PVP PANEL"
REPO="https://github.com/samyakwagh168-sketch/Pvp-panel.git"
DIR="/opt/pvp-panel"
NAME="pvp-panel"

PURPLE='\033[1;35m'
GREEN='\033[1;32m'
CYAN='\033[1;36m'
RED='\033[1;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

info(){ echo -e "${CYAN}[INFO]${NC} $*"; }
ok(){ echo -e "${GREEN}[SUCCESS]${NC} $*"; }
warn(){ echo -e "${YELLOW}[WARN]${NC} $*"; }
fail(){ echo -e "${RED}[ERROR]${NC} $*"; }

if [[ $EUID -ne 0 ]]; then
  fail "Run as root: sudo bash install.sh"
  exit 1
fi

if [[ ! -f /etc/os-release ]]; then
  fail "OS not supported."
  exit 1
fi

. /etc/os-release
if [[ "$ID" != "ubuntu" && "$ID" != "debian" ]]; then
  fail "Supported OS: Ubuntu and Debian."
  exit 1
fi

banner(){
 clear || true
 echo -e "${PURPLE}"
 cat <<'ART'
 ____  __     __ ____  
|  _ \ \ \   / /|  _ \
| |_) | \ \_/ / | |_) |
|  __/   \   /  |  __/
|_|       \_/   |_|
       PANEL
ART
 echo -e "${CYAN}       PVP PANEL MANAGER${NC}"
 echo "===================================="
}

pause(){ read -rp "Press Enter to continue..." _; }

base(){
 apt-get update
 apt-get install -y curl git ca-certificates
}

node_setup(){
 if ! command -v node >/dev/null 2>&1 || \
    [[ "$(node -p 'process.versions.node.split(".")[0]')" -lt 20 ]]; then
   curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
   apt-get install -y nodejs
 fi
 npm install -g pm2
}

docker_setup(){
 if ! command -v docker >/dev/null 2>&1; then
   apt-get install -y docker.io
 fi
 systemctl enable --now docker
 ok "Docker ready."
}

download_panel(){
 if [[ -d "$DIR/.git" ]]; then
   git -C "$DIR" pull --ff-only
 elif [[ -e "$DIR" ]]; then
   fail "$DIR exists but is not a Git repository."
   return 1
 else
   git clone "$REPO" "$DIR"
 fi
}

prepare_panel(){
 cd "$DIR"
 if [[ ! -f package.json ]]; then
   fail "package.json not found!"
   return 1
 fi

 npm install

 if node -e "process.exit(require('./package.json').scripts?.build ? 0 : 1)"; then
   npm run build
 fi
}

start_panel(){
 cd "$DIR"
 if ! node -e "process.exit(require('./package.json').scripts?.start ? 0 : 1)"; then
   fail "No start script found in package.json."
   return 1
 fi

 pm2 delete "$NAME" >/dev/null 2>&1 || true
 pm2 start npm --name "$NAME" -- start
 pm2 save
 pm2 startup systemd -u root --hp /root >/dev/null 2>&1 || true
 ok "PVP Panel started."
}

install_panel(){
 base
 node_setup
 docker_setup
 download_panel
 prepare_panel
 start_panel
 ok "Installation completed."
 warn "Check your app environment configuration before public deployment."
}

update_panel(){
 [[ -d "$DIR/.git" ]] || { fail "Panel not installed."; return 1; }
 download_panel
 prepare_panel
 start_panel
 ok "Panel updated."
}

stop_panel(){
 pm2 stop "$NAME" || true
}

restart_panel(){
 pm2 restart "$NAME" || start_panel
}

status_panel(){
 pm2 status "$NAME" || true
 systemctl status docker --no-pager || true
}

logs_panel(){
 pm2 logs "$NAME" --lines 100
}

uninstall_panel(){
 echo "This removes $DIR and the PM2 process."
 read -rp "Type REMOVE to confirm: " answer
 [[ "$answer" == "REMOVE" ]] || return 0
 pm2 delete "$NAME" >/dev/null 2>&1 || true
 pm2 save >/dev/null 2>&1 || true
 rm -rf "$DIR"
 ok "Panel files removed."
}

menu(){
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
  read -rp "Select option: " choice

  case "$choice" in
   1) install_panel; pause ;;
   2) start_panel; pause ;;
   3) stop_panel; pause ;;
   4) restart_panel; pause ;;
   5) status_panel; pause ;;
   6) update_panel; pause ;;
   7) logs_panel; pause ;;
   8) base; docker_setup; pause ;;
   9) uninstall_panel; pause ;;
   0) exit 0 ;;
   *) warn "Invalid option."; pause ;;
  esac
 done
}

menu
