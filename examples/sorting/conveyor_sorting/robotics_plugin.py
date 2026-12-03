"""Locate the local Robotics plugin skill scripts used by the controllers."""

import os
from pathlib import Path
import sys

REPO_PLUGIN_DIR = Path(__file__).resolve().parents[3] / (
    "third_party/robotics-antigravity-plugin/plugins/robotics"
)


def _plugin_candidates() -> list[Path]:
    """Return plugin directories to search, in priority order."""
    configured_dir = os.environ.get("ROBOTICS_PLUGIN_DIR")
    if configured_dir:
        return [Path(configured_dir).expanduser()]
    return [
        Path.home() / ".gemini/config/plugins/robotics",
        REPO_PLUGIN_DIR,
    ]


def add_skill_scripts(skill: str, script: str) -> None:
    """Put the skill's script directory on ``sys.path``.

    The in-repository plugin snapshot is used when the Antigravity client has
    not installed the plugin under the user's home directory.
    """
    searched: list[Path] = []
    for plugin_dir in _plugin_candidates():
        scripts = plugin_dir.resolve() / "skills" / skill / "scripts"
        searched.append(scripts / script)
        if (scripts / script).is_file():
            if str(scripts) not in sys.path:
                sys.path.insert(0, str(scripts))
            return
    missing = "\n".join(f"  {path}" for path in searched)
    raise ModuleNotFoundError(
        "Robotics plugin script missing. Searched:\n"
        f"{missing}\n"
        "Set ROBOTICS_PLUGIN_DIR to the plugin directory that contains skills/."
    )
