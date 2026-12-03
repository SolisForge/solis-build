"""
CMake commands bindings
"""

from pathlib import Path
from subprocess import run

from .common import CMAKE_EXE


# =================================================================================================
def configure(source_dir: Path, build_dir: Path):
    """
    Configure the given source directory into the given build directory
    """
    # Make build directory
    build_dir.mkdir(parents=True, exist_ok=True)

    # Run configuration
    run(
        [
            CMAKE_EXE,
            f"{source_dir}",
        ],
        cwd=build_dir,
    )


# =================================================================================================
def make(build_dir: Path, target: str | None = None):
    """
    Build the given package
    """
    # Added custom args
    args: list[str] = []
    if target is not None:
        args.extend(["--target", target])

    # Run configuration
    run([CMAKE_EXE, "--build", *args, f"{build_dir}"])


# =================================================================================================
def install(build_dir: Path, install_dir: Path):
    """
    Build the given package
    """
    # Run install sequence
    run(
        [
            CMAKE_EXE,
            "--install",
            f"{build_dir}",
            "--prefix",
            f"{install_dir}",
        ],
        env={
            "CMAKE_INSTALL_MODE": "SYMLINK_OR_COPY",
        },
    )
