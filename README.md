# stolnk-skill — Push AI Output Straight to Any of Your Devices

> Give Claude Code, Cursor, Codex, Antigravity, or any terminal agent the ability to send **HTML reports, interactive pages, Markdown docs, folders, or any file** directly to your **iPhone, Android, Mac, Windows, or Linux** device via [Stolnk](https://stolnk.com) (v1.1.0+).

![Push AI-generated HTML straight to your phone via Stolnk](./assets/demo.gif)

```bash
# Works out of the box with curl (zero config):
curl --fail-with-body -F "file=@report.html" https://yourname.stolnk.com

# Or automatically upgraded with standalone stolnk-cli (LAN / same-account STUN P2P + E2E + 20 GB + subdir delivery + online workspace organization):
stolnk-cli devices                                                   # List same-account devices
stolnk-cli tree --to myphone                                         # Inspect workspace folders (works offline)
stolnk-cli send report.html --to myphone --dir "reading/ai"          # Deliver straight into a subdirectory
stolnk-cli ls --to myphone --depth 2                                 # Browse files & folders while online
stolnk-cli rename "draft.md" "2026-12-summary.md" --to myphone       # Rename/organize online workspace
```

No environment variables, no API keys, no messaging apps, no cables.
HTML renders natively as a web page on mobile; Markdown renders formatted—even if the target device was offline when the agent finished.

---

## Why?

When your AI agent generates a rich HTML dashboard, research report, or Markdown summary on your computer, reading it on your phone or moving it to another machine usually means emailing it to yourself, dropping it in Slack/WeChat (where HTML opens as raw source code), or wrestling with cloud drives.

With **Stolnk** + `stolnk-push`:
1. Every device (iOS, Android, macOS, Windows, Linux) gets a permanent inbox address: `yourname.stolnk.com` ([Download Stolnk](https://stolnk.com/download)).
2. Tell your AI agent: *"Generate an HTML summary of today's PRs and send it to my phone."*
3. Open Stolnk on your phone or computer → read the rendered page directly in your workspace (root or the exact subdirectory the AI chose).

---

## Two-Tier Transport (Automatic)

| Mode | When used | Capabilities |
| :--- | :--- | :--- |
| **Stolnk CLI (`stolnk-cli`)** (Preferred) | Bundled with Stolnk on macOS (`/Applications/Stolnk.app/Contents/MacOS/stolnk-cli`), Windows (`%LOCALAPPDATA%\Programs\Stolnk\stolnk-cli.exe`), and Linux (`/usr/bin/stolnk-cli`) | **LAN WebRTC & same-account STUN P2P direct first** → auto cloud E2E fallback, up to **2 GB / 20 GB**, folders auto-zipped, multi-file batch, uses saved default inbox |
| **Direct `curl`** (Fallback) | Any machine without Stolnk Desktop | Zero dependencies, 1 file per request up to **95 MiB** |

### Companion URLs per Device
- **Inbox**: `https://yourname.stolnk.com`
- **Download Links Hub**: `https://yourname.stolnk.com/link` (all active public download links in one page)

---

## Install (Zero Config)

### Claude Code / Antigravity / Agent Skills Standard

Copy this folder into your skills directory:

```bash
# Personal (available in all projects)
git clone https://github.com/landar26/stolnk-skill.git ~/.claude/skills/stolnk-push

# Or project-local
git clone https://github.com/landar26/stolnk-skill.git .claude/skills/stolnk-push
```

Update anytime with:

```bash
git -C ~/.claude/skills/stolnk-push pull
```

### Cursor

Copy `SKILL.md` into `.cursor/rules/stolnk-push.mdc` (or reference it in your Cursor rules).

> **Tip**: With Stolnk Desktop installed, set your default inbox once and the AI will send directly without asking. Without it, add `My Stolnk inbox is yourname.stolnk.com` to your `CLAUDE.md` or Cursor Rules.

---

## Example Prompts

- *"Turn this analysis into a clean mobile-friendly HTML report and file it into my phone's reading folder."*
- *"Check my iPhone's Stolnk folders, rename messy downloads cleanly, and organize them by project."*
- *"Summarize the git diff into Markdown and push it to `ryan.stolnk.com`."*

---

## Limits & Privacy

- **Stolnk Desktop CLI**: End-to-end encrypted locally before leaving your machine, preferring direct LAN transfer on the same Wi-Fi and STUN P2P between your own signed-in devices across networks (zero relay quota used), with automatic cloud E2E fallback up to **2 GB Free / 20 GB Pro** (300 GB/mo pooled across your email account).
- **Direct `curl` fallback**: One file per request up to **95 MiB**. Arrives over HTTPS at Stolnk's edge worker and is immediately encrypted with the recipient device's public key before storage—plaintext exists in edge memory for the duration of that single request. Don't use `curl` for raw secrets; use Stolnk Desktop or the browser send page for full client-side E2E encryption.

---

## 中文说明

让 Claude Code、Cursor、Codex、Antigravity 或任何命令行 AI Agent，直接把生成的 **HTML 报告、交互页面、Markdown 文档、文件夹或任意文件**一键推送到你的 **iPhone、Android、Mac、Windows 或 Linux** 设备。

### 为什么好用？
- **零配置**：不需要设环境变量、不需要 API Key，装完 Skill 即可用。
- **全平台互通 & 自动升级传输**：本机安装了 Stolnk 桌面端时，AI 会自动优先调用桌面端 CLI——支持**局域网满速直连**与**同账号跨网 STUN P2P 直连**（不耗中转流量）、**端到端加密**、**20 GB 大文件**、**文件夹自动打包**，且直接复用默认收件箱。
- **未装桌面端无缝兜底**：自动回退到系统自带的 `curl`（≤ 95 MiB），任意终端即刻可用。
- **原生移动端阅读 & 配套入口**：HTML 报告在手机上直接按网页渲染，Markdown 自动排版；同时配套 `yourname.stolnk.com/link`（下载链接汇总页）。

### 快速使用
1. 在 iPhone / Android / Mac / Windows / Linux 安装 [Stolnk](https://stolnk.com/download)，选一个专属收件地址 `yourname.stolnk.com`。
2. 把本仓库克隆到 `~/.claude/skills/stolnk-push`（或复制 `SKILL.md` 到 Cursor Rules）。
3. 直接对 AI 说：**「把这份分析做成适合手机阅读的 HTML 报告，发到我手机上」**。

---

## License

MIT
