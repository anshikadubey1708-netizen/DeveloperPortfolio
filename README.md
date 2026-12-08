# Beginner Developer Ecosystem Portfolio

A capstone project that documents the first steps of a developer journey: working
on the Linux command line, automating tasks with Bash, consuming a REST API with
Python, and presenting the whole journey as a professional portfolio.

Everything here is intentionally small, readable and reproducible. Each script is
self-contained, uses only tools that ship with Linux/macOS (plus the Python
standard library), and has comments explaining *why* it does what it does.

---

## 1. Project overview

| Area | What was built | Evidence |
|---|---|---|
| Linux fundamentals | `system_info.sh` inspects the machine (OS, user, uptime, CPU, memory, disk, files) and writes a real report | `Linux/system_profile.txt` |
| Bash automation | `backup.sh` creates timestamped, verified archives with rotation; `sys_monitor.sh` checks CPU/memory/disk health | Working scripts + screenshots |
| Python + API | `fetch_data.py` calls a public REST API with `urllib.request`, prints the record and saves it as JSON | `API/response.json` |
| Professional portfolio | A 12-week learning roadmap and submission notes | `Portfolio/learning_roadmap.md`, `Portfolio/notes.txt` |

**Skills demonstrated:** Linux CLI, shell scripting, file permissions, process and
resource monitoring, Python standard library, HTTP/JSON, error handling,
technical documentation and Git-ready project structure.

---

## 2. Folder structure

```
DeveloperPortfolio/
├── README.md                  <- you are here
├── Linux/
│   ├── system_info.sh         <- collects a system snapshot
│   └── system_profile.txt     <- generated, real output of the script
├── ShellScripts/
│   ├── backup.sh              <- timestamped + checksummed backups with rotation
│   └── sys_monitor.sh         <- CPU / memory / disk health check with exit codes
├── API/
│   ├── fetch_data.py          <- stdlib HTTP + JSON client
│   └── response.json          <- generated, saved API response
├── Portfolio/
│   ├── learning_roadmap.md    <- 12-week plan: Linux, Bash, Git, Python, APIs, AI/DS
│   └── notes.txt              <- where to put the Resume PDF and LinkedIn screenshot
└── Screenshots/               <- evidence images for the submission
```

---

## 3. Q1–Q4 / CO1–CO4 mapping

The capstone is assessed across four questions (Q1–Q4) and four course outcomes
(CO1–CO4). This is how the artefacts line up:

| Quarter / Question | Course outcome | Folder | Primary artefact | What it proves |
|---|---|---|---|---|
| **Q1** | **CO1** — Use the Linux environment and command line | `Linux/` | `system_info.sh`, `system_profile.txt` | Can navigate the filesystem, read system state with standard commands, and document it |
| **Q2** | **CO2** — Automate repetitive tasks with shell scripts | `ShellScripts/` | `backup.sh`, `sys_monitor.sh` | Can write commented, parameterised Bash with validation, logging and exit codes |
| **Q3** | **CO3** — Write Python programs that integrate with APIs | `API/` | `fetch_data.py`, `response.json` | Can make HTTP requests, parse JSON, handle errors and persist data |
| **Q4** | **CO4** — Communicate growth and build a professional presence | `Portfolio/` | `learning_roadmap.md`, `notes.txt` | Can plan learning, document it clearly and prepare job-application material |
| **All** | CO1–CO4 | `Screenshots/` | Terminal and profile screenshots | Provides visual proof that the artefacts actually run |

Supporting evidence for every outcome sits in `Screenshots/` — see
`Portfolio/notes.txt` for the exact file names to use.

---

## 4. Prerequisites

| Tool | Needed for | Check with |
|---|---|---|
| Bash 4+ | Linux and ShellScripts modules | `bash --version` |
| Python 3.8+ | API module | `python3 --version` (or `python --version` on Windows) |
| Internet access | Fetching the sample API record | `curl -I https://jsonplaceholder.typicode.com` |
| Git (optional) | Version control and GitHub upload | `git --version` |

**Windows users:** run the `.sh` files in **WSL** (`wsl` in PowerShell) or
**Git Bash**. The Python script runs in normal PowerShell or CMD.

---

## 5. How to run everything

Clone or download the folder, then open a terminal in `DeveloperPortfolio/`.

### Step 0 — Make the scripts executable (Linux / macOS / WSL, once)

```bash
chmod +x Linux/system_info.sh ShellScripts/backup.sh ShellScripts/sys_monitor.sh
```

### 5.1 Linux — system information report

```bash
cd Linux
./system_info.sh                       # writes system_profile.txt in Linux/
./system_info.sh ~/my_report.txt       # (optional) custom output file
cat system_profile.txt
```

Expected result: a ten-section report covering OS, user, uptime, CPU, memory,
disk, largest home directories, project files, network interfaces and installed
tools. The committed `system_profile.txt` is a real run of this script.

### 5.2 ShellScripts — backup automation

