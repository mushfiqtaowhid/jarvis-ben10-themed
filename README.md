<div align="center">

# JARVIS · ULTRIX

**A Ben 10 Omnitrix & Ultimatrix themed personal AI assistant for Windows**

Built on top of the open-source MIT [ITACHI](https://github.com/techgptoffical/ITACHI) assistant core.

![Windows 10 & 11](https://img.shields.io/badge/Windows-10%201809%2B%20%7C%2011-00FF41?style=flat-square&labelColor=0a160d)
![.NET 10](https://img.shields.io/badge/.NET-10-19FA42?style=flat-square&labelColor=0a160d)
![Architecture](https://img.shields.io/badge/Arch-x64%20%7C%20x86-39FF14?style=flat-square&labelColor=0a160d)
![License: MIT](https://img.shields.io/badge/License-MIT-46FF8E?style=flat-square&labelColor=0a160d)

</div>

---

## Highlights

- **Ben 10 Omnitrix & Ultimatrix Theme**
  - Electric lime/neon green (`#19FA42` / `#39FF14`) holographic glass cockpit with obsidian gauntlet-metal rims.
  - Real-time 3D raymarched **Omnitrix Hourglass Dial** that transforms into the **4-Spike Ultimatrix Evolution Core** during deep reasoning.
  - Optional **Albedo Red Overload** mode in Settings → Behaviour → *Ultimatrix core mode*.
- **Runs on ALL Windows Platforms (Low-End to High-End)**
  - Supports **Windows 10 (1809+) and Windows 11**, both **64-bit (`x64`) and 32-bit (`x86`)**.
  - Automatic hardware tier detection via [`HardwareProfile`](src/Itachi.Core/HardwareProfile.cs) (`--low`, `--medium`, `--high`, `--warp`).
  - Automatic Direct3D 11 fallback chain: `Hardware FL 11_1 → 11_0 → 10_1 → 10_0 → WARP software renderer` so older laptops, integrated Intel HD GPUs, and VMs never crash.

## Hardware Tiers

| Tier | Auto-Selected When | MSAA | Bloom | FPS Cap | Shader Path | AI Backend |
|---|---|---|---|---|---|---|
| **Low-End (`--low --warp`)** | ≤ 2 cores or ≤ 4.5 GB RAM | 1× (off) | Off | 30 FPS | Fast 12-step raymarch | Cloud AI (Gemini / Groq / OpenRouter free tiers) |
| **Balanced (`--medium`)** | ≤ 6 cores or ≤ 9 GB RAM | 2× | 3-pass | 60 FPS | Full 28-step raymarch | Cloud AI (or light local) |
| **High-End (`--high`)** | > 6 cores & > 9 GB RAM | 4× | 5-pass HDR | 120 FPS | Full 28-step + motion blur | Cloud AI or Local 12B GPU LLM |

## Quick Start on Windows

### Option 1: One-Click Setup (Recommended)
Run in PowerShell:
```powershell
git clone https://github.com/mushfiqtaowhid/jarvis-ben10-themed.git
cd jarvis-ben10-themed
.\setup.ps1 -Desktop
```
Override hardware tier anytime:
```powershell
.\setup.ps1 -Tier low -Desktop       # Older / low-end PC
.\setup.ps1 -Tier medium -Desktop    # Mid-range laptop
.\setup.ps1 -Tier high -Desktop      # Gaming / workstation PC
.\setup.ps1 -Arch x86 -Tier low      # 32-bit Windows 10
.\setup.ps1 -SelfContained           # Bundle .NET runtime
```

### Option 2: Launchers
- **`Start-JARVIS.cmd`** — auto-detects your PC tier and launches.
- **`Start-JARVIS-LowEnd.cmd`** — forces `--low --warp` safe mode for low-end or virtualized Windows PCs.

### Option 3: GitHub Actions Prebuilt Binaries
Every push to `main` builds both `JARVIS-ULTRIX-win-x64` and `JARVIS-ULTRIX-win-x86` automatically via [`.github/workflows/build.yml`](.github/workflows/build.yml).

## Hotkeys

| Hotkey | Action |
|---|---|
| `Ctrl+Alt+V` | Voice talk (press again to stop) |
| `Ctrl+Alt+Space` (`Ctrl+Alt+I` fallback) | Type command |
| `Ctrl+Alt+H` | Toggle cockpit overlay |
| `Ctrl+Alt+X` | Dismiss overlay & stop speaking |
| `Ctrl+Alt+Y` / `N` | Approve / deny action prompts |
| `Ctrl+Alt+End` | Emergency stop |

## Credits & License

Source code is under the [MIT License](LICENSE). Original base architecture by [techgptoffical/ITACHI](https://github.com/techgptoffical/ITACHI).
All Sharingan/Mangekyō eye shader code has been replaced with our custom procedural Omnitrix & Ultimatrix core in [`src/Itachi.Spatial/Fx.hlsl`](src/Itachi.Spatial/Fx.hlsl).
Ben 10, Omnitrix, and Ultimatrix are trademarks of their respective owners (Cartoon Network / Warner Bros. Discovery); this is an unofficial, non-commercial fan project.
