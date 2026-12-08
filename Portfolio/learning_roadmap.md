# Learning Roadmap — Beginner Developer Ecosystem

A realistic 12-week plan that takes you from "I can open a terminal" to "I can
build, document and publish small working projects". It covers the six areas in
this capstone: **Linux, Bash, Git/GitHub, Python, APIs, and AI/Data Science**.

**How to use it:** one focused block per day (60–90 minutes) beats a weekend
cram. Tick boxes as you go, keep every exercise in a Git repo, and write two or
three lines in a learning log after each session.

---

## 0. The big picture

```
Weeks 1-2   Linux + command line        -> confidence in the terminal
Weeks 3-4   Bash scripting              -> automate boring work
Weeks 5-6   Git + GitHub                -> version, share, collaborate
Weeks 7-9   Python                     -> general-purpose programming
Weeks 10-11 APIs + HTTP/JSON            -> connect programs to the world
Week 12     AI/Data Science + portfolio -> apply everything, publish it
```

Weekly rhythm:

| Day | Focus |
|---|---|
| Mon | New concept + notes |
| Tue | Guided practice |
| Wed | Small exercise from memory |
| Thu | Apply it to the capstone project |
| Fri | Review, fix notes, commit |
| Sat | One mini project (optional) |
| Sun | Rest / light reading |

---

## 1. Linux (weeks 1–2)

**Goal:** move around a Linux system confidently and read its state without a GUI.

### Core concepts
- Filesystem hierarchy: `/`, `/home`, `/etc`, `/var`, `/tmp`, `/proc`, `/usr`
- Paths: absolute vs relative, `.`, `..`, `~`, `-`
- Files: `ls -la`, `cp`, `mv`, `rm`, `mkdir -p`, `touch`, `find`, `locate`
- Reading: `cat`, `less`, `head`, `tail -f`, `grep -r`, `wc -l`
- Permissions: `rwx`, users/groups, `chmod` (numeric and symbolic), `chown`, `umask`
- Processes: `ps aux`, `top`/`htop`, `kill`, `jobs`, `&`, `Ctrl+C`, `Ctrl+Z`, `fg`
- I/O: stdin/stdout/stderr, `>`, `>>`, `2>`, `|`, `tee`, `/dev/null`
- Packages: `apt` / `dnf` / `pacman` basics
- Networking: `ip addr`, `ping`, `curl -I`, `ss -tulpn`, `ssh`, `scp`
- Archives: `tar -czf`, `tar -xzf`, `zip`/`unzip`

### Must-know commands to practise
```bash
pwd; ls -lah; cd /var/log; du -sh * | sort -rh | head
df -h; free -h; uptime; whoami; uname -a; date
find . -name "*.log" -mtime -7
grep -rn "ERROR" /var/log/ 2>/dev/null | head
chmod 750 script.sh; ls -l script.sh
ps aux | grep python | grep -v grep
```

### Practice
- [ ] Recreate the folder tree of this project from the terminal only.
- [ ] Find the five largest files under your home folder.
- [ ] Create a file, make it read-only, try to edit it, then fix permissions.
- [ ] Read `Linux/system_info.sh` line by line and explain each command.
- [ ] Run it and match every section of `system_profile.txt` to a command.

### Done when
You can inspect OS, user, uptime, disk and memory without looking anything up,
and explain what `chmod 644` and `chmod 755` mean.

**Resources:** `man` pages, `tldr` (optional), Linux Journey, OverTheWire: Bandit
(levels 0–15), Ubuntu Server tutorials.

---

## 2. Bash scripting (weeks 3–4)

**Goal:** turn repeated terminal steps into reliable, commented scripts.

### Core concepts
- Shebang `#!/usr/bin/env bash`, running with `bash file.sh` vs `./file.sh`
- Variables, quoting (`"$var"`), command substitution `$(...)`
- Arguments: `$1`, `$@`, `$#`, `shift`, flags parsing with `case`
- Exit codes: `$?`, `exit 0/1/2`, `set -euo pipefail` (and its trade-offs)
- Tests: `[ -f ]`, `[ -d ]`, `-z`, `-eq`, `&&`, `||`
- Conditionals: `if`, `elif`, `case`
- Loops: `for`, `while read -r line`, `break`, `continue`
- Functions, local variables, `return`
- Text processing: `grep`, `cut`, `awk`, `sed`, `sort`, `uniq`, `tr`, `xargs`
- Redirection and logging: `>>`, `tee -a`, timestamps with `date`
- Scheduling: `cron` syntax, `crontab -e`, `systemd` timers (awareness)
- Safety: `rm -rf` dangers, `mktemp`, dry-run flags, quoting paths with spaces

