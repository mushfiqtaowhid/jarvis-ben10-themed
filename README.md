<div align="center">

<img src="assets/svg/banner.svg" alt="Jarvis 10 — Ben 10 Omnitrix & Ultimatrix AI Assistant" width="100%" />

<br/><br/>

[![Release](https://img.shields.io/github/v/release/mushfiqtaowhid/jarvis-ben10-themed?style=for-the-badge&color=19FA42&labelColor=061409&logo=github)](https://github.com/mushfiqtaowhid/jarvis-ben10-themed/releases/latest)
[![Build Windows](https://img.shields.io/github/actions/workflow/status/mushfiqtaowhid/jarvis-ben10-themed/build.yml?style=for-the-badge&label=WINDOWS%20BUILD&color=39FF14&labelColor=061409&logo=windows)](https://github.com/mushfiqtaowhid/jarvis-ben10-themed/actions)
[![Platform](https://img.shields.io/badge/WINDOWS-10%201809%2B%20%7C%2011-00E639?style=for-the-badge&labelColor=061409&logo=windows11)](https://github.com/mushfiqtaowhid/jarvis-ben10-themed)
[![Arch](https://img.shields.io/badge/ARCH-x64%20%7C%20x86-5CFF1A?style=for-the-badge&labelColor=061409)](https://github.com/mushfiqtaowhid/jarvis-ben10-themed/releases)
[![.NET 10](https://img.shields.io/badge/.NET-10.0-46FF8E?style=for-the-badge&labelColor=061409&logo=dotnet)](https://dotnet.microsoft.com/download/dotnet/10.0)
[![License](https://img.shields.io/badge/LICENSE-MIT-19FA42?style=for-the-badge&labelColor=061409)](LICENSE)

<h3>⚡ A next-generation Ben 10 Omnitrix &amp; Ultimatrix themed personal AI desktop assistant for Windows — engineered to run smoothly from low-end PCs to high-end gaming rigs.</h3>

[**⬇️ Download Latest Release**](https://github.com/mushfiqtaowhid/jarvis-ben10-themed/releases/latest) · [**📦 Packages & Builds**](https://github.com/mushfiqtaowhid/jarvis-ben10-themed/actions) · [**🛠️ Quick Setup**](#-quick-start-on-windows) · [**⌨️ Hotkeys**](#-hotkeys) · [**🐛 Report Issue**](https://github.com/mushfiqtaowhid/jarvis-ben10-themed/issues)

</div>

<br/>

<img src="assets/svg/divider.svg" width="100%" alt="divider"/>

## ✨ Features

| Feature | Description |
|---|---|
| ⌚ **3D Omnitrix & Ultimatrix Core** | Real-time procedural HLSL raymarched **Omnitrix Hourglass** that morphs into the **4-Spike Ultimatrix Evolution Core** during deep reasoning. |
| 🔴 **Albedo Red Overload Mode** | Switch instantly between hyper-lime **Ultimatrix Green** and crimson **Albedo Red Overload** inside *Settings → Behaviour*. |
| 🖥️ **Holographic Glass Cockpit** | Transparent full-screen Windows DWM overlay with brushed obsidian gauntlet bezels, live clock, system vitals, storage & smart dock. |
| 🎙️ **Voice & Text Control** | Talk or type naturally — wake word support, real-time 96-bar radial voice waveform, and instant desktop action routing. |
| 💻 **PC Automation & Safety** | Opens apps & files, controls media, assists across windows, logs every action, asks permission before destructive actions, and includes an instant **Emergency Stop**. |
| 🔌 **Bring Your Own AI** | Works with **Gemini**, **OpenAI (ChatGPT)**, **Claude**, **Groq**, **OpenRouter**, **Ollama / LM Studio**, or local GPU models. |
| 🚀 **Every Windows PC Supported** | Runs on **Windows 10 (1809+) & Windows 11**, **64-bit (`x64`) & 32-bit (`x86`)**, with automatic hardware tiering and **WARP software Direct3D fallback**. |

<br/>

<img src="assets/svg/divider.svg" width="100%" alt="divider"/>

## ⚙️ Adaptive Windows Performance Tiers

<div align="center">
  <img src="assets/svg/tiers.svg" alt="Jarvis 10 Adaptive Windows Performance Tiers" width="100%" />
</div>

<br/>

> 💡 **Older PC, laptop, or VM without a strong GPU?** Jarvis 10 automatically steps down Direct3D feature levels (`11_1 → 11_0 → 10_1 → 10_0 → WARP software renderer`) so it launches cleanly without crashing.

<br/>

<img src="assets/svg/divider.svg" width="100%" alt="divider"/>

## 🧠 Architecture

<div align="center">
  <img src="assets/svg/architecture.svg" alt="Jarvis 10 Architecture Pipeline" width="100%" />
</div>

<br/>

<img src="assets/svg/divider.svg" width="100%" alt="divider"/>

## 🚀 Quick Start on Windows

### Option 1 — Download Prebuilt Release Package (Easiest)
1. Head to [**Releases**](https://github.com/mushfiqtaowhid/jarvis-ben10-themed/releases/latest).
2. Download **`Jarvis10-win-x64.zip`** (modern 64-bit Windows) or **`Jarvis10-win-x86.zip`** (32-bit Windows 10).
3. Extract anywhere and double-click:
   - **`Start-Jarvis10.cmd`** — auto-detects your PC hardware tier.
   - **`Start-Jarvis10-LowEnd.cmd`** — safe `--low --warp` mode for low-end / older PCs.

### Option 2 — One-Click PowerShell Setup
```powershell
git clone https://github.com/mushfiqtaowhid/jarvis-ben10-themed.git
cd jarvis-ben10-themed
.\setup.ps1 -Desktop
```

Customize your build anytime:
```powershell
.\setup.ps1 -Tier low -Desktop       # 🟢 Low-end / older PC (WARP + 30 FPS)
.\setup.ps1 -Tier medium -Desktop    # 🟢 Balanced laptop (2x MSAA + 60 FPS)
.\setup.ps1 -Tier high -Desktop      # 🟢 High-end Ultimate (4x HDR + 120 FPS)
.\setup.ps1 -Arch x86 -Tier low      # 🟢 32-bit Windows 10
.\setup.ps1 -SelfContained           # 📦 Bundle .NET runtime (zero pre-installs)
```

<br/>

<img src="assets/svg/divider.svg" width="100%" alt="divider"/>

## 🤖 Supported AI Providers

Configure your AI in **Settings → AI** (type `settings` in Jarvis 10). Keys stay encrypted locally on your Windows account.

| Provider | Cost | Notes |
|---|---|---|
| **Google Gemini** | Free tier available | Fast & supports live voice |
| **Groq** | Free tier available | Ultra-low latency cloud inference |
| **OpenRouter** | Free & paid models | Switch across dozens of models |
| **OpenAI (ChatGPT)** | Pay-as-you-go | GPT family models |
| **Anthropic (Claude)** | Pay-as-you-go | Claude family models |
| **Ollama / LM Studio** | 100% Local & Free | OpenAI-compatible local server |

<br/>

<img src="assets/svg/divider.svg" width="100%" alt="divider"/>

## ⌨️ Hotkeys

| Shortcut | Action |
|---|---|
| `Ctrl + Alt + V` | 🎙️ Start / stop voice talk |
| `Ctrl + Alt + Space` | ⌨️ Open quick command bar (`Ctrl + Alt + I` fallback) |
| `Ctrl + Alt + H` | 🖥️ Toggle holographic cockpit overlay |
| `Ctrl + Alt + X` | ✖️ Dismiss overlay & stop speaking |
| `Ctrl + Alt + Y` / `N` | ✅ / ❌ Approve or deny guarded actions |
| `Ctrl + Alt + End` | 🛑 Emergency stop |

<br/>

<img src="assets/svg/divider.svg" width="100%" alt="divider"/>

## 📦 Releases & Packages

Automated Windows builds are generated for every push and tagged release via GitHub Actions:
- **`Jarvis10-win-x64.zip`** — 64-bit Windows 10/11 package
- **`Jarvis10-win-x86.zip`** — 32-bit Windows 10 package
- **`SHA256SUMS.txt`** — integrity verification hashes

<br/>

<img src="assets/svg/divider.svg" width="100%" alt="divider"/>

## 👨‍💻 Author & License

<div align="center">

Created with 💚 by [**@mushfiqtaowhid**](https://github.com/mushfiqtaowhid)

Licensed under the [**MIT License**](LICENSE) · See [**NOTICE.md**](NOTICE.md) for trademark info.

<br/>

*Ben 10, Omnitrix, and Ultimatrix are trademarks of their respective owners. This is an unofficial, non-commercial fan project.*

</div>
