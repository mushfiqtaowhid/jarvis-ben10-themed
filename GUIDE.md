<div align="center">

<img src="assets/svg/banner.svg" alt="Jarvis 10 Setup Guide" width="100%" />

<h1><img src="assets/svg/icons/wrench.svg" width="26" height="26" align="absmiddle" alt=""/> Jarvis 10 — Complete Setup &amp; Requirements Guide</h1>

<p>Everything you need to install, configure, run at Windows startup, and troubleshoot <strong>Jarvis 10</strong> on any Windows 10 or Windows 11 PC.</p>

[**← Back to README**](README.md) · [**Download Latest `.exe` Release**](https://github.com/mushfiqtaowhid/jarvis-ben10-themed/releases/latest)

</div>

<img src="assets/svg/divider.svg" width="100%" alt="divider"/>

## <img src="assets/svg/icons/cpu.svg" width="22" height="22" align="absmiddle" alt=""/> 1. System Requirements &amp; What Is Needed

### Operating System
- **Windows 11** (64-bit) — fully supported
- **Windows 10** version **1809 (build 17763)** or newer — **both 64-bit (`x64`) and 32-bit (`x86`)**

### Hardware Tiers

| Tier | CPU / RAM | GPU Requirement | What You Get |
|---|---|---|---|
| <img src="assets/svg/icons/tier_low.svg" width="16" height="16" align="absmiddle" alt=""/> **Low-End (`--low --warp`)** | 2+ cores · 4 GB RAM | Any GPU (or **no GPU** via WARP software mode) | Smooth 30 FPS overlay, no MSAA/bloom, fast shader, cloud AI |
| <img src="assets/svg/icons/tier_mid.svg" width="16" height="16" align="absmiddle" alt=""/> **Balanced (`--medium`)** | 4+ cores · 8 GB RAM | Integrated Intel/AMD or entry GPU (FL 10_0+) | 60 FPS overlay, 2× MSAA, 3-pass bloom, cloud AI |
| <img src="assets/svg/icons/tier_high.svg" width="16" height="16" align="absmiddle" alt=""/> **High-End (`--high`)** | 6+ cores · 12+ GB RAM | Dedicated GPU (Direct3D 11+) | 120 FPS overlay, 4× MSAA, 5-pass HDR bloom, local GPU AI optional |

### Software Prerequisites

| Item | Using `Jarvis10-Setup-*.exe` | Using Portable `.zip` | Using Source Code |
|---|---|---|---|
| **.NET 10 Windows Desktop Runtime** | **Not needed** (bundled inside `.exe`) | **Required** ([download](https://dotnet.microsoft.com/download/dotnet/10.0)) | `.NET 10 SDK` required |
| **Administrator Rights** | **Not needed** | **Not needed** | **Not needed** |
| **AI API Key** (free tier available) | Recommended (Gemini / Groq / OpenRouter) | Recommended | Recommended |
| **Visual C++ x64 Runtime** | Optional (only for local offline AI/ASR) | Optional | Optional |
| **NVIDIA GPU (12 GB+ VRAM)** | Optional (only for offline 12B LLM) | Optional | Optional |
| **FFmpeg** | Optional (only for silence cutting / subtitles) | Optional | Optional |

<img src="assets/svg/divider.svg" width="100%" alt="divider"/>

## <img src="assets/svg/icons/download.svg" width="22" height="22" align="absmiddle" alt=""/> 2. Installing with the Single-File `.exe` (Recommended)

1. Go to [**Releases**](https://github.com/mushfiqtaowhid/jarvis-ben10-themed/releases/latest).
2. Download **`Jarvis10-Setup-1.1.0-x64.exe`**.
3. Run the installer.
   - If Windows SmartScreen displays *"Windows protected your PC"*, click **More info → Run anyway** (the installer is unsigned because it is free & open-source). You can verify the file hash against **`SHA256SUMS.txt`**:
     ```powershell
     Get-FileHash .\Jarvis10-Setup-1.1.0-x64.exe -Algorithm SHA256
     ```
4. Notice **"Start Jarvis 10 automatically with Windows (recommended)"** is **checked by default**.
5. Click **Install** — no admin password required. Files install cleanly into `%LOCALAPPDATA%\Programs\Jarvis10`.

### Silent Install Options
```powershell
.\Jarvis10-Setup-1.1.0-x64.exe /S               # Silent install WITH auto-startup enabled
.\Jarvis10-Setup-1.1.0-x64.exe /S /NOSTARTUP    # Silent install WITHOUT auto-startup
.\Jarvis10-Setup-1.1.0-x64.exe /S /D=D:\Jarvis  # Custom folder
```

<img src="assets/svg/divider.svg" width="100%" alt="divider"/>

## <img src="assets/svg/icons/rocket.svg" width="22" height="22" align="absmiddle" alt=""/> 3. Running Automatically on Windows Startup

Jarvis 10 creates a standard user shortcut in your Windows Startup folder (`%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\Jarvis 10.lnk`) with `--quiet-start --rest`, so it launches quietly in the background every time you sign in.

- **Enable / Disable inside Jarvis 10 Settings:** Open **Settings → Behaviour → Start with Windows** and toggle **On / Off**.
- **Check in Windows:** Press `Win + R`, type `shell:startup`, and confirm **`Jarvis 10.lnk`** is there.
- **View in Task Manager:** Open **Task Manager → Startup apps** to see or toggle **Jarvis 10**.

<img src="assets/svg/divider.svg" width="100%" alt="divider"/>

## <img src="assets/svg/icons/plug.svg" width="22" height="22" align="absmiddle" alt=""/> 4. Connecting Your Free AI Brain

1. Launch **Jarvis 10**.
2. Press `Ctrl + Alt + Space` (or `Ctrl + Alt + I`) and type **`settings`**, then press Enter.
3. Open the **AI** tab (or **Start** tab on first launch).
4. Pick a provider and paste your API key:
   - **Google Gemini (Recommended, Free Tier):** [aistudio.google.com/apikey](https://aistudio.google.com/apikey) — also enables natural live voice.
   - **Groq (Free Tier, Very Fast):** [console.groq.com/keys](https://console.groq.com/keys)
   - **OpenRouter (Free & Paid Models):** [openrouter.ai/settings/keys](https://openrouter.ai/settings/keys)
   - **OpenAI / Claude:** paste your key in the matching section.
   - **Ollama / LM Studio (100% Local):** choose *Custom address* (`http://localhost:11434/v1` for Ollama).
5. Your API keys are **encrypted using your Windows account** and stored locally only.

<img src="assets/svg/divider.svg" width="100%" alt="divider"/>

## <img src="assets/svg/icons/omnitrix.svg" width="22" height="22" align="absmiddle" alt=""/> 5. Switching Omnitrix / Ultimatrix / Albedo Red

- **Standard mode:** Glowing electric-green **Omnitrix Hourglass**.
- **Deep thinking / Evolution mode:** Transforms into the **4-Spike Ultimatrix Evolution Core** (hyper-lime green by default).
- **Albedo Red Overload:** Open **Settings → Behaviour → Ultimatrix core mode** and select **Albedo Red**.

<img src="assets/svg/divider.svg" width="100%" alt="divider"/>

## <img src="assets/svg/icons/keyboard.svg" width="22" height="22" align="absmiddle" alt=""/> 6. Hotkeys Cheat Sheet

| Shortcut | Action |
|---|---|
| `Ctrl + Alt + V` | <img src="assets/svg/icons/mic.svg" width="15" height="15" align="absmiddle" alt=""/> Talk (press again to stop) |
| `Ctrl + Alt + Space` | <img src="assets/svg/icons/keyboard.svg" width="15" height="15" align="absmiddle" alt=""/> Type command (`Ctrl + Alt + I` if taken) |
| `Ctrl + Alt + H` | <img src="assets/svg/icons/hud.svg" width="15" height="15" align="absmiddle" alt=""/> Show / hide holographic cockpit |
| `Ctrl + Alt + X` | <img src="assets/svg/icons/cross.svg" width="15" height="15" align="absmiddle" alt=""/> Dismiss panels & stop speaking |
| `Ctrl + Alt + Y` / `N` | <img src="assets/svg/icons/check.svg" width="15" height="15" align="absmiddle" alt=""/> Approve / deny action prompts |
| `Ctrl + Alt + End` | <img src="assets/svg/icons/stop.svg" width="15" height="15" align="absmiddle" alt=""/> Emergency stop |

<img src="assets/svg/divider.svg" width="100%" alt="divider"/>

## <img src="assets/svg/icons/bulb.svg" width="22" height="22" align="absmiddle" alt=""/> 7. Troubleshooting

- **App won't open or screen flickers on an old PC / VM:** Launch **`Start-Jarvis10-LowEnd.cmd`** (forces `--low --warp` software Direct3D rendering).
- **Fonts look different or missing:** Jarvis 10 bundles `Oxanium.ttf` and `Anek.ttf` inside `assets/fonts/` and automatically falls back cleanly to `Segoe UI` and `Nirmala UI` if missing.
- **Settings says "Jarvis 10 isn't running":** Start Jarvis 10 first from the desktop/Start Menu shortcut, wait ~2 seconds, then open Settings.
- **Uninstall:** Go to **Windows Settings → Apps → Installed apps → Jarvis 10 → Uninstall**. Your data stays safe unless you tick the delete checkbox.

<br/>

<div align="center">
  Created with <img src="assets/svg/icons/heart.svg" width="16" height="16" align="absmiddle" alt=""/> by [**@mushfiqtaowhid**](https://github.com/mushfiqtaowhid) · <img src="assets/svg/icons/portfolio.svg" width="16" height="16" align="absmiddle" alt=""/> [**mushfiqtaowhid.cv**](https://mushfiqtaowhid.cv)
</div>
