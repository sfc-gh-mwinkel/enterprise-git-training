#!/usr/bin/env python3
"""
Git Training Interactive Runner
Cross-platform wrapper for running module setup and solution scripts.

Usage:
    python run.py                      Interactive menu
    python run.py setup <n>            Set up module or scenario N
    python run.py solution <n>         Run solution for module or scenario N
    python run.py reset                Full sandbox wipe and re-init
    python run.py status               Show sandbox status
    python run.py quickstart <n>       Reset + setup module N in one step
"""
import os
import platform
import shutil
import subprocess
import sys
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent
SANDBOX = Path.home() / "git-training-sandbox"
SCRIPTS_DIR = PROJECT_ROOT / "scripts"
MODULES_DIR = PROJECT_ROOT / "modules"
SCENARIOS_DIR = PROJECT_ROOT / "scenarios"

MODULES = {
    1: "Foundations — commits, staging, history",
    2: "Branching — create, push, merge, clean up",
    3: "Merging — three-way, conflict resolution, squash",
    4: "Rebasing — interactive rebase, clean history",
    5: "Cherry-picking — backport commits, resolve conflicts",
    6: "Reverting and Recovery — revert, reflog, reset",
    7: "Enterprise Branch Strategies — GitFlow, hotfixes",
    8: "Advanced Practices — bisect, tags, stash",
}

SCENARIOS = {
    1: "Hotfix in Production",
    2: "Release Branch Management",
    3: "Untangling Messy History",
    4: "Backport Cherry-Pick",
    5: "Recovering from Disasters",
    6: "Stash: Interrupted Workflow",
    7: "Pull Request Workflow",
}

MODULE_SANDBOX = {
    1: "ex01",
    2: "sandbox-workspace",
    3: "ex03",
    4: "ex04",
    5: "ex05",
    6: "ex06",
    7: "ex07",
    8: "ex08",
}

SCENARIO_SANDBOX = {i: f"scenario{i:02d}" for i in range(1, 8)}


def _module_dir(n: int):
    pattern = f"{n:02d}-*"
    matches = sorted(MODULES_DIR.glob(pattern))
    return matches[0] if matches else None


def _scenario_dir(n: int):
    pattern = f"{n:02d}-*"
    matches = sorted(SCENARIOS_DIR.glob(pattern))
    return matches[0] if matches else None


def _setup_script(n: int, is_scenario: bool):
    d = _scenario_dir(n) if is_scenario else _module_dir(n)
    if not d:
        return None
    script = d / ("setup.sh" if is_scenario else "exercises/setup.sh")
    return script if script.exists() else None


def _solution_script(n: int, is_scenario: bool):
    d = _scenario_dir(n) if is_scenario else _module_dir(n)
    if not d:
        return None
    script = d / ("solution.sh" if is_scenario else "exercises/solution.sh")
    return script if script.exists() else None


def _readme(n: int, is_scenario: bool):
    d = _scenario_dir(n) if is_scenario else _module_dir(n)
    if not d:
        return None
    readme = d / ("README.md" if is_scenario else "exercises/README.md")
    return readme if readme.exists() else None


def _run_bash(script: Path) -> int:
    result = subprocess.run(["bash", str(script)])
    return result.returncode


def _commit_count(repo: Path) -> int:
    try:
        r = subprocess.run(
            ["git", "-C", str(repo), "log", "--oneline"],
            capture_output=True, text=True
        )
        return len(r.stdout.strip().splitlines()) if r.returncode == 0 else 0
    except Exception:
        return 0


# ---------------------------------------------------------------------------
# Colour helpers
# ---------------------------------------------------------------------------

def _supports_color():
    if os.environ.get("NO_COLOR"):
        return False
    return hasattr(sys.stdout, "isatty") and sys.stdout.isatty()


_COLOR = _supports_color()


def _c(code, text):
    return f"\033[{code}m{text}\033[0m" if _COLOR else text


def green(t):  return _c("32", t)
def red(t):    return _c("31", t)
def yellow(t): return _c("33", t)
def cyan(t):   return _c("36", t)
def bold(t):   return _c("1",  t)
def dim(t):    return _c("2",  t)


