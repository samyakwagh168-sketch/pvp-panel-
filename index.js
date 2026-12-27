
require("dotenv").config();

const express = require("express");
const cors = require("cors");

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Home page
app.get("/", (req, res) => {
    res.send(`
    <!DOCTYPE html>
    <html>
    <head>
        <title>PVP Panel</title>
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <style>
            body {
                margin: 0;
                font-family: Arial, sans-serif;
                background: #090b16;
                color: white;
                display: flex;
                justify-content: center;
                align-items: center;
                min-height: 100vh;
            }
            .card {
                background: #151a2b;
                padding: 40px;
                border-radius: 16px;
                text-align: center;
                width: 85%;
                max-width: 420px;
                border: 1px solid #343b60;
            }
            h1 { color: #a78bfa; }
            .status {
                color: #4ade80;
                font-weight: bold;
            }
            button {
                background: #7c3aed;
                color: white;
                border: 0;
                padding: 12px 25px;
                border-radius: 8px;
                cursor: pointer;
            }
        </style>
    </head>
    <body>
        <div class="card">
            <h1>PVP PANEL</h1>
            <p>Welcome to PVP Panel!</p>
            <p class="status">● Server Online</p>
            <button onclick="location.href='/api/status'">
                Check Status
            </button>
        </div>
    </body>
    </html>
    `);
});

// API status
app.get("/api/status", (req, res) => {
    res.json({
        name: "PVP Panel",
        status: "online",
        version: "1.0.0",
        uptime: process.uptime()
    });
});

// Health check
app.get("/health", (req, res) => {
    res.json({ status: "healthy" });
});

app.listen(PORT, "0.0.0.0", () => {
    console.log("================================");
    console.log("       PVP PANEL STARTED");
    console.log("================================");
    console.log(`Port: ${PORT}`);
    console.log(`URL: http://localhost:${PORT}`);
});
