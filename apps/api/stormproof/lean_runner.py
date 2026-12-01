"""Run compiler output in the Lean container.

This is the only module that creates a temp file or invokes Docker.
The compiler stays free of both.
"""

import shutil
import subprocess
import tempfile
import uuid
from pathlib import Path

from stormproof.compiler import compile as compile_topology
from stormproof.schemas import CheckResponse, TopologyDocument
from stormproof.status import judge

REPO_ROOT = Path(__file__).resolve().parents[3]
CHECK_TIMEOUT_SECONDS = 120
CHECK_MOUNT = "/opt/stormproof/checkrun"


def _docker_mount(path: Path) -> str:
    """A host path Docker Desktop can mount, including a Windows drive letter."""
    resolved = path.resolve()
    drive = resolved.drive
    if drive:
        letter = drive[0].lower()
        rest = resolved.as_posix().split(":", 1)[1]
        return f"//{letter}{rest}"
    return resolved.as_posix()


def run_lean(source: str) -> tuple[bool, str]:
    """Write `source` to a temp directory, check it, then delete the directory."""
    temp_dir = Path(tempfile.mkdtemp(prefix="stormproof-"))
    container_name = f"stormproof-check-{uuid.uuid4().hex[:8]}"
    try:
        (temp_dir / "Check.lean").write_text(source, encoding="utf-8")
        command = [
            "docker",
            "compose",
            "run",
            "--rm",
            "--no-deps",
            "--name",
            container_name,
            "-v",
            f"{_docker_mount(temp_dir)}:{CHECK_MOUNT}:ro",
            "lean",
            "lake",
            "env",
            "lean",
            "-o",
            "/tmp/Check.olean",
            "-i",
            "/tmp/Check.ilean",
            f"{CHECK_MOUNT}/Check.lean",
        ]
        try:
            completed = subprocess.run(
                command,
                cwd=REPO_ROOT,
                capture_output=True,
                text=True,
                timeout=CHECK_TIMEOUT_SECONDS,
                check=False,
            )
        except subprocess.TimeoutExpired as exc:
            subprocess.run(
                ["docker", "rm", "-f", container_name],
                cwd=REPO_ROOT,
                capture_output=True,
                text=True,
                check=False,
            )
            partial = ""
            if exc.stdout:
                partial += exc.stdout if isinstance(exc.stdout, str) else exc.stdout.decode()
            if exc.stderr:
                partial += exc.stderr if isinstance(exc.stderr, str) else exc.stderr.decode()
            message = partial.strip()
            timeout_line = f"Lean check timed out after {CHECK_TIMEOUT_SECONDS} seconds."
            return False, f"{message}\n{timeout_line}".strip()
        except OSError as exc:
            return False, f"Could not start Docker: {exc}"

        output = f"{completed.stdout}{completed.stderr}".strip()
        return completed.returncode == 0, output
    finally:
        shutil.rmtree(temp_dir, ignore_errors=True)


def verify(document: TopologyDocument) -> CheckResponse:
    source = compile_topology(document)
    ok, output = run_lean(source)
    status, message = judge(source, ok, output)
    return CheckResponse(
        ok=ok,
        status=status,
        message=message,
        lean_source=source,
        output=output,
    )