# ---------------------------------------------------------------------------
# Input helpers
# ---------------------------------------------------------------------------

def ask(prompt, valid=None):
    while True:
        try:
            val = input(prompt).strip()
        except (KeyboardInterrupt, EOFError):
            print()
            sys.exit(0)
        if valid is None or val in valid:
            return val
        print(red(f"  Invalid choice: {val!r}"))


def confirm(prompt):
    return ask(f"{prompt} [y/n] ", {"y", "n", "Y", "N"}).lower() == "y"


def pause():
    ask(dim("\nPress Enter to return to menu..."), valid=None)


# ---------------------------------------------------------------------------
# Sandbox status
# ---------------------------------------------------------------------------

def show_status():
    print(bold("\n  Sandbox Status"))
    print("  " + "=" * 50)
    print(f"  Sandbox root : {SANDBOX}")
    exists = SANDBOX.exists()
    print(f"  Exists       : {green('yes') if exists else red('no')}")
    print()

    if not exists:
        print(dim("  Run 'setup 2' or 'reset' to initialise the sandbox."))
        print()
        return

    print(bold("  Modules"))
    for n, title in MODULES.items():
        subdir = MODULE_SANDBOX[n]
        path = SANDBOX / subdir
        if path.exists():
            count = _commit_count(path)
            indicator = green(f"ready  ({count} commits)")
        else:
            indicator = dim("not set up")
        label = f"M{n:02d}"
        print(f"    {cyan(label)}  {title[:45]:<45}  {indicator}")

    print()
    print(bold("  Scenarios"))
    for n, title in SCENARIOS.items():
        subdir = SCENARIO_SANDBOX[n]
        path = SANDBOX / subdir
        if path.exists():
            count = _commit_count(path)
            indicator = green(f"ready  ({count} commits)")
        else:
            indicator = dim("not set up")
        label = f"S{n:02d}"
        print(f"    {cyan(label)}  {title:<45}  {indicator}")

    print()


# ---------------------------------------------------------------------------
# Ensure shared sandbox workspace (needed for Module 02)
# ---------------------------------------------------------------------------

def _ensure_shared_sandbox():
    workspace = SANDBOX / "sandbox-workspace"
    if workspace.exists():
        return True
    print(yellow("  Shared sandbox not found — running init-training.sh..."), flush=True)
    rc = subprocess.run(["bash", str(SCRIPTS_DIR / "init-training.sh")]).returncode
    return rc == 0


# ---------------------------------------------------------------------------
# Setup
# ---------------------------------------------------------------------------

def setup(n: int, is_scenario: bool):
    kind = "Scenario" if is_scenario else "Module"
    title = (SCENARIOS if is_scenario else MODULES).get(n)
    if not title:
        print(red(f"  Unknown {kind}: {n}"), flush=True)
        return False

    script = _setup_script(n, is_scenario)
    if not script:
        print(red(f"  No setup script found for {kind} {n:02d}."), flush=True)
        return False

    if not is_scenario and n == 2:
        if not _ensure_shared_sandbox():
            print(red("  Failed to initialise shared sandbox."), flush=True)
            return False

    print(bold(f"\n  Setting up {kind} {n:02d}: {title}\n"), flush=True)
    rc = _run_bash(script)
    if rc == 0:
        readme = _readme(n, is_scenario)
        print(green("\n  Setup complete!"), flush=True)
        if readme:
            print(dim(f"  Exercise README: {readme}"), flush=True)
        return True
    else:
        print(red(f"\n  Setup exited with code {rc}."), flush=True)
        return False


# ---------------------------------------------------------------------------
# Solution
# ---------------------------------------------------------------------------

