# vim: set ft=python tw=88 nu ai et ts=4 sw=4:
# ------------------------------------------------------------------------------
# Author: 00riddle00 (Tomas Giedraitis)
# Date:   2026-12-16 18:48:03 EET
# Path:   ~/.local/bin/_source_help.py
# URL:    https://github.com/00riddle00/dotfiles
# ------------------------------------------------------------------------------
#*
# Provide an argparse extension that generates command-line help from marked
# documentation blocks in Python source files.
#
# Documentation blocks start with "#*" and end with "#**".
# Content lines may use either "#" or "#*" as their prefix.
#
# Only standalone Python comments are processed. Markers inside strings and
# inline comments are ignored.
#
# Invocation placeholders (${0} and $0) are replaced with the program name.
#**
import argparse
import re
import tokenize
from pathlib import Path


#* USAGE:
#*   Import this module from another Python script:
#*
#*     from _source_help import SourceHelpParser
#*
#*   Use SourceHelpParser instead of argparse.ArgumentParser:
#*
#*     parser = SourceHelpParser(source=__file__)
#*     parser.add_argument("file")
#*     args = parser.parse_args()
#*
#*   Define the documentation and usage blocks in the calling script.
#*   The source argument must identify that script's source file.
#*
#*   This module is not intended to be executed directly.
#**
def extract_help(source: Path, prog: str) -> str:
    """Extract marked documentation blocks from a Python source file."""
    blocks = []
    lines = None
    previous_line = 0

    with tokenize.open(source) as stream:
        for token in tokenize.generate_tokens(stream.readline):
            if token.type != tokenize.COMMENT:
                continue

            row, col = token.start

            # Ignore inline comments.
            if token.line[:col].strip():
                continue

            comment = token.string.rstrip()

            # Documentation blocks must consist of consecutive comment lines.
            if lines is not None and row != previous_line + 1:
                raise ValueError(f"{source}:{previous_line}: unclosed help block")

            if comment == "#**":
                if lines is None:
                    raise ValueError(f"{source}:{row}: unexpected closing marker")

                blocks.append("\n".join(lines).strip("\n"))
                lines = None

            elif comment.startswith("#**"):
                raise ValueError(f"{source}:{row}: invalid closing marker")

            elif lines is None:
                if comment == "#*" or comment.startswith(("#* ", "#*\t")):
                    lines = []

                    if comment != "#*":
                        content = comment[2:]
                        lines.append(content[1:])

            else:
                marker = "#*" if comment.startswith("#*") else "#"
                content = comment[len(marker) :]

                if content.startswith((" ", "\t")):
                    content = content[1:]

                lines.append(content)

            previous_line = row

    if lines is not None:
        raise ValueError(f"{source}:{previous_line}: unclosed help block")

    if not blocks:
        raise ValueError(f"{source}: no help blocks found")

    return (
        re.sub(
            r"\$\{0\}|\$0",
            lambda _: prog,
            "\n\n".join(blocks),
        )
        + "\n"
    )


class SourceHelpParser(argparse.ArgumentParser):
    """Argument parser with help generated from source documentation."""

    def __init__(self, *args, source, **kwargs):
        super().__init__(*args, **kwargs)
        self.source = Path(source).resolve()

    def format_help(self):
        try:
            return extract_help(self.source, self.prog)
        except (OSError, ValueError, SyntaxError, tokenize.TokenError) as exc:
            self.error(str(exc))
