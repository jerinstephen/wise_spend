import argparse
import ctypes
import os
import pathlib
import shutil
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent


def to_windows_short_path(path_str: str) -> str:
    if sys.platform != "win32" or not path_str:
        return path_str
    buf = ctypes.create_unicode_buffer(512)
    res = ctypes.windll.kernel32.GetShortPathNameW(path_str, buf, len(buf))
    return buf.value if res else path_str


def run_step(cmd: list[str], env: dict[str, str] | None = None) -> int:
    resolved = shutil.which(cmd[0]) or cmd[0]
    resolved = to_windows_short_path(resolved)
    full_cmd = [resolved, *cmd[1:]]
    print(f"> {' '.join(full_cmd)}")
    proc = subprocess.run(full_cmd, cwd=ROOT, env=env)
    return proc.returncode


def main() -> int:
    parser = argparse.ArgumentParser(description="Run SMS Workbench verification checks.")
    parser.add_argument(
        "--flutter",
        action="store_true",
        help="Also run flutter analyze and flutter test.",
    )
    args = parser.parse_args()

    rc = run_step(
        [sys.executable, "-m", "unittest", "discover", "-s", "checks", "-p", "check_*.py", "-v"]
    )
    if rc != 0:
        return rc

    if args.flutter:
        env = os.environ.copy()
        if sys.platform == "win32":
            local_app_data = env.get("LOCALAPPDATA", "")
            default_pub = str(pathlib.Path(local_app_data) / "Pub" / "Cache")
            pub_cache = env.get("PUB_CACHE", default_pub)
            if pathlib.Path(pub_cache).exists():
                env["PUB_CACHE"] = to_windows_short_path(pub_cache)
        for cmd in (["flutter", "analyze"], ["flutter", "test"]):
            rc = run_step(cmd, env=env)
            if rc != 0:
                return rc

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