def solution(n: int, is_scenario: bool):
    kind = "Scenario" if is_scenario else "Module"
    title = (SCENARIOS if is_scenario else MODULES).get(n)
    if not title:
        print(red(f"  Unknown {kind}: {n}"), flush=True)
        return False

    script = _solution_script(n, is_scenario)
    if not script:
        print(red(f"  No solution script found for {kind} {n:02d}."), flush=True)
        return False

    subdir = (SCENARIO_SANDBOX if is_scenario else MODULE_SANDBOX).get(n)
    sandbox_path = SANDBOX / subdir if subdir else None
    if sandbox_path and not sandbox_path.exists():
        print(yellow(f"  Sandbox for {kind} {n:02d} not found."), flush=True)
        if confirm("  Run setup first?"):
            if not setup(n, is_scenario):
                return False
        else:
            return False

    print(bold(f"\n  Running solution for {kind} {n:02d}: {title}\n"), flush=True)
    rc = _run_bash(script)
    if rc == 0:
        print(green("\n  Solution complete!"), flush=True)
        return True
    else:
        print(red(f"\n  Solution exited with code {rc}."), flush=True)
        return False


# ---------------------------------------------------------------------------
# Reset
# ---------------------------------------------------------------------------

def reset(full: bool = True, reinit: bool = True, yes: bool = False):
    if SANDBOX.exists():
        show_status()
        if not yes and not confirm(f"  This will delete {SANDBOX} entirely. Proceed?"):
            print(yellow("  Cancelled."))
            return
        print(bold(f"\n  Removing {SANDBOX}..."), flush=True)
        shutil.rmtree(SANDBOX)
        print(green(f"  Removed {SANDBOX}"))
    else:
        print(yellow(f"  Sandbox not found at {SANDBOX} — nothing to remove."))

    do_reinit = reinit and (yes or confirm("\n  Re-initialise the base shared sandbox now?"))
    if do_reinit:
        print()
        rc = subprocess.run(["bash", str(SCRIPTS_DIR / "init-training.sh")]).returncode
        if rc == 0:
            print(green("\n  Base sandbox initialised. Ready for Module 02+."))
        else:
            print(red(f"\n  init-training.sh exited with code {rc}."))
    else:
        print(dim("\n  Run 'python run.py setup 2' to re-initialise the shared sandbox,"))
        print(dim("  or 'python run.py setup <N>' to go straight to any standalone module."))


# ---------------------------------------------------------------------------
# Quick start: reset + setup
# ---------------------------------------------------------------------------

def quickstart(n: int, is_scenario: bool, yes: bool = False):
    kind = "Scenario" if is_scenario else "Module"
    title = (SCENARIOS if is_scenario else MODULES).get(n)
    if not title:
        print(red(f"  Unknown {kind}: {n}"), flush=True)
        return False

    print(bold(f"\n  Quick Start: {kind} {n:02d} — {title}"))
    print(dim("  This will wipe the sandbox and set up fresh.\n"))
    if not yes and not confirm("  Proceed?"):
        print(yellow("  Cancelled."), flush=True)
        return False

    if SANDBOX.exists():
        print(bold(f"\n  Removing {SANDBOX}..."), flush=True)
        shutil.rmtree(SANDBOX)
        print(green("  Removed."), flush=True)

    return setup(n, is_scenario)


# ---------------------------------------------------------------------------
# Pickers
# ---------------------------------------------------------------------------

def _pick_target(action_name: str):
    print(bold(f"\n  {action_name} — Select a module or scenario"))
    print("  " + "-" * 50)
    print(bold("  Modules"))
    for n, title in MODULES.items():
        print(f"    m{n}  {title}")
    print()
    print(bold("  Scenarios"))
    for n, title in SCENARIOS.items():
        print(f"    s{n}  {title}")
    print()
    raw = ask("  Enter choice (m1–m8 / s1–s7 / b to back): ").lower()
    if raw == "b":
        return None, None
    if raw.startswith("m"):
        try:
            n = int(raw[1:])
            if n in MODULES:
                return n, False
        except ValueError:
            pass
    elif raw.startswith("s"):
        try:
            n = int(raw[1:])
            if n in SCENARIOS:
                return n, True
        except ValueError:
            pass
    print(red(f"  Invalid: {raw!r}"))
    return None, None


# ---------------------------------------------------------------------------
# Main menu
# ---------------------------------------------------------------------------

