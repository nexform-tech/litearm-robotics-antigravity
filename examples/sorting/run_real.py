#!/usr/bin/env python3
"""Run the single-machine real-hardware sorting entry point.

The default ``--mode probe`` only reads the camera and the perception services;
motors stay disabled. Add ``--mode real --go`` to sort items on the workstation.
"""

from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))

from conveyor_sorting.cli.sort_items_boxes_live import main  # noqa: E402

if __name__ == "__main__":
    sys.exit(main())
