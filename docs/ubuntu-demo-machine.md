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
   export SWIFTPM_BUILD_DIR="$HOME/.cache/swift-talk-build"
   export SWIFT_BUILD_PATH="$SWIFTPM_BUILD_DIR"
   swift run present 1
   swift run present 28
   swift run check-presentation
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
   swift run compare-linux-binaries
   ```

All numbered pages run directly in this same package. Open `Presentation/README.md` for source links and executable names; VS Code provides a launch configuration for each. Keep the Linux build path separate from macOS when using the shared directory. The source directory can be shared; compiler outputs should not be.

## Build directory on the Ubuntu VM

On 2026-09-21, `swift run present --help` failed with `error: /home/jolly/SwiftTalk/.build/repositories already exists in file system`, even though `.build` was not visible through either the guest or host path. The same command succeeded with its scratch directory on Ubuntu's local filesystem. The exact shared-filesystem failure remains undiagnosed.

`SWIFTPM_BUILD_DIR` redirects the initial SwiftPM invocation. `SWIFT_BUILD_PATH` is read by this repository's presentation tools for their nested commands; setting it alone does not redirect the initial `swift run`. Keep both pointed at the same guest-local directory. An explicit alternative is:

```bash
export SWIFT_BUILD_PATH="$HOME/.cache/swift-talk-build"
swift run --scratch-path "$SWIFT_BUILD_PATH" present --help
```

The two exports from the checklist are saved in `~/.bashrc` on the dedicated demo VM. Open a new terminal or run `source ~/.bashrc` in an existing one. These are account-wide defaults for the demo package; unset them or choose a separate directory before using another package.

Ubuntu's VS Code user settings at `~/.config/Code/User/settings.json` also use the local directory:

```json
{
  "swift.buildPath": "/home/jolly/.cache/swift-talk-build",
  "swift.swiftEnvironmentVariables": {
    "SWIFTPM_BUILD_DIR": "/home/jolly/.cache/swift-talk-build",
    "SWIFT_BUILD_PATH": "/home/jolly/.cache/swift-talk-build"
  }
}
```

Use the guest's actual home path when reproducing this setup. Keep these machine-specific settings in the guest, outside the shared repository. If VS Code retains the old package error, run **Developer: Reload Window** after saving the settings. A fresh login shell was verified with both `swift run present --help` and `swift run present 26`; both exited successfully.

## SwiftPM signal warnings

On 2026-09-21, the Ubuntu demo produced `warning: safeExec: signal(32, SIG_DFL) failed: Invalid argument` and the equivalent warning for signal 33, then ran page 28 successfully. SwiftPM's [`safeExec`](https://github.com/swiftlang/swift-package-manager/blob/main/Sources/Commands/Utilities/TestingSupport.swift) resets signal handlers before executing a product. The inspected implementation skips `SIGKILL` and `SIGSTOP`, but still attempts signals 32 and 33. [glibc's NPTL threading library](https://man7.org/linux/man-pages/man7/nptl.7.html) reserves those two signals and rejects application attempts to change their handlers. These specific warnings are harmless launch diagnostics.

`swift run present 28` emits two pairs because the outer SwiftPM invocation launches `present`, which invokes `swift run 028-shared-tasks`. To avoid this SwiftPM launch path for the demo, build the page and execute its binary directly, using the configured build directory:

```bash
swift build --product 028-shared-tasks
"$(swift build --show-bin-path)/028-shared-tasks"
```

`swift run --skip-build` still uses SwiftPM's launch path. The direct-binary workaround follows from the source analysis; it has not yet been verified in the VM.

## Mount checks

If the shared folder is missing after startup:

```bash
mount | grep -E 'utm|SwiftTalk'
sudo mount -a
ls -la ~/SwiftTalk
```

The project should appear owned by the current guest user at the presenter-facing path. Edit `/mnt/utm` only when diagnosing the ownership mapping.
