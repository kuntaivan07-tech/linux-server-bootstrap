"""Offline validator for Ansible playbook, variables, templates, and runbooks."""

from __future__ import annotations

from pathlib import Path
import sys

import yaml

ROOT = Path(__file__).resolve().parent.parent


def main() -> int:
    playbook = yaml.safe_load((ROOT / "ansible/playbook.yml").read_text(encoding="utf-8"))
    assert isinstance(playbook, list) and len(playbook) >= 1, "playbook.yml must be a YAML list"
    tasks = playbook[0].get("tasks") or []
    assert len(tasks) >= 8, "Expected at least 8 tasks in playbook.yml"
    print(f"OK  ansible/playbook.yml ({len(tasks)} tasks)")

    vars_doc = yaml.safe_load((ROOT / "ansible/group_vars/all.yml").read_text(encoding="utf-8"))
    assert isinstance(vars_doc, dict) and "ops_user" in vars_doc and "allowed_tcp_ports" in vars_doc
    print(f"OK  ansible/group_vars/all.yml ({len(vars_doc)} variables)")

    runbooks = sorted((ROOT / "runbooks").glob("*.md"))
    assert len(runbooks) >= 4, "Expected at least 4 runbooks"
    for rb in runbooks:
        text = rb.read_text(encoding="utf-8")
        assert text.startswith("# Runbook"), f"Unexpected header in {rb.name}"
        print(f"OK  runbooks/{rb.name}")

    bash_script = (ROOT / "scripts/bootstrap-ubuntu.sh").read_text(encoding="utf-8")
    assert "set -euo pipefail" in bash_script
    print("OK  scripts/bootstrap-ubuntu.sh")
    return 0


if __name__ == "__main__":
    sys.exit(main())
