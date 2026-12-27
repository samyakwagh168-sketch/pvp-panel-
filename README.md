
# 🚀 PVP Panel

A simple and modern panel starter project.

## ✨ Features

- Easy installation
- Node.js based
- Express web server
- Live server status API
- Health check endpoint
- PM2 process management
- Interactive installer

## 📋 Requirements

- Ubuntu or Debian VPS
- Node.js 20+
- npm
- Git

## ⚙️ Installation

Run this command on your VPS:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/samyakwagh168-sketch/Pvp-panel/main/install.sh)
```

## ▶️ Start Panel

```bash
cd /opt/pvp-panel
bash start.sh
```

## 🔄 Restart Panel

```bash
pm2 restart pvp-panel
```

## 🛑 Stop Panel

```bash
pm2 stop pvp-panel
```

## 📊 Check Status

```bash
pm2 status
```

## 📝 View Logs

```bash
pm2 logs pvp-panel
```

## 🌐 Default Port

```text
3000
```

## 🔗 API Endpoints

- `/` - Panel homepage
- `/api/status` - Server status
- `/health` - Health check

## 📦 Project Structure

```text
Pvp-panel/
├── install.sh
├── start.sh
├── package.json
├── index.js
└── README.md
```

## 📜 License

MIT License

insta with all in one command :
```bash <(curl -fsSL https://raw.githubusercontent.com/samyakwagh168-sketch/Pvp-panel/main/install.sh)
```
