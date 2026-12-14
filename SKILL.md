---
name: stolnk-push
description: Send files or folders to any of the user's Stolnk devices (iPhone, Android, Mac, Windows, or Linux), inspect same-account workspace directory trees (even offline), deliver files into specific subdirectories, and organize/rename files on online same-account devices. Use when the user asks to "send this to my phone", "push to my iPhone/Android/Mac/PC", "send to <name>.stolnk.com", "put this into a folder on my phone", or "organize/rename files in my Stolnk workspace".
---

# Stolnk Push & Workspace (`stolnk-push`)
<!-- stolnk-skill-version: 2.0.0 -->

Push files or folders straight to any of the user's devices (**iPhone, Android, macOS, Windows, or Linux**) via Stolnk (`https://<name>.stolnk.com`), inspect same-account workspace directory trees, deliver files into specific subdirectories, and organize/rename files when a same-account device is online.

HTML files render natively as interactive web pages on mobile; Markdown files render formatted—no zip, no cable, no messaging app compression, and file delivery works even if the target device is offline.

## Step-by-Step Procedure

### 1. Prepare the File (for Delivery)

- Ensure the content is saved to a **real local path** on disk (do **not** pipe from stdin).
- For **HTML output**, generate a self-contained single-file HTML (inline CSS/JS, `<meta name="viewport" content="width=device-width, initial-scale=1">`) so it renders cleanly on mobile without broken relative assets.
- For **Markdown**, standard `.md` files render formatted natively inside Stolnk.

### 2. Choose the Transport (Prefer Local `stolnk-cli`)

Check whether the standalone `stolnk-cli` binary is installed:
- **macOS**: `/Applications/Stolnk.app/Contents/MacOS/stolnk-cli` (or `stolnk-cli` on `PATH`)
- **Windows**: `%LOCALAPPDATA%\Programs\Stolnk\stolnk-cli.exe` (or `stolnk-cli` on `PATH`)
- **Linux**: `/usr/bin/stolnk-cli` (or `stolnk-cli` on `PATH`)

#### Option A: Local `stolnk-cli` (Preferred)

Use `stolnk-cli` whenever installed. It is powered by `stolnk-core`, automatically tries **direct LAN WebRTC** and **same-account STUN P2P** before falling back to **client-side E2E encrypted cloud relay**, supports files up to 2 GB Free / 20 GB Pro, and reuses the desktop app's device identity and same-account login (no extra API token needed).

##### A1. Discover Same-Account Devices & Inspect Directory Tree (Works Offline)

```bash
# List all devices signed into the same Stolnk email account (shows online status & tree availability):
stolnk-cli devices

# Inspect a same-account device's workspace directory tree (E2E encrypted snapshot; works even if offline):
stolnk-cli tree --to ryan-iphone
```

