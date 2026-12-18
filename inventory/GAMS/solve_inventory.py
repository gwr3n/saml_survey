"""Run the inventory lot-sizing GAMS model with the runtime bundled with GAMSPy.

Usage: python solve_inventory.py [--gams /path/to/gams]
"""

import argparse
from pathlib import Path
import shutil
import subprocess
import tempfile

import gamspy_base


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--gams",
        default=str(Path(gamspy_base.directory) / "gams"),
        help="GAMS executable or path (default: GAMSPy's bundled runtime)",
    )
    args = parser.parse_args()
    executable = shutil.which(args.gams)
    if executable is None:
        parser.error("GAMS was not found. Install GAMS or supply --gams /path/to/gams.")

    model = Path(__file__).with_name("lot_sizing.gms")
    checks = """
abort$(lot_sizing.solvestat <> 1) "Solver did not complete normally";
abort$(lot_sizing.modelstat <> 1) "An optimal solution was not returned";
display totalCost.l, production.l, inventory.l, setup.l;
"""
    with tempfile.TemporaryDirectory(prefix="inventory-gams-") as directory:
        job = Path(directory) / model.name
        job.write_text(model.read_text(encoding="utf-8") + checks, encoding="utf-8")
        data = Path(__file__).with_name("lot_sizing_data.gms")
        shutil.copy2(data, Path(directory) / data.name)
        subprocess.run([executable, str(job), "lo=3"], cwd=directory, check=True)
        print(job.with_suffix(".lst").read_text(encoding="utf-8"))


if __name__ == "__main__":
    main()
