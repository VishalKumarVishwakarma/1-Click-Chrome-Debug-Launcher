<div align="center">

# 🚀 1-Click Chrome Debug Launcher

### Open Chrome in remote-debugging mode on port `9222` — already logged into Google — with a single click.

*Log in once. Automate forever.*

<br>

![Platform](https://img.shields.io/badge/platform-Windows-0078D6?logo=windows&logoColor=white)
![Chrome](https://img.shields.io/badge/Google_Chrome-v127%2B-4285F4?logo=googlechrome&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.8%2B-3776AB?logo=python&logoColor=white)
![Selenium](https://img.shields.io/badge/Selenium-4.6%2B-43B02A?logo=selenium&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-green)
![Maintenance](https://img.shields.io/badge/maintained-yes-brightgreen)

</div>

---

## 📖 Overview

Attaching Selenium to a real, logged-in Chrome usually means doing the same two chores **every single session**:

1. Launch Chrome with `--remote-debugging-port=9222`
2. Sign into your Google account *again* in that fresh window

This launcher automates both. Double-click it once to log in, and from then on every click gives you a **debug-ready Chrome that's already signed in** — no repeated logins, no manual flags.

```
┌─────────────────┐      ┌──────────────────────┐      ┌────────────────────────┐
│  Double-click    │ ──▶  │  Chrome on port 9222  │ ──▶  │  Your Selenium script   │
│  the launcher    │      │  already logged in    │      │  attaches & automates   │
└─────────────────┘      └──────────────────────┘      └────────────────────────┘
```

---

## 😤 Why This Is Harder Than It Looks

Modern Chrome (v127+) actively resists the "obvious" solutions. This project exists because:

| Naive approach | Why it fails |
| --- | --- |
| Use your normal Chrome profile + debug port | ❌ Chrome **136+ blocks `--remote-debugging-port` on the default profile** |
| Log in inside a debug-flagged Chrome | ❌ Google hands out **session-only cookies** that die on close |
| Copy a logged-in profile into a new folder | ❌ Auth cookies use **App-Bound Encryption (v20)** — undecryptable elsewhere |

✅ **The fix:** a dedicated profile where you log in **once in normal (non-debug) mode** so Google writes *persistent* auth cookies, then reuse that same profile in debug mode on every subsequent launch.

---

## ✨ Features

- 🖱️ **True one-click** — no terminal, no flags to remember
- 🔐 **Persistent Google login** — sign in once, stay signed in
- 🧠 **Smart mode switching** — auto-detects login state and picks *login mode* or *debug mode*
- 🔍 **Finds Chrome anywhere** — Registry → `PATH` → common paths → full drive scan (works even if Chrome is on `D:\`)
- 🧩 **Isolated & safe** — runs a separate profile, so your everyday Chrome stays untouched
- ♻️ **Idempotent** — won't spawn a second instance if a debug session is already live
- ⚡ **Selenium-ready** — attach instantly via `debuggerAddress`

---

## 📦 Requirements

- **Windows** 10 / 11
- **Google Chrome**
- **Python 3.8+** with **Selenium 4.6+**

```bash
pip install selenium
```

> Selenium 4.6+ ships **Selenium Manager**, which fetches the matching `chromedriver` automatically — no manual driver setup needed.

---

## 🏁 Quick Start

### 1️⃣ Get it

```bash
git clone https://github.com/<your-username>/<your-repo>.git
cd <your-repo>
```

### 2️⃣ First run — log in once

Double-click **`1-Click-Launch.bat`** → it opens Chrome in **LOGIN mode** (no debug port).

- Sign into your Google account
- Pick **"Stay signed in"** if prompted
- Close Chrome with the **`X`** button

### 3️⃣ Every run after — automation ready

Double-click **`1-Click-Launch.bat`** again → it opens Chrome in **DEBUG mode on port `9222`**, already signed in. Now run your script. 🎉

---

## 🔌 Attach Your Selenium Script

See [`connect_example.py`](./connect_example.py):

```python
from selenium import webdriver
from selenium.webdriver.chrome.options import Options

options = Options()
options.add_experimental_option("debuggerAddress", "127.0.0.1:9222")

driver = webdriver.Chrome(options=options)   # attaches to the running Chrome
driver.get("https://www.google.com")
print(driver.title)

# 💡 Skip driver.quit() to keep the browser open for your next run
```

---

## ⚙️ Configuration

Tweak the variables at the top of `1-Click-Launch.bat`:

| Variable | Default | Description |
| --- | --- | --- |
| `PORT` | `9222` | Remote debugging port |
| `PROFILE` | `C:\selenium-chrome-profile` | Dedicated Chrome user-data directory |
| `PROFILEDIR` | `Profile 1` | Sub-profile that holds your login |
| `URL` | `https://accounts.google.com` | Page opened on launch |

<details>
<summary><b>🔎 Why <code>PROFILEDIR = "Profile 1"</code>?</b></summary>

<br>

When you sign into Google, Chrome may store the account in a sub-profile such as `Default`, `Profile 1`, `Profile 2`, etc. On the setup machine the login landed in **`Profile 1`**.

If login isn't detected on your machine, find the sub-profile that actually contains the `.google.com` auth cookies:

```
C:\selenium-chrome-profile\<Default | Profile 1 | Profile 2 | ...>\Network\Cookies
```

Set `PROFILEDIR` to that folder name. Both the LOGIN and DEBUG launches use this same value, so they stay in sync.

</details>

---

## 🛠️ Troubleshooting

<details>
<summary><b>Keeps opening in LOGIN mode / redirects to sign-in</b></summary>

The `.google.com` auth cookies aren't in the configured `PROFILEDIR`. Verify the value (see Configuration), and make sure you fully completed the login and closed Chrome with **`X`** (never force-killed).
</details>

<details>
<summary><b>Debug port 9222 never comes up</b></summary>

Ensure nothing else is using the port. The launcher deliberately uses a *separate* profile directory because Chrome blocks remote debugging on the default profile.
</details>

<details>
<summary><b><code>chrome.exe</code> not found</b></summary>

Set the full path manually at the top of the script:
```bat
set "CHROME=D:\path\to\chrome.exe"
```
</details>

<details>
<summary><b>Signed out after a long time</b></summary>

Google can expire sessions after long idle periods or unusual activity. Just run the launcher once in LOGIN mode again to refresh.
</details>

---

## 🔒 Security Notes

> [!WARNING]
> **Never commit your Chrome profile or cookies.** The profile at `C:\selenium-chrome-profile` contains your live logged-in session. The included [`.gitignore`](./.gitignore) already excludes it — keep it that way.

This tool is intended for automating **your own** Google account on **your own** machine.

---

## 📁 Project Structure

```
.
├── 1-Click-Launch.bat     # The one-click launcher (login + debug modes)
├── connect_example.py     # Minimal Selenium "attach to debug Chrome" example
├── .gitignore             # Keeps profile/cookies out of the repo
└── README.md              # You are here
```

---

## 🤝 Contributing

Issues and pull requests are welcome. If you hit an edge case with a different Chrome version or profile layout, open an issue with your Chrome version and the sub-profile that held your cookies.

## ☕ Buy Me a Coffee

If this launcher saved you from logging into Google for the 100th time, consider fueling the next update.

<div align="center">

[![PayPal](https://img.shields.io/badge/PayPal-Donate_$5-00457C?logo=paypal&logoColor=white&style=for-the-badge)](https://paypal.me/vishalvishwakarma984/5USD)

**☕ [Support with $5 via PayPal →](https://paypal.me/vishalvishwakarma984/5USD)** &nbsp;•&nbsp; `paypal.me/vishalvishwakarma984`

*Every coffee keeps the code caffeinated.* 💛

</div>


---

## 📄 License

Released under the **MIT License**. Use it, fork it, ship it.

<div align="center">
<br>
<sub>Built to kill the "log in again" chore. ⚡</sub>
</div>
