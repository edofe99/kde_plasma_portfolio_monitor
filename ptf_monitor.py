"""CLI entry point; the same backend is bundled with the Plasma widget."""
from pathlib import Path
import runpy

runpy.run_path(str(Path(__file__).parent / "package/contents/code/ptf_monitor.py"),
               run_name="__main__")
