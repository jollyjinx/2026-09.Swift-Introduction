#!/usr/bin/env python3
"""Type-check each independent playground page using the selected Xcode toolchain."""
from pathlib import Path
import subprocess
import tempfile
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parent.parent


def run(command):
    subprocess.run(command, check=True, cwd=ROOT)


def main():
    developer = Path(subprocess.check_output(['xcode-select', '-p'], text=True).strip())
    frameworks = developer / 'Toolchains/XcodeDefault.xctoolchain/Developer/Platforms/MacOSX.platform/Developer/Library/Frameworks'
    if not (frameworks / 'PlaygroundSupport.framework').exists():
        raise SystemExit('Select a full Xcode installation with xcode-select; PlaygroundSupport is required.')

    playgrounds = sorted(ROOT.glob("*.playground"))
    if playgrounds != [ROOT / "SwiftLanguage Playground.playground"]:
        raise SystemExit("Keep the presentation in one SwiftLanguage Playground.playground.")

    total = 0
    with tempfile.TemporaryDirectory(prefix='swift-playgrounds-') as directory:
        temporary = Path(directory)
        common = ['xcrun', 'swiftc', '-swift-version', '6', '-strict-concurrency=complete',
                  '-F', str(frameworks), '-module-cache-path', str(temporary / 'cache')]
        for playground in playgrounds:
            metadata = ET.parse(playground / 'contents.xcplayground').getroot()
            pages = sorted((playground / 'Pages').glob('*.xcplaygroundpage'))
            registered = [node.attrib['name'] for node in metadata.findall('./pages/page')]
            if not pages or registered != [page.stem for page in pages]:
                raise SystemExit(f'Page order mismatch in {playground.name}')
            for page in pages:
                build = temporary / str(total)
                build.mkdir()
                source = (page / 'Contents.swift').read_text()
                helpers = sorted((playground / 'Sources').glob('*.swift')) + sorted((page / 'Sources').glob('*.swift'))
                if helpers:
                    # Xcode compiles Sources separately and imports the module into the page.
                    run(common + ['-parse-as-library', '-emit-module', '-module-name', 'Playground_Sources',
                                  '-emit-module-path', str(build / 'Playground_Sources.swiftmodule')]
                        + [str(path) for path in helpers])
                    source = 'import Playground_Sources\n' + source
                main_file = build / 'main.swift'
                main_file.write_text(source)
                run(common + ['-I', str(build), '-typecheck', str(main_file)])
                total += 1
                print(f'PASS {playground.name} / {page.stem}', flush=True)
    print(f'Type-checked {total} independent pages in Swift 6 mode.')


if __name__ == '__main__':
    main()