### Practice
- [ ] Rewrite a manual backup as a script that adds a timestamp.
- [ ] Add `--help`, argument validation and exit codes to `sys_monitor.sh`.
- [ ] Write a script that renames every `.jpeg` to `.jpg` in a folder.
- [ ] Write a script that reports the 3 largest files in `$HOME`.
- [ ] Schedule `sys_monitor.sh` with cron and confirm it logs.
- [ ] Run `shellcheck` on all your scripts and fix every warning.

### Done when
You can write a 50-line script with functions, logging, input checks and a
non-zero exit on failure — and explain it to someone else.

**Resources:** ShellCheck, Bash Guide (mywiki.wooledge.org), Google Shell Style
Guide, `man 5 crontab`.

---

## 3. Git and GitHub (weeks 5–6)

**Goal:** track work safely, write meaningful history, and publish a portfolio.

### Core concepts
- Repo lifecycle: `git init`, `clone`, `status`, `add`, `commit`, `log --oneline`
- The three areas: working tree, staging area, repository
- `.gitignore`, `.gitkeep`, `README.md` as the front door
- Diffs: `git diff`, `git diff --staged`
- Branches: `switch -c`, `merge`, fast-forward vs merge commit
- Remotes: `remote add`, `push -u`, `pull --rebase`, `fetch`
- Undo: `restore`, `reset` (soft/mixed/hard), `revert`, `stash`
- Pull requests, code review, issues, project boards
- Conventional commits: `feat:`, `fix:`, `docs:`, `chore:`
- Secrets: never commit `.env`, tokens or keys; rotate if you do

### Practice
- [ ] Initialise Git in this portfolio and make at least 10 small commits.
- [ ] Create a branch `feature/sys-monitor`, add a threshold flag, open a PR, merge it.
- [ ] Write a `.gitignore` for Python, macOS and Windows artefacts.
- [ ] Push to GitHub with a description, topics and a clean README.
- [ ] Deliberately break a file, then recover it with `git restore` and `git revert`.

### Done when
You can explain staged vs unstaged, resolve a simple merge conflict, and your
GitHub profile shows at least three documented repositories.

**Resources:** Pro Git (free), GitHub Skills, Oh My Git! (game), Learn Git Branching.

---

## 4. Python (weeks 7–9)

**Goal:** read, write and debug small programs without copying blindly.

### Core concepts
- Running files and the REPL; `python3` vs `python`; virtual environments
- Types: `int`, `float`, `str`, `bool`, `None`, `list`, `dict`, `tuple`, `set`
- Control flow: `if`, `for`, `while`, `break`, `continue`, `range`, `enumerate`
- Functions: parameters, defaults, `*args`/`**kwargs`, return values, docstrings
- Files: `open()`, `with`, `pathlib.Path`, encodings, reading/writing JSON
- Errors: exceptions, `try/except/else/finally`, raising, custom messages
- Modules: standard library tour (`os`, `sys`, `json`, `datetime`, `pathlib`,
  `re`, `random`, `statistics`, `csv`, `argparse`)
- OOP basics: `class`, `__init__`, attributes, methods, `__repr__`
- Style: PEP 8, f-strings, small functions, type hints (light)
- Testing: `assert`, `pytest` basics, test one function
- Tooling: `venv`, `pip`, `requirements.txt`, `ruff`/`black` (optional)

### Practice
- [ ] Rewrite `fetch_data.py` from scratch without looking at it.
- [ ] Build a CLI to-do list that stores tasks in `tasks.json`.
- [ ] Write a script that reads a CSV and prints the top 5 rows by a column.
- [ ] Add a `--url` argument with `argparse` to the API fetcher.
- [ ] Write three `pytest` tests for a function that parses the JSON response.

### Done when
You can solve small problems from scratch, structure code into functions, and
handle errors instead of crashing with a traceback.

**Resources:** Python docs tutorial, Automate the Boring Stuff, Real Python,
Exercism Python track, Advent of Code (easy days).

---

## 5. APIs (weeks 10–11)

**Goal:** understand how programs talk to services over HTTP and use that data.

### Core concepts
- Client/server, request/response, endpoints, resources
- HTTP methods: GET, POST, PUT/PATCH, DELETE
- Status codes: 2xx, 3xx, 4xx, 5xx (especially 200, 201, 400, 401, 403, 404, 429, 500)
- Headers: `Content-Type`, `Accept`, `Authorization`, `User-Agent`
- JSON: objects, arrays, nesting, `json.loads` / `json.dumps`
- Query parameters, pagination, rate limits
- Authentication: API keys, bearer tokens, environment variables (never hardcode)
- `urllib.request` (standard library) vs `requests` (third party)
- Error handling: timeouts, retries with backoff, validating the response
- Documentation reading: OpenAPI/Swagger, Postman collections
- Ethics: public test APIs only, respect terms and rate limits

