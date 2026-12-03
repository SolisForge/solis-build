"""
SolisForge | Building tool
"""

from argparse import ArgumentParser, Namespace
from collections.abc import Callable

# Common types
from ._colorlog import ColoredFormatter
from .common import common_args

# Actions
from .build import build_parser, build_pkg
from .full_build import full_build_parser, full_build_pkg
from .install import install_parser, install_pkg

__ACTION_CMD = Callable[[Namespace], None]
__PARSER_CFG = Callable[[ArgumentParser], None]

ACTIONS: dict[str, __ACTION_CMD] = {}
""" Action that can be done """

PARSERS: dict[str, __PARSER_CFG] = {}
""" Action parsers """

__all__ = [
    "ColoredFormatter",
    "common_args",
]


# =================================================================================================
# Actions registrations
# =================================================================================================
def __register_action(
    name: str, parser_cfg: __PARSER_CFG, action: __ACTION_CMD
) -> None:
    global ACTIONS, PARSERS
    PARSERS[name] = parser_cfg
    ACTIONS[name] = action


__register_action("make", build_parser, build_pkg)
__register_action("install", install_parser, install_pkg)
__register_action("build", full_build_parser, full_build_pkg)
