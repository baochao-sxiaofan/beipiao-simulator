"""One paid TokenHub Flash job. Resume by running the same command again."""
import argparse
import base64
import json
import os
import re
from pathlib import Path
import shutil
import subprocess
import sys
import time
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen

ROOT = Path(__file__).resolve().parents[1] / "review/hy3d"
MODEL = "hy-3d-3.6-flash"
API = "https://tokenhub.tencentmaas.com/v1/api/3d/"
KEYCHAIN = ["-a", "hy3d", "-s", "day-of-ruin.tokenhub"]


def credential():
    key = os.environ.get("TOKENHUB_API_KEY", "").strip()
    if not key and sys.platform == "darwin":
        lookup = subprocess.run(
            ["/usr/bin/security", "find-generic-password", *KEYCHAIN, "-w"],
            capture_output=True, text=True)
        if lookup.returncode:
            sys.exit(f"macOS Keychain lookup failed (security exit {lookup.returncode}). "
                     "Retry outside the sandbox with the login keychain unlocked before entering a new key.")
        key = lookup.stdout.strip()
        if not key:
            sys.exit("TokenHub Keychain item is empty. Run --setup-key once.")
    if not key:
        sys.exit("No TokenHub credential. Configure TOKENHUB_API_KEY or run --setup-key.")
    return key


def request(action, key, payload):
    body = json.dumps(dict(payload, model=MODEL)).encode()
    req = Request(API + action, body, headers={
        "Authorization": "Bearer " + key, "Content-Type": "application/json"})
    try:
        with urlopen(req, timeout=90) as response:
            return json.load(response)
    except HTTPError as exc:
        try:
            data = json.loads(exc.read(65536))
        except (ValueError, UnicodeError):
            data = {}
        if isinstance(data, dict):
            error = data.get("error", data)
            if isinstance(error, dict):
                detail = " ".join(str(error.get(k, "")) for k in
                                  ("code", "type", "param", "message", "msg"))
                detail = detail.replace(key, "[redacted]")
                detail = re.sub(r'https?://\S+|[A-Za-z0-9+/=_-]{32,}', '[redacted]', detail)
                print(action, " ".join(detail.split())[:400], file=sys.stderr)
        raise


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--submit", action="store_true", help="allow one paid submission")
    mode.add_argument("--resume", metavar="JOB_ID", help="recover an existing job")
    mode.add_argument("--setup-key", action="store_true", help="save once in macOS Keychain")
    mode.add_argument("--check-key", action="store_true", help="check local access only")
    mode.add_argument("--check-api", action="store_true", help="query the existing sedan job without submitting")
    parser.add_argument("--asset", default="sedan", help="PNG basename in review/hy3d")
    parser.add_argument("--faces", type=int, default=50000)
    args = parser.parse_args()
    if args.setup_key:
        if sys.platform != "darwin" or not sys.stdin.isatty():
            sys.exit("Run --setup-key in a Mac terminal.")
        print("Save Tencent TokenHub API key in macOS Keychain. No API request.", flush=True)
        subprocess.run(["/usr/bin/security", "add-generic-password",
                        *KEYCHAIN, "-U", "-w"], check=True)
        return
    if args.check_key:
        credential()
        print("Local credential available. No API request.")
        return
    if args.check_api:
        job = (ROOT / "job.id").read_text().strip()
        if not job:
            sys.exit("No existing sedan job to query.")
        result = request("query", credential(), {"id": job})
        if result.get("status") not in ("completed", "queued", "in_progress", "failed"):
            sys.exit("Could not verify the existing job.")
        print("TokenHub query OK:", result["status"])
        return
    if not re.fullmatch(r"[A-Za-z0-9_-]+", args.asset) or not 1000 <= args.faces <= 2000000:
        parser.error("Invalid asset name or face count")
    if args.asset.startswith("ref_") or args.submit:
        parser.error("Single-view submission retired. Use street_multiview.py.")
    name = args.asset + ("" if args.faces == 50000 else f"-{args.faces}")
    target = ROOT / (name + ".glb")
    state = ROOT / ("job.id" if name == "sedan" else name + ".job.id")
    if target.exists():
        print(target)
        return
    image = base64.b64encode((ROOT / (args.asset + ".png")).read_bytes()).decode()
    if len(image) > 6 * 1024 * 1024:
        sys.exit("Image exceeds Base64 limit")
    job = state.read_text().strip() if state.exists() else ""
    if args.resume:
        if job and job != args.resume:
            sys.exit("A different job already exists.")
        job = args.resume
    if not job and state.exists():
        sys.exit("Submission uncertain. Check TokenHub and use --resume JOB_ID.")
    if not job and not args.submit:
        print(MODEL, name, f"4K PBR, {args.faces} target faces. Dry run. Use --submit for one job.")
        return
    key = credential()
    if not job:
        # Reserve before sending: never retry an ambiguous paid request.
        state.touch(exist_ok=False)
        try:
            # Normal, 4k and unbaked lighting are Flash defaults.
            result = request("submit", key, dict(image_base64=image,
                enable_pbr=True, face_count=args.faces))
        except HTTPError as exc:
            if exc.code in (400, 401, 403, 413, 429):
                state.unlink()
            raise
        job = result.get("id")
        if not job:
            sys.exit("No job ID returned. Check TokenHub before retrying.")
        print("Job", job, flush=True)
        state.write_text(job)
    for _ in range(120):
        result = request("query", key, {"id": job})
        status = result.get("status")
        print(status, flush=True)
        if status == "completed":
            break
        if status not in ("queued", "in_progress"):
            sys.exit("Check job status in TokenHub.")
        time.sleep(5)
    else:
        sys.exit("Still pending. Run again to resume.")
    print("Credits:", result.get("result_credit_consumed"))
    url = next((v["url"] for v in result["data"] if v["type"].lower() == "glb"), "")
    if not url.startswith("https://"):
        sys.exit("No HTTPS GLB found")
    tmp = target.with_suffix(".part")
    with urlopen(url, timeout=120) as response, tmp.open("wb") as out:
        shutil.copyfileobj(response, out)
    with tmp.open("rb") as f:
        if f.read(8) != b"glTF\x02\x00\x00\x00" or int.from_bytes(f.read(4), "little") != tmp.stat().st_size:
            sys.exit("Invalid GLB. Run again to resume.")
    tmp.replace(target)
    print(target)


if __name__ == "__main__":
    try:
        main()
    except HTTPError as e:
        sys.exit("HTTP %s. Check TokenHub console." % e.code)
    except (URLError, TimeoutError):
        sys.exit("Network error. Check existing job before retrying.")
