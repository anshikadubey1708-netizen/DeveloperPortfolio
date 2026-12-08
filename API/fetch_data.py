#!/usr/bin/env python3
"""fetch_data.py

Beginner Developer Ecosystem - APIs module (Q3 / CO3)

Fetches one sample record from the public JSONPlaceholder REST API, prints it in
a readable form, and stores the formatted JSON next to this script as
``response.json``.

Only the Python standard library is used, so there is nothing to install:

    python fetch_data.py        # Windows
    python3 fetch_data.py       # Linux / macOS

The script exits with status 0 on success and 1 when the network call or the
JSON parsing fails.
"""

import json
import sys
import urllib.error
import urllib.request
from pathlib import Path

# --------------------------------------------------------------------------
# Configuration
# --------------------------------------------------------------------------
URL = "https://jsonplaceholder.typicode.com/posts/1"
TIMEOUT_SECONDS = 15

# Always save beside this file, no matter which folder the script is run from.
SCRIPT_DIR = Path(__file__).resolve().parent
OUTPUT_FILE = SCRIPT_DIR / "response.json"

USER_AGENT = "BeginnerDeveloperEcosystem/1.0 (learning project)"


def fetch_json(url: str, timeout: int = TIMEOUT_SECONDS) -> dict:
    """Download ``url`` and return the decoded JSON object.

    A Request object lets us send an Accept header (asking for JSON) and a
    User-Agent, which some APIs require.
    """
    request = urllib.request.Request(
        url,
        headers={"Accept": "application/json", "User-Agent": USER_AGENT},
    )

    with urllib.request.urlopen(request, timeout=timeout) as response:
        status = response.status
        charset = response.headers.get_content_charset() or "utf-8"
        raw = response.read().decode(charset)

    print(f"HTTP status : {status}")
    print(f"Content-Type: application/json ({charset})")

    if not raw.strip():
        raise ValueError("The server returned an empty body.")

    return json.loads(raw)


def main() -> int:
    print(f"Fetching data from: {URL}")
    print("-" * 62)

    try:
        data = fetch_json(URL)
    except urllib.error.HTTPError as exc:
        print(f"ERROR: server returned HTTP {exc.code} - {exc.reason}", file=sys.stderr)
        return 1
    except urllib.error.URLError as exc:
        print(f"ERROR: could not reach the API - {exc.reason}", file=sys.stderr)
        print("Check your internet connection, proxy or firewall.", file=sys.stderr)
        return 1
    except (TimeoutError, ValueError, json.JSONDecodeError) as exc:
        print(f"ERROR: invalid or incomplete response - {exc}", file=sys.stderr)
        return 1

    # 1. Show the data in a human-friendly form.
    pretty = json.dumps(data, indent=2, ensure_ascii=False)
    print(pretty)
    print("-" * 62)

    # 2. A couple of fields, to show how you would use the data in code.
    if isinstance(data, dict):
        print(f"Post #{data.get('id')} written by user {data.get('userId')}")
        print(f"Title: {data.get('title', '(no title)')}")
        print(f"Body length: {len(str(data.get('body', '')))} characters")

    # 3. Save the formatted JSON for later use (newline at end of file).
    OUTPUT_FILE.write_text(pretty + "\n", encoding="utf-8")
    print(f"Saved formatted JSON to: {OUTPUT_FILE}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
