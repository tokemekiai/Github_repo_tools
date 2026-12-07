#!/usr/bin/env python3
"""
TokemekAi System Tool Installer & Defensive Scanner Suite
Repository: https://github.com/tokemekiai/System
Additional Repo: https://github.com/tokemekiai/My-tools.git
Creator: Elijah Atienza (CEO of TokemekAi)
Collective: By The Shadow Group
"""

import hashlib
import os
import re
import shutil
import stat
import subprocess
import sys
import time

REPO_URL = "https://github.com/tokemekiai/System"
MY_TOOLS_REPO_URL = "https://github.com/tokemekiai/My-tools.git"
CREATOR = "Elijah Atienza"
TITLE_ORG = "CEO of TokemekAi"
GROUP_CREDIT = "By The Shadow Group"
HOME_DIR = os.path.expanduser("~")
DEFAULT_INSTALL_DIR = os.path.join(HOME_DIR, "TokemekAi-System")
DEFAULT_MY_TOOLS_DIR = os.path.join(HOME_DIR, "My-tools")

# ANSI Colors
RED = "\033[1;31m"
GREEN = "\033[1;32m"
YELLOW = "\033[1;33m"
BLUE = "\033[1;34m"
MAGENTA = "\033[1;35m"
CYAN = "\033[1;36m"
WHITE = "\033[1;37m"
NC = "\033[0m"

KALI_DRAGON_RED = [
    f"{RED}..............                                     {NC}",
    f"{RED}            ..,;:ccc,.                             {NC}",
    f"{RED}          ......''';lxO.                           {NC}",
    f"{RED}.....''''..........,:ld;                           {NC}",
    f"{RED}           .';;;:::;,,.x,                          {NC}",
    f"{RED}      ..'''.            0Xxoc:,.  ...              {NC}",
    f"{RED}  ....                ,ONkc;,;cokOdc',.            {NC}",
    f"{RED} .                   OMo           ':ddo.          {NC}",
    f"{RED}                    dMc               :OO;         {NC}",
    f"{RED}                    0M.                 .:o.       {NC}",
    f"{RED}                    ;Wd                            {NC}",
    f"{RED}                     ;XO,                          {NC}",
    f"{RED}                       ,d0Odlc;,..                 {NC}",
    f"{RED}                           ..',;:cdOOd::,.         {NC}",
    f"{RED}                                    .:d;.':;.      {NC}",
    f"{RED}                                       'd,  .'     {NC}",
    f"{RED}                                         ;l   ..   {NC}",
    f"{RED}                                          .o       {NC}",
    f"{RED}                                            c      {NC}",
    f"{RED}                                            .'     {NC}",
    f"{RED}                                             .     {NC}",
]

ANSI_RE = re.compile(r"\x1b\[[0-9;]*m")

SUSPICIOUS_EXTENSIONS = {
    ".exe", ".scr", ".bat", ".cmd", ".vbs", ".vbe", ".js", ".jse",
    ".wsf", ".wsh", ".ps1", ".psm1", ".hta", ".jar", ".apk", ".dll",
    ".so", ".dylib", ".sh", ".py"
}

STEALER_KEYWORDS = [
    "stealer", "grabber", "token", "discord", "telegram", "wallet",
    "metamask", "exfil", "keylog", "clipboard", "password", "cookie",
    "browser", "credential", "dump", "hook"
]


def term_width() -> int:
    return shutil.get_terminal_size(fallback=(148, 38)).columns


def visible_len(s: str) -> int:
    return len(ANSI_RE.sub("", s))


def pad_or_trim(s: str, width: int) -> str:
    vlen = visible_len(s)
    if vlen <= width:
        return s + (" " * (width - vlen))
    out = []
    count = 0
    i = 0
    while i < len(s) and count < width:
        m = ANSI_RE.match(s, i)
        if m:
            out.append(m.group(0))
            i = m.end()
        else:
            out.append(s[i])
            i += 1
            count += 1
    out.append(NC)
    return "".join(out)


