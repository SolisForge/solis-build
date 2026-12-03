"""
Package full pipeline (configure > build > install)
"""

from argparse import ArgumentParser, Namespace
from logging import getLogger

from ._cmake import configure, install, make
from .common import BUILD_FOLDER, CMAKE_EXE, INSTALL_FOLDER
from ._packages import find_package_dir, PackageNotFoundError


# =================================================================================================
def full_build_parser(parser: ArgumentParser):
    """
    Arguments definition for the building pipeline
    """
    parser.add_argument(
        "package",
        help="Name of the package to build",
    )


# =================================================================================================
def full_build_pkg(args: Namespace):
    logger = getLogger("Build")
    try:
        package_dir = find_package_dir(args.package)
    except PackageNotFoundError as e:
        logger.error(e.args[0])
        return
    build_folder = BUILD_FOLDER.joinpath(args.package)

    # Dump build information
    logger.debug(f"Using cmake={CMAKE_EXE}")
    logger.debug(f"Package source directory={package_dir}")
    logger.debug(f"Package Build directory={build_folder}")
    logger.debug(f"Install directory={INSTALL_FOLDER}")

    logger.info(f"Configuring package {args.package}")
    configure(package_dir, build_folder)
    logger.info(f"Building package {args.package}")
    make(build_folder)
    logger.info(f"Installing package {args.package}")
    install(build_folder, INSTALL_FOLDER)
