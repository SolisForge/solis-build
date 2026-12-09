"""
Packages resource finder
"""

from logging import getLogger
import os
from pathlib import Path
from re import compile

PROJECT_NAME = compile(r"project\(([a-zA-Z_0-9-+.]+)( .*)?\)")


# =================================================================================================
class PackageNotFoundError(Exception):
    """
    Package was not found
    """

    def __init__(self, name: str) -> None:
        self.package = name
        super().__init__(f"Package {name} was not found")


# =================================================================================================
def find_package_dir(pkg: str) -> Path:
    """
    Find the source folder for a package

    Raises
    ------
    PackageNotFoundError
        If the package could not be found in the root source folder
    """
    # Get installation directory
    source_dir = Path(os.getenv("SRC_DIR", "/data/src"))
    logger = getLogger("Pkg")

    # Inspect all CMakeLists
    for candidate in source_dir.rglob("**/CMakeLists.txt"):
        logger.debug(f"Considering folder {candidate.parent}")
        if len(m := PROJECT_NAME.findall(candidate.read_text())) == 0:
            continue
        logger.debug(f"  Package name is {m[0][0]}")
        if m[0][0] != pkg:
            continue
        return candidate.parent
    raise PackageNotFoundError(pkg)
