---
name: stolnk-push
description: Send files or folders (especially AI-generated HTML reports, interactive pages, Markdown summaries, images, or build artifacts) directly to any of the user's Stolnk devices (iPhone, Android, Mac, Windows, or Linux) via their Stolnk inbox URL (https://<name>.stolnk.com). Use when the user asks to "send this to my phone", "push to my iPhone/Android/Mac/PC", "send to <name>.stolnk.com", or wants to read generated HTML/Markdown output on mobile or another machine.
---

# Stolnk Push (`stolnk-push`)

Push files or folders straight to any of the user's devices (**iPhone, Android, macOS, Windows, or Linux**) via their Stolnk inbox address (`https://<name>.stolnk.com`).

HTML files render natively as interactive web pages on mobile; Markdown files render formatted—no zip, no cable, no messaging app compression, and it delivers even if the target device is offline.

## Step-by-Step Procedure

### 1. Prepare the File

- Ensure the content is saved to a **real local path** on disk (do **not** pipe from stdin).
- For **HTML output**, generate a self-contained single-file HTML (inline CSS/JS, `<meta name="viewport" content="width=device-width, initial-scale=1">`) so it renders cleanly on mobile without broken relative assets.
- For **Markdown**, standard `.md` files render formatted natively inside Stolnk.

### 2. Choose the Transport (Prefer Local `stolnk-cli`)

Check whether the standalone `stolnk-cli` binary is installed:
- **macOS**: `/Applications/Stolnk.app/Contents/MacOS/stolnk-cli` (or `stolnk-cli` on `PATH`)
- **Windows**: `%LOCALAPPDATA%\Programs\Stolnk\stolnk-cli.exe` (or `stolnk-cli` on `PATH`)
- **Linux**: `/usr/bin/stolnk-cli` (or `stolnk-cli` on `PATH`)

#### Option A: Local `stolnk-cli` (Preferred)

Use `stolnk-cli` whenever installed. It is a lightweight C++ binary powered directly by `stolnk-core` that automatically tries **direct LAN WebRTC** (and **cross-network STUN P2P** between devices signed into the same email account) before falling back to **client-side E2E encrypted cloud relay**, supports **multiple files, folders (auto-zipped), and large files up to 2 GB Free / 20 GB Pro**, and shares the desktop app's saved default inbox.

```bash
# macOS (uses the default inbox saved in Stolnk if --to is omitted):
/Applications/Stolnk.app/Contents/MacOS/stolnk-cli send /path/to/report.html

# Windows (PowerShell / cmd):
"%LOCALAPPDATA%\Programs\Stolnk\stolnk-cli.exe" send C:\path\to\report.html

# Linux (or any platform with stolnk-cli on PATH):
stolnk-cli send /path/to/report.html

# Target a specific device (accepts short name or full domain):
stolnk-cli send /path/to/report.html --to ryan.stolnk.com

# Multiple files / folders or password-protected inbox:
stolnk-cli send /path/to/file1.html /path/to/folder --to ryan --password "<password>"
```

- If the CLI exits with `code: "no_inbox"`, ask the user for their `<name>.stolnk.com` address and retry with `--to <name>.stolnk.com` (it will be saved as default for future sends).
- If it exits with `code: "password_required"` or `code: "wrong_password"`, ask the user for the inbox password and retry with `--password`.
- On success, stdout returns JSON:

```json
{
  "accepted": true,
  "inbox": "ryan.stolnk.com",
  "recipientOnline": true,
  "files": [{ "file": "report.html", "size": 12338, "transport": "lan" }]
}
```

#### Option B: Direct `curl` Fallback (Zero Dependencies)

When no desktop Stolnk CLI is installed:

1. **Determine the address**: Extract `<name>.stolnk.com` from the prompt, conversation history, or workspace instructions. Normalize to `https://<name>.stolnk.com`. If unknown, ask the user.
2. **Check limits**: The `curl` route accepts **one file per request, up to 95 MiB** (`99,614,720` bytes), from a real file path (no `file=@-` stdin pipes).
   - If the file exceeds **95 MiB** or is a folder, do **not** use `curl`: tell the user to install Stolnk desktop (`macOS` / `Windows` / `Linux`) or drop it via the browser page (`https://<name>.stolnk.com`).
3. **Upload via `curl`**:

```bash
# Standard inbox:
curl --fail-with-body -sS -F "file=@/path/to/report.html" "https://<name>.stolnk.com"

# Password-protected inbox (use header, or put -F "password=..." BEFORE -F "file=@..."):
curl --fail-with-body -sS -H "X-Stolnk-Password: <password>" -F "file=@/path/to/report.html" "https://<name>.stolnk.com"
```

- For multiple files, run one `curl` request per file.
- Optional capability probe: `curl -sS "https://<name>.stolnk.com?format=json"`.
- Related device URLs you can mention if helpful:
  - Shared clipboard: `https://<name>.stolnk.com/clip`
  - Public download links hub: `https://<name>.stolnk.com/link`

### 3. Handle Response & Errors

- Confirm the filename, size, transport (`LAN/P2P` or `Cloud` when using desktop CLI), and delivery status (`recipientOnline` or queued for next open) concisely to the user.
- **`401` / `password_required` / `wrong_password`**: Ask the user for the inbox password and retry.
- **`404` / `not_found`**: Ask the user to verify the spelling of `<name>.stolnk.com`.
- **`423` / `paused`**: The inbox is currently paused and not accepting files.
- **`413` / `quota_exceeded` / `file_too_large`**: Exceeds limit or monthly relay allowance; suggest the local Stolnk desktop app (LAN / STUN P2P direct transfer uses zero relay quota) or the browser page (`https://<name>.stolnk.com`).

## Privacy & Security Note

- **Stolnk Desktop CLI** encrypts files end-to-end on the sender's machine before any byte leaves the device (and transfers peer-to-peer over LAN or same-account STUN P2P whenever reachable).
- **Direct `curl`** sends plaintext over HTTPS to Stolnk's edge worker, which immediately encrypts it with the recipient's public key before storage. Do not use `curl` for raw secrets or credentials that must never touch a server in plaintext; use the Stolnk desktop CLI or browser send page instead.