BANNER = r"""
   __ _(_) |_   | |_ _ __ __ _(_)_ __ (_)_ __   __ _
  / _` | | __|  | __| '__/ _` | | '_ \| | '_ \ / _` |
 | (_| | | |_   | |_| | | (_| | | | | | | | | | (_| |
  \__, |_|\__|   \__|_|  \__,_|_|_| |_|_|_| |_|\__, |
  |___/                                          |___/
"""


def main_menu():
    while True:
        print(bold(BANNER))
        print(f"  {dim('Platform:')} {platform.system()} | {dim('Python:')} {sys.version.split()[0]}")
        print(f"  {dim('Sandbox:')}  {SANDBOX}\n")
        print(bold("  What would you like to do?\n"))
        print(f"    {bold('1.')} Setup a module / scenario   {dim('(prepare exercise environment)')}")
        print(f"    {bold('2.')} Run solution                {dim('(check your work or skip ahead)')}")
        print(f"    {bold('3.')} Quick start                 {dim('(reset sandbox + setup in one step)')}")
        print(f"    {bold('4.')} Reset sandbox               {dim('(full wipe — start from zero)')}")
        print(f"    {bold('5.')} Show status                 {dim('(what has been set up)')}")
        print(f"    {bold('q.')} Quit\n")
        choice = ask("  > ", {"1", "2", "3", "4", "5", "q", "Q"})

        if choice in ("q", "Q"):
            print(dim("\n  Goodbye!\n"))
            break
        elif choice == "1":
            n, is_scenario = _pick_target("Setup")
            if n is not None:
                setup(n, is_scenario)
            pause()
        elif choice == "2":
            n, is_scenario = _pick_target("Solution")
            if n is not None:
                solution(n, is_scenario)
            pause()
        elif choice == "3":
            n, is_scenario = _pick_target("Quick Start")
            if n is not None:
                quickstart(n, is_scenario)
            pause()
        elif choice == "4":
            reset()
            pause()
        elif choice == "5":
            show_status()
            pause()


# ---------------------------------------------------------------------------
# CLI entry point
# ---------------------------------------------------------------------------

def _parse_target(arg: str):
    arg = arg.lower()
    if arg.startswith("m"):
        try:
            return int(arg[1:]), False
        except ValueError:
            pass
    elif arg.startswith("s"):
        try:
            return int(arg[1:]), True
        except ValueError:
            pass
    try:
        return int(arg), False
    except ValueError:
        pass
    return None, None


def cli():
    if len(sys.argv) < 2:
        main_menu()
        return

    cmd = sys.argv[1].lower()

    if cmd in ("setup",):
        if len(sys.argv) < 3:
            print(red("Usage: python run.py setup <m1-m8 | s1-s7>"))
            sys.exit(1)
        n, is_scenario = _parse_target(sys.argv[2])
        if n is None:
            print(red(f"Unknown target: {sys.argv[2]}"))
            sys.exit(1)
        if not setup(n, is_scenario):
            sys.exit(1)

    elif cmd == "solution":
        if len(sys.argv) < 3:
            print(red("Usage: python run.py solution <m1-m8 | s1-s7>"))
            sys.exit(1)
        n, is_scenario = _parse_target(sys.argv[2])
        if n is None:
            print(red(f"Unknown target: {sys.argv[2]}"))
            sys.exit(1)
        if not solution(n, is_scenario):
            sys.exit(1)

    elif cmd == "reset":
        reset(yes=False)

    elif cmd == "status":
        show_status()

    elif cmd == "quickstart":
        if len(sys.argv) < 3:
            print(red("Usage: python run.py quickstart <m1-m8 | s1-s7>"))
            sys.exit(1)
        n, is_scenario = _parse_target(sys.argv[2])
        if n is None:
            print(red(f"Unknown target: {sys.argv[2]}"))
            sys.exit(1)
        if not quickstart(n, is_scenario, yes=True):
            sys.exit(1)

    elif cmd in ("-h", "--help", "help"):
        print(__doc__)

    else:
        print(red(f"Unknown command: {cmd}"))
        print(__doc__)
        sys.exit(1)


if __name__ == "__main__":
    cli()
