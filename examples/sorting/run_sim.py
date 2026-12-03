#!/usr/bin/env python3
"""Run the MuJoCo movable-conveyor sorting demo.

The demo places items on a moving belt. Items whose label faces up are sorted
directly; items whose label faces down are flipped, re-inspected, and then
sorted. See ``conveyor_sorting.cli.verify_multi_item_moving`` for the scenario.
"""

from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))

from conveyor_sorting.cli.verify_multi_item_moving import main  # noqa: E402

if __name__ == "__main__":
    main()