- When the user wants a file filed into an appropriate folder (or mentions a category/project), run `stolnk-cli devices` (if target device isn't specified) and `stolnk-cli tree --to <device>` first to see the exact existing folders.
- All platforms (iOS, Android, macOS, Windows, Linux) land into their **workspace root** by default when `--dir` is omitted.

##### A2. Deliver Files (Root or Specific Subdirectory)

```bash
# Default inbox root (uses saved default inbox if --to is omitted):
stolnk-cli send /path/to/report.html

# Target a specific device and subdirectory (auto-creates missing subdirs when enabled on receiver):
stolnk-cli send /path/to/report.html --to ryan-iphone --dir "阅读/AI"

# Multiple files or password-protected inbox:
stolnk-cli send /path/to/file1.html /path/to/file2.md --to ryan --dir "reports/2026-12" --password "<password>"
```

- Targeted subdirectory delivery (`--dir`) is only allowed between devices signed into the **same Stolnk email account** (or to the local device itself).
- If `stolnk-cli tree` returns `not_logged_in`, `same_account_required`, or `tree_not_available`, fall back to standard `stolnk-cli send` without `--dir` (or inform the user to sign into the same Stolnk email account on both devices).

##### A3. Browse & Organize Online Same-Account Workspaces (Lossless Only)

When a same-account target device is **online** (`online: true` in `stolnk-cli devices`), you can inspect files inside its workspace and organize/rename them via E2E-encrypted online RPC:

```bash
# List files and folders inside a workspace path (depth 1..5):
stolnk-cli ls --to ryan-iphone --depth 2
stolnk-cli ls "工作" --to ryan-iphone --depth 1

# Create a subdirectory:
stolnk-cli mkdir "工作/2026-12" --to ryan-iphone

# Rename a file or folder in place (never overwrites existing entries):
stolnk-cli rename "IMG_1234.png" "首页设计稿.png" --to ryan-iphone

# Move a file or folder (optionally renaming and auto-creating destination dir):
stolnk-cli mv "首页设计稿.png" "工作/设计稿" --name "v2-首页设计稿.png" --to ryan-iphone
stolnk-cli mv "report.pdf" "归档" --on-conflict rename --to ryan-iphone

# Batch-organize many files in a single round-trip (up to 100 mkdir/rename/move ops):
stolnk-cli organize --ops-file /tmp/organize-ops.json --to ryan-iphone
```

Example `/tmp/organize-ops.json`:
```json
[
  { "op": "mkdir", "path": "工作/2026-12" },
  { "op": "move", "src": "notes.md", "dst_dir": "工作/2026-12", "new_name": "周报-1214.md" },
  { "op": "rename", "path": "draft.html", "new_name": "ai-summary.html" }
]
```

- **Lossless only**: Deletion and trash operations are deliberately unsupported.
- **Safety guideline**: Before running a large batch reorganization (`organize`) across many user files, summarize the planned renames/moves concisely for the user unless the user explicitly asked you to organize autonomously.
- If the target device is offline (`code: "device_offline"`), inform the user to open Stolnk on that device before running `ls` / `mkdir` / `rename` / `mv` / `organize` (note that `tree` and `send --dir` still work offline!).

#### Option B: Direct `curl` Fallback (Zero Dependencies, Root Delivery Only)

When no desktop Stolnk CLI is installed:

1. **Determine the address**: Extract `<name>.stolnk.com` from the prompt, conversation history, or workspace instructions. Normalize to `https://<name>.stolnk.com`. If unknown, ask the user.
2. **Check limits**: The `curl` route accepts **one file per request, up to 95 MiB** (`99,614,720` bytes), from a real file path (no `file=@-` stdin pipes). Anonymous `curl` always lands in the workspace root and cannot inspect directory trees or specify `--dir`.
3. **Upload via `curl`**:

```bash
# Standard inbox:
curl --fail-with-body -sS -F "file=@/path/to/report.html" "https://<name>.stolnk.com"

# Password-protected inbox (use header, or put -F "password=..." BEFORE -F "file=@..."):
curl --fail-with-body -sS -H "X-Stolnk-Password: <password>" -F "file=@/path/to/report.html" "https://<name>.stolnk.com"
```

- For multiple files, run one `curl` request per file.
- Optional capability probe: `curl -sS "https://<name>.stolnk.com?format=json"`.

### 3. Handle Response & Errors

- Confirm the filename, target device, target subdirectory (if any), size, transport (`LAN/P2P` or `Cloud`), and delivery status (`recipientOnline` or queued for next open) concisely to the user.
- **`401` / `password_required` / `wrong_password`**: Ask the user for the inbox password and retry.
- **`403` / `not_logged_in` / `same_account_required` / `target_dir_not_allowed`**: Explain that directory tree inspection, `--dir`, and online organization require both devices to be signed into the same Stolnk email account.
- **`409` / `device_offline`**: Target device must be online for live `ls` / `mkdir` / `rename` / `mv` / `organize`.
- **`409` / `tree_key_pending`**: Current device just joined the account; open Stolnk once on the target device so it encrypts its tree key for this device.
- **`404` / `tree_not_available`**: Target device has disabled directory sharing or hasn't synced its tree yet.
- **`423` / `paused`**: The inbox is currently paused and not accepting files.
- **`413` / `quota_exceeded` / `file_too_large`**: Exceeds limit or monthly relay allowance; suggest the local Stolnk desktop app (LAN / STUN P2P direct transfer uses zero relay quota) or the browser page (`https://<name>.stolnk.com`).

## Privacy & Security Note

- **Stolnk Desktop CLI** encrypts files, target subdirectories, workspace directory trees, and online organization RPCs end-to-end with the devices' P-256 keys—Stolnk's server never sees plaintext filenames, folder names, or file contents.
- **Direct `curl`** sends plaintext over HTTPS to Stolnk's edge worker, which immediately encrypts it with the recipient's public key before storage. Do not use `curl` for raw secrets or credentials that must never touch a server in plaintext; use `stolnk-cli` or the browser send page instead.
