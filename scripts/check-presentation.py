#!/usr/bin/env python3
"""Build the package, run its tests, and execute every presentation page."""
import json
from pathlib import Path
import subprocess
from present import ROOT, pages, swift_command


def run(arguments, timeout=900, stdout_only=False):
    result = subprocess.run(arguments, cwd=ROOT, text=True, stdout=subprocess.PIPE,
                            stderr=subprocess.PIPE, timeout=timeout)
    if result.returncode:
        raise SystemExit(f'{arguments}\n{result.stdout}{result.stderr}')
    return result.stdout if stdout_only else result.stdout + result.stderr


def main():
    entries = pages()
    assert [int(page.name[:3]) for page in entries] == list(range(1, 41)), 'Expected pages 001–040'
    package = json.loads(run(swift_command(['package', 'describe', '--type', 'json']), stdout_only=True))
    products = {product['name']: product for product in package['products']}
    targets = {target['name']: target for target in package['targets']}
    for page in entries:
        target = 'Page' + page.name[:3]
        assert products[page.name]['targets'] == [target], page.name
        assert Path(targets[target]['path']) == page.relative_to(ROOT), page.name
        source = (page / 'main.swift').read_text()
        assert 'PlaygroundSupport' not in source and 'runDemo(' not in source, page.name
    run(swift_command(['build']))
    print('PASS package build', flush=True)
    run(swift_command(['test']))
    print('PASS package tests', flush=True)
    binary_dir = Path(run(swift_command(['build', '--show-bin-path']), stdout_only=True).strip().splitlines()[-1])
    for page in entries:
        output = run([str(binary_dir / page.name)], timeout=180)
        assert output.strip(), f'No visible output: {page.name}'
        if page.name.startswith('027-') or page.name.startswith('028-'):
            line = next(line for line in output.splitlines() if line.startswith('Returned emojis:'))
            emojis = json.loads(line.split(':', 1)[1])
            assert len(emojis) == 4 and len(set(emojis)) == 1, output
        print(f'PASS {page.name}', flush=True)
    cli = str(binary_dir / '031-property-wrappers-and-argument-parser')
    assert json.loads(run([cli, 'Grace', '--json'])) == {'name': 'Grace'}
    assert '--json' in run([cli, '--help'])
    run(swift_command(['run', 'swift-talk']))
    print('PASS CLI arguments and swift-talk', flush=True)
    print(f'Built and ran all {len(entries)} presentation executables.', flush=True)


if __name__ == '__main__':
    main()