### Practice
- [ ] Call three JSONPlaceholder endpoints and print selected fields.
- [ ] Fetch a list, filter it in Python, save the result to a new JSON file.
- [ ] Add timeout and retry logic to `fetch_data.py`.
- [ ] Send a POST request (JSONPlaceholder accepts and echoes it).
- [ ] Read the docs for a public API (weather, GitHub, or a currency API) and
      fetch one real record using an API key stored in an environment variable.

### Done when
You can look at an API's docs and write a working script that fetches, validates
and saves data, with sensible error messages.

**Resources:** MDN HTTP overview, JSONPlaceholder, httpbin.org, Postman Learning
Center, public-apis list on GitHub.

---

## 6. AI and Data Science (week 12 and ongoing)

**Goal:** use data and AI tools responsibly as a developer, not just as a user.

### Foundations
- Python data stack: `numpy`, `pandas`, `matplotlib`
- Data workflow: load → clean → explore → visualise → conclude
- Statistics basics: mean/median, spread, correlation vs causation, sampling bias
- Notebooks: Jupyter, cells, reproducibility, restart-and-run-all
- Versioning data and experiments; keeping secrets out of notebooks

### Machine learning basics
- Supervised vs unsupervised; features, labels, train/test split
- Common models: linear/logistic regression, decision trees, k-means
- Metrics: accuracy, precision, recall, F1, MAE/RMSE; overfitting and validation
- `scikit-learn` pipeline: `fit`, `predict`, `score`
- Prompt engineering and LLM APIs: context, temperature, tokens, cost
- Limitations: hallucinations, bias, privacy, licensing, human review

### Practice
- [ ] Load a CSV with pandas; print shape, dtypes, missing values and describe().
- [ ] Clean a messy dataset (dates, duplicates, nulls) and save the result.
- [ ] Plot two charts that answer a real question about the data.
- [ ] Train a classifier on a small dataset and report accuracy honestly.
- [ ] Write a one-page summary of what the data does and does not prove.
- [ ] Build a tiny "ask my notes" script using an LLM API with your own key.

### Done when
You can take a raw dataset to a clear, honest conclusion, and you can explain
what an AI model can and cannot be trusted to do.

**Resources:** pandas 10 minutes, Kaggle Learn, scikit-learn user guide,
fast.ai (later), StatQuest (YouTube), Elements of AI (free course).

---

## 7. Weekly schedule with deliverables

| Week | Theme | Deliverable |
|---|---|---|
| 1 | Linux basics | Notes + 30 commands practised; Bandit levels 0–10 |
| 2 | Linux system inspection | `Linux/system_profile.txt` regenerated and explained |
| 3 | Bash fundamentals | First working `backup.sh` |
| 4 | Bash robustness | `sys_monitor.sh` + ShellCheck clean + cron entry |
| 5 | Git basics | Portfolio repo with 10+ commits |
| 6 | GitHub collaboration | Branch + PR + published README |
| 7 | Python fundamentals | 10 small exercises committed |
| 8 | Files, JSON, errors | To-do CLI storing JSON |
| 9 | Testing and tooling | `pytest` tests + `requirements.txt` |
| 10 | HTTP and JSON | API fetcher with timeout and retries |
| 11 | Real API + auth | Script using an env-var API key |
| 12 | AI/DS + polish | Small data analysis + final portfolio review |

---

## 8. Portfolio and job-readiness checklist

- [ ] Resume PDF added to `Portfolio/` with the agreed file name.
- [ ] LinkedIn profile updated (headline, About, projects, skills).
- [ ] LinkedIn screenshot saved in `Screenshots/`.
- [ ] GitHub profile README with a short bio and pinned projects.
- [ ] Every repository has a README: what, why, how to run, screenshot.
- [ ] At least one project you can demo in under five minutes.
- [ ] You can explain every line of your own capstone scripts.
- [ ] No secrets, tokens or personal data committed anywhere.

---

## 9. Learning log template

Copy this into a notes file for each session:

```
Date:
Time spent:
Topic:
What I built / practised:
One thing that confused me:
One thing I can now explain:
Next step:
```

---

## 10. Rules that keep momentum

1. **Small and finished beats big and abandoned.** Ship a 20-line script today.
2. **Type code, never copy-paste blindly.** If you cannot explain it, do not keep it.
3. **Break things on purpose.** Then fix them. That is the actual skill.
4. **Document as you go.** A README written weeks later is fiction.
5. **Ask precise questions.** "It does not work" cannot be answered; paste the error.
6. **Review weekly.** Delete what you did not use; keep what you learned from.