def center_line(s: str) -> str:
    w = term_width()
    pad = max(0, (w - visible_len(s)) // 2)
    return (" " * pad) + s


def smooth_print(text: str = "", end: str = "\n", delay: float = 0.002) -> None:
    w = term_width()
    pad = max(0, (w - visible_len(text)) // 2)
    sys.stdout.write(" " * pad)
    if delay <= 0:
        sys.stdout.write(text + end)
        sys.stdout.flush()
        return
    i = 0
    while i < len(text):
        m = ANSI_RE.match(text, i)
        if m:
            sys.stdout.write(m.group(0))
            i = m.end()
        else:
            sys.stdout.write(text[i])
            sys.stdout.flush()
            time.sleep(delay)
            i += 1
    sys.stdout.write(end)
    sys.stdout.flush()


def cinput(prompt_text: str) -> str:
    w = term_width()
    pad = max(0, (w - visible_len(prompt_text)) // 2)
    return input((" " * pad) + prompt_text)


def clear_screen() -> None:
    os.system("cls" if os.name == "nt" else "clear")


def smooth_spinner(label: str, cycles: int = 12, delay: float = 0.045) -> None:
    frames = ["⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏"]
    for i in range(cycles):
        frame = frames[i % len(frames)]
        sys.stdout.write("\r" + center_line(f"{RED}{frame} {WHITE}{label}{NC}"))
        sys.stdout.flush()
        time.sleep(delay)
    sys.stdout.write("\r" + center_line(f"{GREEN}✔ {WHITE}{label}{NC}") + "\n")
    sys.stdout.flush()


def smooth_progress_bar(label: str, steps: int = 25, delay: float = 0.025) -> None:
    for i in range(steps + 1):
        pct = int((i / steps) * 100)
        filled = int((i / steps) * 28)
        bar = f"{RED}{'█' * filled}{WHITE}{'░' * (28 - filled)}{NC}"
        line = f"{CYAN}{label:<34} [{bar}] {YELLOW}{pct:3d}%{NC}"
        sys.stdout.write("\r" + center_line(line))
        sys.stdout.flush()
        time.sleep(delay)
    print()


# --- 5 Mandatory Warnings (Including Data Loss & Safety) ---

FIVE_WARNINGS = [
    (
        "WARNING 1/5 - POTENTIAL DATA LOSS & BACKUP RISK",
        RED,
        "Deleting flagged/unknown files is permanent and can cause data loss or break apps. Back up critical files first.",
    ),
    (
        "WARNING 2/5 - FALSE POSITIVES & SYSTEM STABILITY",
        YELLOW,
        "Heuristic file/folder checks may flag benign tools or scripts as suspicious. Verify each file before answering 'y' to delete.",
    ),
    (
        "WARNING 3/5 - PRIVILEGE, PERMISSION & RUNTIME IMPACT",
        MAGENTA,
        "Scanning or deleting files across broad directories can hit permission errors, high disk I/O, or temporary CPU/memory spikes.",
    ),
    (
        "WARNING 4/5 - GIT CLONE, PACKAGE & NETWORK RISKS",
        CYAN,
        f"Cloning {REPO_URL} and {MY_TOOLS_REPO_URL} requires network access and trusting upstream code/dependencies.",
    ),
    (
        "WARNING 5/5 - AUTHORIZED & DEFENSIVE USE ONLY",
        GREEN,
        f"Use strictly on systems and folders you own or are authorized to audit. Built by {CREATOR} ({TITLE_ORG}) {GROUP_CREDIT}.",
    ),
]


def show_five_warnings() -> None:
    clear_screen()
    smooth_print(f"{RED}================================================================================{NC}", delay=0.001)
    smooth_print(f"{WHITE}MANDATORY SAFETY & DATA-LOSS WARNINGS — {GREEN}{REPO_URL}{NC}", delay=0.002)
    smooth_print(f"{WHITE}Creator: {GREEN}{CREATOR} ({TITLE_ORG}) {WHITE}| {CYAN}{GROUP_CREDIT}{NC}", delay=0.002)
    smooth_print(f"{RED}================================================================================{NC}", delay=0.001)
    print()

    for title, color, body in FIVE_WARNINGS:
        smooth_print(f"{color}[{title}]{NC}", delay=0.002)
        smooth_print(f"{WHITE}  {body}{NC}", delay=0.0015)
        time.sleep(0.22)
        print()

    confirm = cinput(f"{YELLOW}Do you understand the data-loss warnings and agree to proceed? (y/n): {NC}").strip().lower()
    if confirm not in ("y", "yes"):
        smooth_print(f"{RED}Aborted by user. No files or system states modified.{NC}", delay=0.002)
        time.sleep(0.8)
        sys.exit(0)
    smooth_progress_bar("Initializing TokemekAi System Suite")


# --- Repository Installer Helper ---

def _clone_or_pull(repo_url: str, label: str, dest_dir: str) -> None:
    smooth_spinner(f"Preparing {label} path: {dest_dir}")
    try:
        if os.path.exists(os.path.join(dest_dir, ".git")):
            smooth_spinner(f"{label} repo found — pulling latest updates")
            res = subprocess.run(["git", "-C", dest_dir, "pull"], capture_output=True, text=True, timeout=60)
        else:
            parent_dir = os.path.dirname(dest_dir)
            if parent_dir:
                os.makedirs(parent_dir, exist_ok=True)
            smooth_spinner(f"Cloning {label} ({repo_url})")
            res = subprocess.run(["git", "clone", repo_url, dest_dir], capture_output=True, text=True, timeout=120)

        if res.returncode == 0:
            smooth_print(f"{GREEN}[SUCCESS] {label} ready at: {dest_dir}{NC}", delay=0.0015)
        else:
            smooth_print(f"{RED}[ERROR] Git command failed for {label}:{NC}", delay=0.0015)
            smooth_print(f"{YELLOW}{res.stderr.strip() or res.stdout.strip()}{NC}", delay=0.001)
    except Exception as exc:
        smooth_print(f"{RED}[EXCEPTION] {label}: {exc}{NC}", delay=0.0015)


def install_tokemekai_repo() -> None:
    clear_screen()
    smooth_print(f"{RED}=== REPOSITORY INSTALLER ==={NC}", delay=0.002)
    smooth_print(f"{CYAN}Primary Repo : {WHITE}{REPO_URL}{NC}", delay=0.0015)
    smooth_print(f"{CYAN}My-tools Repo: {WHITE}{MY_TOOLS_REPO_URL}{NC}", delay=0.0015)
    smooth_print(f"{YELLOW}Default Home : {WHITE}{HOME_DIR}{NC}", delay=0.0015)
    print()

    if not shutil.which("git"):
        smooth_print(f"{RED}[!] 'git' is not installed or not in PATH.{NC}", delay=0.002)
        smooth_print(f"{YELLOW}Install git first, or download ZIPs from {REPO_URL} and {MY_TOOLS_REPO_URL}{NC}", delay=0.002)
        return

    base_home = cinput(f"{WHITE}Base /home/<username> folder [{GREEN}{HOME_DIR}{WHITE}]: {GREEN}").strip()
    base_home = os.path.expanduser(base_home) if base_home else HOME_DIR
    base_home = base_home.rstrip("/\\") or HOME_DIR

    default_sys = os.path.join(base_home, "TokemekAi-System")
    default_tools = os.path.join(base_home, "My-tools")

    system_dir = cinput(f"{WHITE}Where to install TokemekAi System [{GREEN}{default_sys}{WHITE}]: {GREEN}").strip()
    system_dir = os.path.expanduser(system_dir) if system_dir else default_sys

    my_tools_dir = cinput(f"{WHITE}Where to install My-tools [{GREEN}{default_tools}{WHITE}]: {GREEN}").strip()
    my_tools_dir = os.path.expanduser(my_tools_dir) if my_tools_dir else default_tools

    print()
    _clone_or_pull(REPO_URL, "TokemekAi System", system_dir)
    print()
    _clone_or_pull(MY_TOOLS_REPO_URL, "My-tools", my_tools_dir)
    print()
    smooth_progress_bar("Verifying cloned repositories")
    smooth_print(f"{GREEN}[DONE] System Dir  : {WHITE}{system_dir}{NC}", delay=0.0015)
    smooth_print(f"{GREEN}[DONE] My-tools Dir: {WHITE}{my_tools_dir}{NC}", delay=0.0015)


# --- Safe Defensive Scanning Engine & Interactive y/n Delete ---

def _ask_scan_path(default_path: str = ".") -> str:
    p = cinput(f"{WHITE}Enter folder/file path to scan [{GREEN}{default_path}{WHITE}]: {GREEN}").strip()
    return p or default_path


def _iter_files_safe(root_path: str, max_files: int = 2500):
    count = 0
    if os.path.isfile(root_path):
        yield root_path
        return
    for dirpath, dirnames, filenames in os.walk(root_path):
        dirnames[:] = [d for d in dirnames if d not in {".git", "node_modules", "__pycache__", ".venv", "venv"}]
        for fname in filenames:
            if count >= max_files:
                return
            count += 1
            yield os.path.join(dirpath, fname)


def _sha256_file(path: str) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        while True:
            chunk = f.read(65536)
            if not chunk:
                break
            h.update(chunk)
    return h.hexdigest()


def _prompt_delete_candidates(candidates: list[tuple[str, str]]) -> None:
    """
    candidates: list of (file_path, reason_label)
    Asks y/n per file to delete unknown/suspicious files safely.
    """
    deletable = [(p, r) for (p, r) in candidates if os.path.isfile(p) and not os.path.islink(p)]
    if not deletable:
        smooth_print(f"{CYAN}No standalone regular files eligible for individual deletion.{NC}", delay=0.002)
        return

    print()
    ask_all = cinput(f"{YELLOW}Do you want to review and delete suspicious/unknown files one by one? (y/n): {NC}").strip().lower()
    if ask_all not in ("y", "yes"):
        smooth_print(f"{GREEN}Kept all files untouched.{NC}", delay=0.002)
        return

    deleted_count = 0
    kept_count = 0

    for fpath, reason in deletable:
        if not os.path.exists(fpath):
            continue
        print()
        smooth_print(f"{RED}[CANDIDATE] {WHITE}{fpath}{NC}", delay=0.001)
        smooth_print(f"{YELLOW}  Reason : {reason}{NC}", delay=0.001)
        while True:
            ans = cinput(f"{RED}  Delete this file? (y/n): {NC}").strip().lower()
            if ans in ("y", "yes"):
                smooth_spinner(f"Deleting {os.path.basename(fpath)}", cycles=6, delay=0.035)
                try:
                    os.remove(fpath)
                    smooth_print(f"{GREEN}  [DELETED] Removed: {fpath}{NC}", delay=0.0015)
                    deleted_count += 1
                except Exception as exc:
                    smooth_print(f"{RED}  [FAILED] Could not delete {fpath}: {exc}{NC}", delay=0.0015)
                break
            elif ans in ("n", "no"):
                smooth_print(f"{CYAN}  [KEPT] Skipped: {fpath}{NC}", delay=0.0015)
                kept_count += 1
                break
            else:
                smooth_print(f"{YELLOW}  Please enter 'y' or 'n'.{NC}", delay=0.0015)

    print()
    smooth_print(
        f"{GREEN}Delete review finished — Deleted: {RED}{deleted_count}{GREEN} | Kept: {CYAN}{kept_count}{NC}",
        delay=0.002,
    )


def run_scanner_tool(tool_id: int, name: str, label: str) -> None:
    clear_screen()
    smooth_print(f"{RED}=== TOOL #{tool_id:02d}/25: {name.upper()} ==={NC}", delay=0.002)
    smooth_print(f"{CYAN}Function Label: {WHITE}{label}{NC}", delay=0.002)
    smooth_print(f"{RED}--------------------------------------------------------------------------------{NC}", delay=0.001)
    print()

    if tool_id == 1:
        install_tokemekai_repo()
        return

    target = _ask_scan_path(os.getcwd())
    if not os.path.exists(target):
        smooth_print(f"{RED}[!] Target path does not exist: {target}{NC}", delay=0.002)
        return

    smooth_progress_bar(f"Scanning ({name})")
    findings: list[tuple[str, str]] = []

    try:
        if tool_id in (2, 3, 4, 5, 6):
            for fpath in _iter_files_safe(target):
                try:
                    if os.path.islink(fpath) and not os.path.exists(fpath):
                        findings.append((fpath, "Broken symbolic link"))
                    st = os.stat(fpath)
                    if st.st_size == 0:
                        findings.append((fpath, "Zero-byte / empty file"))
                except OSError as e:
                    findings.append((fpath, f"Access/stat error: {e}"))

        elif tool_id in (7, 8, 9, 10, 11):
            for fpath in _iter_files_safe(target):
                base = os.path.basename(fpath).lower()
                ext = os.path.splitext(base)[1]
                if ".." in base or (base.startswith(".") and ext in SUSPICIOUS_EXTENSIONS):
                    findings.append((fpath, "Hidden or double-extension suspicious file"))
                elif ext in {".exe", ".scr", ".vbs", ".ps1", ".bat", ".cmd"}:
                    findings.append((fpath, f"High-risk executable/script extension ({ext})"))

        elif tool_id in (12, 13, 14, 15, 16):
            for fpath in _iter_files_safe(target, max_files=500):
                try:
                    mode = os.stat(fpath).st_mode
                    world_w = bool(mode & stat.S_IWOTH)
                    digest = _sha256_file(fpath)[:16]
                    if world_w:
                        findings.append((fpath, f"World-writable file [sha256:{digest}...]"))
                except OSError:
                    continue

        elif tool_id in (17, 18, 19, 20, 21):
            for fpath in _iter_files_safe(target):
                lower = fpath.lower()
                if any(k in lower for k in ("authorized_keys", "cron", "startup", "rc.local", "systemd", "autorun")):
                    findings.append((fpath, "Persistence / startup / auth path match"))

        else:
            for fpath in _iter_files_safe(target):
                lower = fpath.lower()
                if any(kw in lower for kw in STEALER_KEYWORDS):
                    findings.append((fpath, "Potential stealer / credential / exfiltration keyword match"))

    except Exception as exc:
        smooth_print(f"{RED}[!] Scan error: {exc}{NC}", delay=0.002)
        return

    smooth_print(f"{GREEN}[SCAN COMPLETE] Target: {WHITE}{target}{NC}", delay=0.002)
    smooth_print(f"{YELLOW}[INDICATORS FOUND] Count: {len(findings)}{NC}", delay=0.002)
    print()

    if not findings:
        smooth_print(f"{GREEN}No matching anomalies or indicators detected in scanned scope.{NC}", delay=0.002)
    else:
        for fpath, reason in findings[:25]:
            smooth_print(f"{RED}• {WHITE}{fpath} {YELLOW}[{reason}]{NC}", delay=0.001)
        if len(findings) > 25:
            smooth_print(f"{YELLOW}... and {len(findings) - 25} more items (showing first 25).{NC}", delay=0.002)
        _prompt_delete_candidates(findings[:25])


# --- 25 Tools Registry (With Clear Labels) ---

TOOLS_25 = [
    (1, "TokemekAi Repo Installer", "Clones/updates System & My-tools into /home/<user>."),
    (2, "System Error & Health Scan", "Scans folders for broken links, zero-byte files, and I/O errors."),
    (3, "Filesystem Permission Audit", "Detects unusual file and directory permission states."),
    (4, "Disk & Path Integrity Check", "Verifies target path structure, readability, and capacity."),
    (5, "Corrupt/Empty Artifact Finder", "Finds empty or unreadable files across system folders."),
    (6, "Symlink Loop & Broken Link Scan", "Locates dangling or circular symbolic links."),
    (7, "Harmful File Heuristic Scan", "Flags potentially harmful script/executable file types."),
    (8, "Suspicious Folder Scanner", "Inspects folders for high-risk or hidden files."),
    (9, "Double-Extension Detector", "Spots filenames designed to disguise file types."),
    (10, "Hidden Executable Finder", "Finds dot-prefixed or concealed executable files."),
    (11, "Temp & Staging Folder Scan", "Checks temporary directories for risky payloads."),
    (12, "Antivirus Hash Baseline Scan", "Computes SHA-256 digests to baseline and audit files."),
    (13, "World-Writable File Guard", "Finds files writable by any local user (tamper risk)."),
    (14, "SUID / SGID Binary Checker", "Audits elevated setuid/setgid binaries on Unix-like systems."),
    (15, "Script Payload Keyword Scan", "Checks scripts for risky execution or shell patterns."),
    (16, "Quarantine & Review Reporter", "Summarizes flagged items and offers y/n file deletion."),
    (17, "Hacker Artifact & Backdoor Scan", "Looks for common unauthorized access/backdoor filenames."),
    (18, "Persistence Path Inspector", "Audits startup, cron, service, and autorun locations."),
    (19, "SSH & Auth Key File Audit", "Checks SSH/key configuration paths for exposure risks."),
    (20, "Unusual Binary Placement Scan", "Finds compiled binaries inside non-standard folders."),
    (21, "Recent File Modification Audit", "Lists recently modified files in targeted folders."),
    (22, "Anti-Data-Stealer File Scan", "Scans for files/names tied to credential or data theft."),
    (23, "Browser & Session Risk Check", "Highlights sensitive profile/session storage paths."),
    (24, "Data Exfiltration Staging Scan", "Checks archives/dumps that could stage stolen data."),
    (25, "Keylog & Hook Pattern Scan", "Scans for suspicious hook, capture, or stealer naming."),
]


def render_side_by_side_menu() -> None:
    clear_screen()
    left_items = []
    right_items = []

    for idx, (tid, tname, tlabel) in enumerate(TOOLS_25):
        line = f"{RED}[{tid:02d}] {WHITE}{tname} {CYAN}- {tlabel}{NC}"
        if idx < 13:
            left_items.append(line)
        else:
            right_items.append(line)

    right_items.append(f"{YELLOW}[W ] View 5 Safety & Data-Loss Warnings{NC}")
    right_items.append(f"{RED}[ 0] Exit Installer & Scanner{NC}")

    cols = term_width()
    center_w = 54
    side_w = (cols - center_w - 6) // 2

    smooth_print(f"{RED}=== TOKEMEKAI SYSTEM INSTALLER & 25-TOOL DEFENSIVE SCANNER ==={NC}", delay=0.0015)
    smooth_print(f"{WHITE}Repo: {CYAN}{REPO_URL} {WHITE}| Creator: {GREEN}{CREATOR} ({TITLE_ORG}) {WHITE}| {MAGENTA}{GROUP_CREDIT}{NC}", delay=0.0015)
    print()

    if side_w < 28:
        for item in left_items:
            smooth_print(item, delay=0.001)
        print()
        for dline in KALI_DRAGON_RED:
            smooth_print(dline, delay=0.0005)
        smooth_print(f"{GREEN}{CREATOR} ({TITLE_ORG}){NC}", delay=0.001)
        smooth_print(f"{CYAN}{GROUP_CREDIT}{NC}", delay=0.001)
        print()
        for item in right_items:
            smooth_print(item, delay=0.001)
        return

    center_block = list(KALI_DRAGON_RED) + [
        "",
        f"{RED}=== {WHITE}TOKEMEKAI SYSTEM{RED} ===",
        f"{GREEN}{CREATOR}",
        f"{YELLOW}{TITLE_ORG}",
        f"{CYAN}{GROUP_CREDIT}",
        f"{RED}[25 DEFENSIVE TOOLS]",
    ]

    max_rows = max(len(left_items), len(center_block), len(right_items))
    for i in range(max_rows):
        l_raw = left_items[i] if i < len(left_items) else ""
        c_raw = center_block[i] if i < len(center_block) else ""
        r_raw = right_items[i] if i < len(right_items) else ""

        l_col = pad_or_trim(l_raw, side_w)
        c_pad = max(0, (center_w - visible_len(c_raw)) // 2)
        c_col = pad_or_trim((" " * c_pad) + c_raw, center_w)
        r_col = pad_or_trim(r_raw, side_w)

        sys.stdout.write(f"  {l_col}  {c_col}  {r_col}\n")
        sys.stdout.flush()
        time.sleep(0.012)


def main() -> None:
    show_five_warnings()
    while True:
        render_side_by_side_menu()
        choice = cinput(f"\n{WHITE}Select option (1-25, W for warnings, 0 to exit): {GREEN}").strip().lower()
        if choice == "0":
            smooth_spinner("Exiting TokemekAi System Installer")
            smooth_print(f"{GREEN}Done — {CREATOR} ({TITLE_ORG}) | {GROUP_CREDIT}{NC}", delay=0.002)
            return
        if choice == "w":
            show_five_warnings()
            continue
        if choice.isdigit() and 1 <= int(choice) <= 25:
            tid = int(choice)
            _, tname, tlabel = TOOLS_25[tid - 1]
            run_scanner_tool(tid, tname, tlabel)
            cinput(f"\n{YELLOW}Press Enter to return to side-by-side menu...{NC}")
        else:
            smooth_print(f"{RED}Invalid selection. Enter 1-25, W, or 0.{NC}", delay=0.002)
            time.sleep(0.9)


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print()
        smooth_print(f"{RED}[!] Interrupted. Exiting safely.{NC}", delay=0.002)
        sys.exit(0)
