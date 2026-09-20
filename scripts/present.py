#!/usr/bin/env python3
"""List presentation pages, or build and run one by number on macOS or Linux."""
from pathlib import Path
import argparse
import os
import platform
import subprocess
import sys

ROOT = Path(__file__).resolve().parent.parent


def pages():
    return sorted((ROOT / 'Presentation').glob('[0-9][0-9][0-9]-*'))


def swift_command(arguments):
    command = ['xcrun', 'swift'] if platform.system() == 'Darwin' else ['swift']
    arguments = list(arguments)
    options = []
    if path := os.environ.get('SWIFT_BUILD_PATH'):
        options += ['--scratch-path', path]
    if system := os.environ.get('SWIFT_BUILD_SYSTEM'):
        options += ['--build-system', system]
    return command + arguments[:1] + options + arguments[1:]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('page', nargs='?', type=int, help='Page number, 1–40; omit to list pages')
    parser.add_argument('arguments', nargs=argparse.REMAINDER, help='Arguments passed to the executable')
    args = parser.parse_args()
    if args.page is None:
        for page in pages():
            print(page.name)
        return
    matches = [page for page in pages() if int(page.name[:3]) == args.page]
    if not matches:
        parser.error(f'No presentation page {args.page}')
    page = matches[0]
    arguments = args.arguments
    if arguments[:1] == ['--']:
        arguments = arguments[1:]
    print(f'{page.name}\nSource: {page / "main.swift"}', flush=True)
    sys.exit(subprocess.call(swift_command(['run', page.name] + arguments), cwd=ROOT))


if __name__ == '__main__':
    main()
