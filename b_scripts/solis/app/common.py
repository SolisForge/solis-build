"""
Common resources
"""

from argparse import ArgumentParser
from os import getenv
from pathlib import Path
from subprocess import check_output

# Get some executable
CMAKE_EXE = check_output(["which", "cmake"], encoding="utf-8").strip()
SOURCE_FOLDER = Path(getenv("SRC_DIR", "/data/src"))
BUILD_FOLDER = Path(getenv("BUILD_DIR", "/data/build"))
INSTALL_FOLDER = Path(getenv("INSTALL_DIR", "/data/install"))


# =================================================================================================
def common_args(parser: ArgumentParser):
    """
    Configure common arguments for the given parser
    """
    parser.add_argument(
        "--debug",
        help="Switch to debug logs",
        action="store_true",
        dest="debug",
    )