```bash
cd ShellScripts
./backup.sh                                   # backs up the whole project to ~/backups/developer-portfolio
./backup.sh /path/to/folder                   # back up a different folder
./backup.sh /path/to/folder /mnt/usb/backup   # choose the destination
KEEP=10 ./backup.sh                           # keep the 10 newest archives
```

What it does:

1. Creates `FolderName_YYYYMMDD-HHMMSS.tar.gz` in the backup folder.
2. Skips `.git`, `node_modules`, `__pycache__`, `*.pyc`, `*.tmp`, `Thumbs.db`.
3. Verifies the archive with `tar -tzf` and writes a `.sha256` checksum file.
4. Deletes old archives beyond `KEEP` (default 5) and logs everything to
   `~/backups/developer-portfolio/backup.log`.

Exit codes: `0` success, `1` bad source/usage, `2` archive or verification failure.

### 5.3 ShellScripts — health monitor

```bash
cd ShellScripts
./sys_monitor.sh                          # check / with default thresholds
./sys_monitor.sh /home                    # check disk usage of another path
./sys_monitor.sh --path /var --cpu 90 --mem 90 --disk 95
CPU_THRESHOLD=70 MEM_THRESHOLD=80 ./sys_monitor.sh
```

Thresholds default to **80% CPU, 85% memory, 90% disk**; anything within 10
points of a limit is shown as `WARNING`. Exit codes: `0` healthy, `1` warning,
`2` critical — useful for cron jobs:

```bash
# Every 15 minutes, append health status to a log
*/15 * * * * /full/path/to/ShellScripts/sys_monitor.sh / >> ~/health.log 2>&1
```

### 5.4 API — fetch and save JSON

```bash
cd API
python fetch_data.py         # Windows
python3 fetch_data.py        # Linux / macOS
```

Expected output:

```text
Fetching data from: https://jsonplaceholder.typicode.com/posts/1
HTTP status : 200
...
{
  "userId": 1,
  "id": 1,
  "title": "sunt aut facere repellat provident occaecati excepturi optio reprehenderit",
  "body": "quia et suscipit..."
}
...
Saved formatted JSON to: .../API/response.json
```

The saved `response.json` is already included, so the project is complete even
before the script is re-run. Failures (no internet, HTTP error, invalid JSON)
print a clear message and exit with code `1`.

### 5.5 Portfolio documents

* Open `Portfolio/learning_roadmap.md` and follow the 12-week plan.
* Read `Portfolio/notes.txt` and add your resume and LinkedIn screenshot to the
  indicated locations before submitting.

---

## 6. Screenshots checklist

Take these once and store them in `Screenshots/` (names are suggestions, details
in `Portfolio/notes.txt`):

1. `01_system_info.png` — terminal running `system_info.sh`.
2. `02_backup.png` — `backup.sh` output plus `ls -lh ~/backups/developer-portfolio`.
3. `03_sys_monitor.png` — `sys_monitor.sh` output.
4. `04_api_fetch.png` — `python fetch_data.py` output.
5. `05_linkedin_profile.png` — your LinkedIn profile page.

---

## 7. Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `bash: ./backup.sh: /bin/bash^M: bad interpreter` | File saved with Windows CRLF line endings | `sed -i 's/\r$//' ShellScripts/*.sh`, then run again |
| `Permission denied` | Script is not executable | `chmod +x script.sh` or run `bash script.sh` |
| `python: command not found` | Windows Store alias or Python not on PATH | Use `python3`, or install Python from python.org |
| API error `Name or service not known` | No DNS/internet, VPN or proxy blocking | Check connection; the error message includes the reason |
| `tar: file changed as we read it` | Files changed during backup | Harmless warning; the archive is kept and verified |
| Report shows `n/a` for a field | Command missing on a minimal distro | Expected fallback behaviour; the script never crashes |

---

## 8. Design decisions (why it is built this way)

* **Standard library only** — no `pip install`, so the project runs on any
  machine and is easy for a reviewer to reproduce.
* **Fail loudly, continue safely** — scripts validate inputs, quote variables and
  use exit codes instead of silently ignoring errors.
* **Real output, not mock-ups** — `system_profile.txt` and `response.json` are
  produced by the included scripts.
* **Separation of concerns** — one folder per course question, so each artefact
  maps directly to its CO for assessment.

---

## 9. Submission checklist

- [ ] All five folders exist and contain the listed files.
- [ ] `Linux/system_profile.txt` was regenerated on your own machine.
- [ ] `backup.sh` and `sys_monitor.sh` run without errors.
- [ ] `API/response.json` exists after running `fetch_data.py`.
- [ ] `Portfolio/notes.txt` instructions followed (resume + LinkedIn screenshot).
- [ ] Screenshots added to `Screenshots/`.
- [ ] Repository pushed to GitHub with a short description and topics
      (`linux`, `bash`, `python`, `api`, `portfolio`).

---

*Author: add your name, course and date here before submitting.*
