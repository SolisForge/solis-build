"""
Colored log
"""

from colorama import Back, Fore, Style
from logging import Formatter, LogRecord, DEBUG, INFO, WARNING, ERROR, CRITICAL

COLORS = {
    DEBUG: Fore.BLACK,
    INFO: Fore.WHITE,
    WARNING: Fore.YELLOW,
    ERROR: Fore.RED,
    CRITICAL: Style.BRIGHT + Back.MAGENTA + Fore.WHITE,
}


# =================================================================================================
class ColoredFormatter(Formatter):

    def format(self, record: LogRecord) -> str:
        return f"{COLORS[record.levelno]}{super().format(record)}{Style.RESET_ALL}"
