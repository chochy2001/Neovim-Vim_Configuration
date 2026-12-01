"""Run Neovim regressions with isolated state; never read/write user sessions.

python scripts/verify.py [--data PATH] [--install]
--data is the installed nvim-data directory (default: platform standard).
--install permits first-time dependency installation into the isolated directory.
"""

from __future__ import annotations
import argparse
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

# Suites print Neovim output (box drawing, icons). A Windows console in cp1252
# cannot encode those and the report itself crashed; replace instead.
for stream in (sys.stdout, sys.stderr):
    if hasattr(stream, "reconfigure"):
        stream.reconfigure(encoding="utf-8", errors="replace")

ROOT = Path(__file__).resolve().parents[1]
ANSI_CSI = re.compile(r"\x1b\[[0-?]*[ -/]*[@-~]")
NVIM_ERROR = re.compile(
    r"Error (?:detected while processing|in command line|in \w+ Autocommands)"
    r"|Nvim: Caught deadly signal|vim\.schedule callback:|Lua callback:\s*\n"
    r"|NVIM_TEST_STARTUP_ERROR:|Error executing luv callback:|(?<![A-Z])E\d{3,}:\s"
)


def passed(result: subprocess.CompletedProcess, summary: str) -> bool:
    output = ANSI_CSI.sub("", result.stdout.decode("utf-8", errors="replace"))
    return (
        result.returncode == 0
        and NVIM_ERROR.search(output) is None
        and re.search(summary + r"(?=[\r\n]|\Z)", output) is not None
    )


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--data", type=Path)
    parser.add_argument("--install", action="store_true")
    parser.add_argument(
        "--tools",
        action="store_true",
        help="Validate installed parsers and actual Lua/JSON formatters",
    )
    parser.add_argument(
        "--lsp-file",
        action="append",
        default=[],
        metavar="SERVER=PATH",
        help="Read a real project file and require its server to attach and answer",
    )
    args = parser.parse_args()
    nvim = shutil.which("nvim")
    if not nvim:
        parser.error("Neovim 0.12+ must be on PATH")
    # Short paths avoid Windows' per-component limit in Lua's compiled cache.
    sandbox = Path(tempfile.mkdtemp(prefix="nv-"))
    env = os.environ.copy()
    env["NVIM_APPNAME"] = "nvim"
    for name in ("CONFIG", "DATA", "STATE", "CACHE"):
        env[f"XDG_{name}_HOME"] = str(sandbox / name.lower())
    env["NVIM_OFFLINE"] = "1"
    config = sandbox / "config/nvim"
    shutil.copytree(ROOT / ".config/nvim", config)
    env["NVIM_TEST_CONFIG"] = str(config)
    env["NVIM_TEST_ROOT"] = str(ROOT)
    data = sandbox / "data" / ("nvim-data" if os.name == "nt" else "nvim")
    data.mkdir(parents=True)
    default_data = (
        Path(os.environ.get("LOCALAPPDATA", "")) / "nvim-data"
        if os.name == "nt"
        else Path(os.environ.get("XDG_DATA_HOME", Path.home() / ".local/share"))
        / "nvim"
    )
    installed = (args.data or default_data).resolve()
    if not args.install:
        for folder in ("lazy", "mason", "site"):
            source = installed / folder
            if source.is_dir():
                target = data / folder
                if os.name == "nt":
                    # Use a structured PowerShell command with literal quoted paths.
                    def q(value):
                        return "'" + str(value).replace("'", "''") + "'"

                    subprocess.run(
                        [
                            "powershell",
                            "-NoProfile",
                            "-Command",
                            f"New-Item -ItemType Junction -Path {q(target)} -Target {q(source)} | Out-Null",
                        ],
                        check=True,
                    )
                else:
                    target.symlink_to(source, target_is_directory=True)
        if not (data / "lazy/lazy.nvim").is_dir():
            parser.error("No installed plugins found. Use --data PATH or --install.")
    commands = [
        (
            "regression",
            [nvim, "--clean", "-l", "tests/regression.lua"],
            r"RESULT [1-9]\d* passed, 0 failed",
            {},
        ),
    ]
    if args.install:
        install_env = env.copy()
        install_env["NVIM_TEST_PLUGIN_INSTALL"] = "1"
        install_env["NVIM_TEST_LOCKFILE"] = str(ROOT / ".config/nvim/lazy-lock.json")
        try:
            result = subprocess.run(
                [
                    nvim,
                    "--headless",
                    "-u",
                    "tests/integration_init.lua",
                    "+Lazy! restore",
                    "+luafile tests/install.lua",
                ],
                cwd=ROOT,
                env=install_env,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                timeout=600,
            )
        except subprocess.TimeoutExpired as exc:
            log_path = sandbox / "install.log"
            log_path.write_bytes(exc.stdout or b"")
            print(f"Plugin installation timed out. Install log: {log_path}")
            return 1
        (sandbox / "install.log").write_bytes(result.stdout)
        if not passed(result, r"RESULT install: 0 failures"):
            print(result.stdout.decode("utf-8", errors="replace"))
            print(f"Install log: {sandbox / 'install.log'}")
            return 1
    commands.append(
        (
            "startup",
            [nvim, "--headless", "-i", "NONE", "-u", "tests/integration_init.lua", "+luafile tests/startup.lua"],
            r"RESULT startup: 0 failures",
            {},
        )
    )
    commands.append(
        (
            "integration",
            [
                nvim,
                "--headless",
                "-u",
                "tests/integration_init.lua",
                "+lua dofile('tests/integration.lua')",
            ],
            r"RESULT integration: 0 failures",
            {},
        )
    )
    if args.tools:
        commands.append(
            (
                "tools",
                [
                    nvim,
                    "--headless",
                    "-u",
                    "tests/integration_init.lua",
                    "+lua dofile('tests/tools.lua')",
                ],
                r"RESULT tools: 0 failures",
                {},
            )
        )
    for index, item in enumerate(args.lsp_file, 1):
        name, equals, filename = item.partition("=")
        if not equals or not re.fullmatch(r"[\w-]+", name, re.ASCII) or not filename:
            parser.error("--lsp-file expects SERVER=PATH")
        path = Path(filename).resolve()
        if not path.is_file():
            parser.error(f"LSP file is missing: {path}")
        commands.append(
            (
                f"lsp-{index:02d}-{name}",
                [
                    nvim,
                    "--headless",
                    "-u",
                    "tests/integration_init.lua",
                    "+lua dofile('tests/lsp.lua')",
                ],
                r"RESULT lsp: 0 failures",
                {"NVIM_TEST_FILE": str(path), "NVIM_TEST_LSP": name},
            )
        )
    failures = 0
    for name, cmd, summary, overrides in commands:
        try:
            result = subprocess.run(
                cmd,
                cwd=ROOT,
                env={**env, **overrides},
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                timeout=120,
            )
            text = result.stdout.decode("utf-8", errors="replace")
            (sandbox / f"{name}.log").write_text(text, encoding="utf-8")
            print(text)
            if not passed(result, summary):
                print(f"FAIL {name}: Neovim exit status {result.returncode}; expected a passing suite summary")
                failures += 1
        except subprocess.TimeoutExpired as exc:
            (sandbox / f"{name}.log").write_bytes(exc.stdout or b"")
            print(f"FAIL {name}: timed out")
            failures += 1
    print(f"Logs: {sandbox}\nRESULT verify: {failures} failed suites")
    return int(failures > 0)


if __name__ == "__main__":
    sys.exit(main())
