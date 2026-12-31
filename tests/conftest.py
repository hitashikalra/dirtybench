"""Shared test setup: build all 9 warehouses once into a temp folder, from data/raw."""
import os, sys, subprocess, pytest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "src")
sys.path.insert(0, SRC)


@pytest.fixture(scope="session")
def dbs(tmp_path_factory):
    out = tmp_path_factory.mktemp("warehouses")
    subprocess.run([sys.executable, os.path.join(SRC, "build.py"), os.path.join(ROOT, "data", "raw"), str(out)],
                   check=True, capture_output=True)
    return str(out)
