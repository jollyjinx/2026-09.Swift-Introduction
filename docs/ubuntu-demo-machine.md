---
name: ubuntu-demo-machine
description: Reproducible setup and pre-talk checks for the UTM Ubuntu Swift development environment.
---

# Ubuntu demo machine

## Installed environment

- UTM virtual machine running Ubuntu
- Guest: Ubuntu 24.04.5 LTS ARM64
- Resources: 4 virtual CPUs, 6 GB RAM, 32 GB sparse disk
- Swift: 6.4, installed and managed with `swiftly`
- Editor: Visual Studio Code from Microsoft's Debian repository
- Extensions: `swiftlang.swift-vscode` and its `llvm-vs-code-extensions.lldb-dap` dependency
- Presentation convenience: automatic screen blanking and locking are disabled

The VM disk and account credentials are local machine state and are not stored in this repository.

## Shared project

UTM shares the host repository read/write through VirtFS:

- Host: the repository root selected in UTM's shared-directory settings
- Raw guest mount: `/mnt/utm`
- Presenter-facing guest path: `~/SwiftTalk`
- VirtFS mount tag: `share`

The raw 9P mount exposes the host numeric ownership. A `bindfs` mount maps the host owner to the guest owner, allowing the Ubuntu account and VS Code to edit the files normally. Obtain the four numeric IDs with `id -u` and `id -g` on each system rather than copying machine-specific values.

The persistent `/etc/fstab` entries are:

```fstab
share /mnt/utm 9p trans=virtio,version=9p2000.L,rw,_netdev,nofail,auto 0 0
/mnt/utm /home/<guest-user>/SwiftTalk fuse.bindfs map=<host-uid>/<guest-uid>:@<host-gid>/@<guest-gid>,x-systemd.requires=/mnt/utm,_netdev,nofail,auto 0 0
```

## Before the talk

1. Start the VM and open VS Code from the dock. Its normal window-restore behavior should reopen `~/SwiftTalk`.
2. Confirm the status bar shows Swift and `Swift Project (SwiftTalk)`.
3. In a terminal, run:

   ```bash
   cd ~/SwiftTalk
   swift --version
   export SWIFT_BUILD_PATH="$HOME/.cache/swift-talk-build"
   python3 scripts/present.py 1
   python3 scripts/present.py 28
   python3 scripts/check-presentation.py
   swift test
   swift run swift-talk
   swift build --product swift-talk-server
   swift build --product swift-talk-client
   ```

4. Test the web demo in two terminals:

   ```bash
   swift run swift-talk-server
   swift run swift-talk-client --json
   ```

5. Run the binary-size demonstration once before presenting:

   ```bash
   ./scripts/compare-linux-binaries.sh
   ```

All numbered pages run directly in this same package. Open `Presentation/README.md` for source links and executable names; VS Code provides a launch configuration for each. Keep the Linux build path separate from macOS when using the shared directory. The source directory can be shared; compiler outputs should not be.

## Mount checks

If the shared folder is missing after startup:

```bash
mount | grep -E 'utm|SwiftTalk'
sudo mount -a
ls -la ~/SwiftTalk
```

The project should appear owned by the current guest user at the presenter-facing path. Edit `/mnt/utm` only when diagnosing the ownership mapping.
