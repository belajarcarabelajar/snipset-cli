# Snipset CLI

Install the `snipset` terminal companion on Linux x64 or Windows x64 from release assets. This repository holds the installers, the package manifests, and the release documentation. The CLI source and the native builds are private. The CLI is free to use under section 7 of the Snipset EULA in [`LICENSE`](LICENSE): the license fee and the device limit do not apply to it, and every other term of the EULA does.

## What it does

`snipset` works with Snipset data from a terminal. It uses the database of Snipset Desktop, or a standalone one that `snipset init` creates. `snipset mcp` runs a Model Context Protocol server over stdio, so an AI agent can call Snipset as a tool; the installers register it for six agents (see [MCP registration](#mcp-registration)).

`snipset --help` in 0.3.6 lists these command groups. `--db PATH` (the database to use) and `--json` (machine-readable output) are global options, and `snipset <command> --help` shows the details of each.

| Command | What it does |
| --- | --- |
| `doctor` | Verify database access, WAL mode, and schema fingerprint. |
| `init` | Create a fresh standalone database for headless terminal use. |
| `snippet` | Read and modify snippets. |
| `group` | List and create snippet groups. |
| `clipboard` | Read clipboard history. |
| `audio` | Read audio history. |
| `journal` | Read, edit, and generate journals. |
| `task` | Read and manage tasks. |
| `note` | Read and manage notes. |
| `pomodoro` | Read and control the Pomodoro timer through the running app. |
| `stats` | Read-only statistics over the local database. |
| `reference` | Read the reference catalog. |
| `support` | List support categories and submit a ticket. |
| `settings` | Read and write app settings. |
| `import` | Bulk-import snippets from a JSON or CSV file. |
| `export` | Export snippets to JSON or CSV. |
| `backup` | Copy the database to a file with SQLite's online backup, safe while the app writes. It is new in 0.3.0; v0.2.0 does not have it. |
| `vault` | Store agent credentials in the Snipset Vault and run commands with them, after the owner approves with the Vault PIN in the running app. `vault add`, `vault list` and `vault log` are new in 0.3.4, `vault run` in 0.3.5; no subcommand prints a stored value. |
| `mcp` | Run the Model Context Protocol server over stdio. |

### Quick examples

Install a pinned release with the downloaded installer (see [Linux x64](#linux-x64)), add it to PATH, and register the MCP server with Claude Code:

```sh
bash install-snipset.sh --version v0.3.6 --add-path --with-mcp=claude
```

Create a standalone database. A fresh `install.sh` run already creates one unless you pass `--no-init`; `install.ps1` and the package managers do not. `snipset init` refuses to replace an existing database unless you pass `--force`.

```sh
snipset init
```

Search your snippets, then print cross-feature counters as JSON:

```sh
snipset snippet search "git status"
snipset --json stats overview
```

## Install matrix

Status on 2026-11-01. CI (`.github/workflows/test.yml`) runs every check named below on each push. Labels: verified means a test installs or runs the channel; manifest only means the package files in this repo pass their checks, but nothing installs through the channel yet; untested means no test runs it.

| Channel | Status |
| --- | --- |
| `install.sh` on Arch Linux x86_64 | verified: the sandboxed installer suites (`tests/install*.test.mjs`) plus an install of the real v0.3.6 assets in a temp HOME (`tests/install-real-assets.test.mjs`) |
| `install.sh` on Ubuntu | verified: CI on `ubuntu-latest` runs the installer suites plus `tests/install-real-assets.test.mjs` |
| `install.sh` on Debian, Fedora, WSL | untested: no run covers them; glibc 2.34 and OpenSSL 3 are required |
| `install.sh --from` (offline) | verified: the same runs as `install.sh` on Arch Linux and Ubuntu |
| `install.ps1` on Windows x64 | verified: CI on `windows-latest` downloads and installs the published v0.3.6 zip under PowerShell 7 and Windows PowerShell 5.1, then runs `-Check`, `snipset --version`, and `-Uninstall`; the job first deletes the OpenSSL DLLs the runner image keeps in System32 and limits PATH to System32, Windows and the install dir, and the previous release, whose exe needs those DLLs, must fail there with STATUS_DLL_NOT_FOUND (see [Windows x64](#windows-x64)) |
| Scoop | verified: CI on `windows-latest` installs `bucket/snipset.json` and runs `snipset --version` with only System32, Windows and the Scoop shims on PATH |
| winget | manifest only: not submitted; the manifests pass the vendored 1.12.0 schemas |
| AUR | manifest only: not published; the package builds with makepkg on Arch from the real tarball, and its binary runs |
| Homebrew tap | verified: CI on `ubuntu-latest` installs the formula from a local tap, downloading the published tarball, then runs `brew test` and `brew audit --strict`; `brew tap` from this repo is not exercised |
| Nix flake | verified: CI on `ubuntu-latest` builds the package with `nix build .#default` and runs the built `snipset --version` (`tests/packaging-nix.test.mjs` with `SNIPSET_NIX_BUILD=1`) |
| mise, eget, ubi | untested: no test runs these tools |
| `gh release download` | verified: CI downloads the published assets with it on every run |

## Linux x64

`install.sh` is verified on Arch Linux and Ubuntu and untested on Debian, Fedora, and WSL (see [Install matrix](#install-matrix)). Download the installer, read it, then install a pinned release.

```sh
curl -fsSL https://raw.githubusercontent.com/belajarcarabelajar/snipset-cli/v0.3.6/install.sh -o install-snipset.sh
less install-snipset.sh
bash install-snipset.sh --version v0.3.6 --add-path
```

The copy on `main` works too. It gets installer fixes before the next tag:

```sh
curl -fsSL https://raw.githubusercontent.com/belajarcarabelajar/snipset-cli/main/install.sh -o install-snipset.sh
```

The installer needs x86_64, glibc 2.34 or newer, OpenSSL 3 (`libcrypto.so.3`), bash 4.4 or newer, `tar`, `curl` or `wget`, and one of `sha256sum`, `shasum`, or `openssl`. It refuses another OS, CPU, or libc (macOS, ARM, musl, glibc older than 2.34) before it downloads anything. A missing `libcrypto.so.3` is caught when the new binary is test-run, after the download and before anything is replaced; an empty install directory can remain.

The default destination is `~/.local/bin`. The installer checks the archive against `SHA256SUMS` and runs the new binary before it replaces an existing one.

A fresh install also sets up a working station. It creates a standalone database (`snipset init`), installs the shell bundle (helpers, completion, TAB expansion, Enter trigger) with a marked block in `~/.bashrc`, and generates trigger shims next to the binary. Each step can run again without harm, and each one can be turned off:

```sh
bash install-snipset.sh --version v0.3.6 --add-path --with-mcp=claude,opencode
bash install-snipset.sh --version v0.3.6 --no-init --no-shell --no-shims
```

Releases without the shell bundle ship the binary only. The installer then skips shell integration and shims with a note and still exits 0; the database, PATH, and MCP steps still run.

### Setup flags

| Flag | Effect |
| --- | --- |
| `--version VERSION` | Release to install. Default: the latest release. |
| `--install-dir DIR` | Binary destination. Default: `~/.local/bin`. |
| `--add-path` | Add the install dir to PATH for bash, zsh, and fish. See [Shells and PATH](#shells-and-path). |
| `--share-dir DIR` | Shell bundle destination. Default: `~/.local/share/snipset`. |
| `--db PATH` | Database for init, shims, and MCP. The bashrc block then exports `SNIPSET_DB`, so shims, TAB expansion, and completion use it. Default: the CLI default. |
| `--bashrc PATH` | Shell startup file for the integration block. Default: `~/.bashrc`. |
| `--no-init` | Skip creating the standalone database. |
| `--no-shell` | Skip shell integration. |
| `--no-shims` | Skip generating trigger shims. |
| `--with-mcp` | Same as `--with-mcp=opencode`: write `$XDG_CONFIG_HOME/opencode/opencode.json` (default `~/.config/opencode/opencode.json`) when it is absent. |
| `--with-mcp=LIST` | Register MCP for a comma list of `claude`, `codex`, `gemini`, `opencode`, `cursor`, `vscode`, or `all`. See [MCP registration](#mcp-registration). |
| `--from DIR` | Install from `SHA256SUMS` and the archive in DIR. No download. See [Offline install](#offline-install). |
| `--dry-run` | Print every step and write nothing. |
| `--check` | Report drift of an install made with the same flags. |
| `--update` | Install the latest release (or `--version`) over the current one. |
| `--uninstall` | Remove what an install with the same flags wrote. |
| `--help`, `-h` | Show the help and exit 0. |

## Check, update, uninstall, dry run

| Mode | What it does |
| --- | --- |
| `--check` | Writes nothing (with `--with-mcp=claude`, the `claude` CLI updates its own state, see [Known limits](#known-limits)). Prints one line per item: binary, shell files, database, shims, PATH, MCP. Ends with `check: CURRENT` or `check: DRIFT (N items)`. |
| `--update` | Installs the latest release, or the one in `--version`, over the current one. Does nothing when that version is already installed. |
| `--uninstall` | Removes what an install with the same flags wrote, including MCP entries for the `--with-mcp` list you pass. Ends with `uninstall: removed N, kept N`. |
| `--dry-run` | Prints a `[DRY]` line for every install step and writes nothing. |

| Exit code | Meaning |
| --- | --- |
| 0 | Done. For `--check`: everything is current. |
| 1 | A required step failed (download, checksum, archive, binary test run, an `[FAIL]` line), the system was refused, or `--check` found drift. A failed `snipset init` or shim generation only prints a note. |
| 2 | Usage error: an unknown flag, a missing value, an empty path value or one that starts with `-`, an invalid `--version` (with or without `--dry-run`), two modes at once, or `--dry-run --uninstall`. |

Rules:

- `--check` and `--uninstall` look only where you point them. Pass the same `--install-dir`, `--share-dir`, `--bashrc`, `--db`, and `--with-mcp` flags you used for the install. `--check` also needs `--add-path` to check PATH.
- `--dry-run --uninstall` is refused, because the remove steps cannot be previewed. Run `--check` to see what is installed.
- A relative `--install-dir`, `--share-dir`, `--db`, `--bashrc`, or `--from` is made absolute against the current directory before anything is written, so the startup files and MCP configs never depend on the directory a later shell starts in.
- The database is never removed.
- Uninstall removes the directories the install created, deepest first, when they are empty. The install records them in `<install-dir>/.snipset-dirs`. A directory that existed before the install, or that still holds a file, stays, except the default share dir an older install left (next rule). Other directories made by an installer older than this record are not in it and can stay behind empty.
- The installer tracks the shell files it writes in `<share-dir>/.snipset-bundle`. A `snipset.sh`, `completion.bash`, or `tab.sh` there that it did not write, or that you edited, is kept: install and uninstall print `[KEEP]`, and the bashrc block is not added while one is kept, because it would source that file at every login. Delete the file to let the installer manage it again.
- A startup file the installer created, such as a `--bashrc` path or `~/.profile` that did not exist, is listed in `<install-dir>/.snipset-files`; uninstall removes it once only blank lines are left. A startup file you already had stays, even if it ends up empty.
- Installs older than the manifest: a default share dir (`~/.local/share/snipset`) with no `.snipset-bundle` is taken as an older install, so its `snipset.sh`, `completion.bash`, and `tab.sh` are replaced as before, and uninstall removes the directory once it is empty. Keep files of your own under those names in a custom `--share-dir`.

```sh
bash install-snipset.sh --check --add-path --with-mcp=claude,opencode
bash install-snipset.sh --update --add-path --with-mcp=claude,opencode
bash install-snipset.sh --uninstall --add-path --with-mcp=claude,opencode
```

## Offline install

`--from DIR` (verified) installs from a directory that holds `SHA256SUMS` and the Linux archive. Nothing is downloaded, and the checksum is still checked. Without `--version` the installer reads the version from the files in DIR. `gh release download` (verified) fills such a directory:

```sh
gh release download v0.3.6 -R belajarcarabelajar/snipset-cli -D snipset-assets
bash install-snipset.sh --from snipset-assets --add-path
```

## Shells and PATH

`--add-path` writes two files, `<share-dir>/env` for sh, bash, and zsh, and `<share-dir>/env.fish` for fish. Each adds the install dir to PATH only when it is not there yet. Then it adds one line to your startup files:

```sh
. "<share-dir>/env" # snipset-path (managed by snipset installer; safe to remove)
```

| Shell | File | When |
| --- | --- | --- |
| sh and bash login | `~/.profile` | always |
| bash | `~/.bashrc`, `~/.bash_profile`, `~/.bash_login`, and the `--bashrc` file | when the file exists, and the `--bashrc` file also when shell integration is about to create it |
| zsh | `$ZDOTDIR/.zshenv`, or `~/.zshenv` without `ZDOTDIR` | when zsh is your `$SHELL` or is on PATH |
| fish | `~/.config/fish/conf.d/snipset.fish` (honours `XDG_CONFIG_HOME`), which sources `<share-dir>/env.fish` | when fish is your `$SHELL` or is on PATH |

A second run does not add the line twice. `--uninstall` removes the exact line from each file, and deletes the env files when they still match what the installer wrote.

If `<share-dir>/env`, `<share-dir>/env.fish`, or the fish file already exists and was not written by the installer, it is kept: the installer prints `[KEEP]` with the line to add by hand, and adds no source line that would run your file.

Older installers wrote `export PATH="<install-dir>:$PATH"` into `~/.profile`. That line has no marker and may be your own, so uninstall keeps it and prints a hint: `[KEEP] path legacy line: ... remove it by hand if the old installer added it`.

## MCP registration

`--with-mcp=LIST` on Linux and `-WithMcp LIST` on Windows register the `snipset mcp` server with these six ids. `all` means all six. `<bin>` is the installed binary; `--db PATH` is added when you pass it.

| Id | Install | Uninstall |
| --- | --- | --- |
| `claude` | `claude mcp add --scope user snipset -- <bin> mcp` | `claude mcp remove --scope user snipset` |
| `codex` | `codex mcp add snipset -- <bin> mcp` | `codex mcp remove snipset` |
| `gemini` | `gemini mcp add --scope user snipset <bin> mcp` | `gemini mcp remove --scope user snipset` |
| `opencode` | writes `$XDG_CONFIG_HOME/opencode/opencode.json` (default `~/.config/opencode/opencode.json`) when it is absent; a `~/.config/opencode/opencode.json` from an older install is still used while no `$XDG_CONFIG_HOME` file exists | deletes the file only when it still matches what the installer wrote |
| `cursor` | writes `~/.cursor/mcp.json` when it is absent; otherwise prints the entry to add by hand | deletes the file only when it still matches what the installer wrote |
| `vscode` | `code --add-mcp '{"name":"snipset","command":"<bin>","args":["mcp"]}'` | not removed; delete `snipset` from the VS Code `mcp.json` by hand |

- Nothing is overwritten. An existing `snipset` entry is kept, even when it points elsewhere. An existing `opencode.json` or `mcp.json` is left untouched.
- Claude and Gemini use user scope only. A project or local entry is reported and left alone.
- When a CLI (`claude`, `codex`, `gemini`, `code`) is not on PATH, that id is skipped with a note.
- The VS Code file is `~/.config/Code/User/mcp.json` on Linux and `%APPDATA%\Code\User\mcp.json` on Windows.

## Windows x64

`install.ps1` is verified on Windows x64 (see [Install matrix](#install-matrix)). Run PowerShell without administrator rights:

```powershell
& ([scriptblock]::Create((Invoke-WebRequest -UseBasicParsing https://raw.githubusercontent.com/belajarcarabelajar/snipset-cli/v0.3.6/install.ps1).Content)) -Version v0.3.6 -AddPath
```

The default destination is `$env:LOCALAPPDATA\Snipset\bin`. Download the script and read it first when your policy requires it. The script sets TLS 1.2 for GitHub downloads. It ships the binary only; shell integration is a Linux feature.

| Parameter | Effect |
| --- | --- |
| `-Version` | Release to install, for example `v0.3.6`. Default: the latest release. |
| `-InstallDir` | Directory for `snipset.exe`. Default: `$env:LOCALAPPDATA\Snipset\bin`. |
| `-AddPath` | Add the install dir to the User `Path`. |
| `-WithMcp` | Register MCP for `claude`, `codex`, `gemini`, `opencode`, `cursor`, `vscode`, or `all`. One comma string or several strings. |
| `-Database` | Database the registered MCP servers use, passed as `--db`: the Windows form of `--db`. `-Check` reports whether the file exists. There is no `snipset init` step on Windows. `-Db` is not accepted, because PowerShell reserves it as the alias of `-Debug`. |
| `-From` | Install from a directory that holds `SHA256SUMS` and the release zip. No download. |
| `-DryRun` | Print one `[DRY]` line per step and write nothing. |
| `-Check` | Report whether the install is current. Throws on drift. |
| `-Update` | Install the requested or latest release over the current one. |
| `-Uninstall` | Remove `snipset.exe`, the MCP entries for the `-WithMcp` list, and the install dir from the User `Path` when the installer added it (and `snipset.exe` was removed). Never removes the database. |

```powershell
.\install.ps1 -Check -AddPath -WithMcp claude,codex
.\install.ps1 -Update
.\install.ps1 -Uninstall -WithMcp claude,codex
.\install.ps1 -Version v0.3.6 -From .\snipset-assets
```

- Use only one of `-Check`, `-Update`, `-Uninstall`. `-DryRun -Uninstall` is refused; run `-Check` instead.
- Usage errors, refusals, and drift throw, so `pwsh -File install.ps1` ends with status 1. The script never closes the session it runs in.
- User `Path`: the script reads and writes the raw value in `HKCU\Environment`, so entries such as `%USERPROFILE%\bin` stay unexpanded. It then tells Windows that the environment changed. Open a new terminal to use `snipset`.
- `-Check` looks at the User `Path` only when you pass `-AddPath`. Pass the same `-InstallDir`, `-WithMcp`, and `-Database` as the install.
- Parameters are named only; a positional value, such as a stray `-Db x`, is refused before anything is written.
- From v0.3.0, `snipset.exe` is static: its import table, read with `objdump -p`, names only DLLs that ship with Windows, so it needs no OpenSSL or Visual C++ runtime DLLs.
- v0.2.0 needed `libcrypto-3-x64.dll` (OpenSSL 3) and `VCRUNTIME140.dll` (the Visual C++ runtime), which its zip did not ship. Without them it cannot start: the installer stops with `install.ps1: snipset.exe could not start because Windows could not load a DLL it needs (STATUS_DLL_NOT_FOUND); see the README Windows notes`, and the installed `snipset.exe` stays as it was.
- An update over a `snipset.exe` that is in use renames it to `snipset.exe.old-<pid>-<8 hex>`. The next install, update, or uninstall deletes those files once the program using them has exited.

## Package managers

These install the binary only, plus on Linux the shims generator and bash completion (AUR and Homebrew also install `snipset.sh` and `tab.sh`). None of them runs the setup steps of `install.sh`.

Every channel also installs `LICENSE` and `THIRD-PARTY-NOTICES.txt`: AUR under `/usr/share/licenses/snipset-cli/`, Homebrew in the formula prefix, and Nix under `share/doc/snipset-cli/`. Scoop and winget extract the whole zip, so `LICENSE` and `THIRD-PARTY-NOTICES.txt` stay next to `snipset.exe`.

Scoop (Windows, verified), from the `bucket/snipset.json` manifest in this repo. CI installs it on every run:

```powershell
scoop bucket add snipset https://github.com/belajarcarabelajar/snipset-cli
scoop install snipset/snipset
```

winget (Windows, manifest only). The manifests are not submitted yet. After they are accepted:

```powershell
winget install BCBAcademy.SnipsetCLI
```

To test the manifests from a clone, enable local manifests once from an administrator prompt, then install from the directory:

```powershell
winget settings --enable LocalManifestFiles
winget install --manifest packaging/winget/manifests/b/BCBAcademy/SnipsetCLI/0.3.6
```

AUR (Arch Linux, manifest only). The package is not published yet. After it is, install `snipset-cli` with your AUR helper. Until then, build it from `packaging/aur/snipset-cli`:

```sh
cd packaging/aur/snipset-cli
makepkg -si
```

Homebrew (Linux only, verified), from `Formula/snipset.rb` in this repo:

```sh
brew tap belajarcarabelajar/snipset https://github.com/belajarcarabelajar/snipset-cli
brew install belajarcarabelajar/snipset/snipset
```

The formula installs the prebuilt binary, which needs the host's `libcrypto.so.3` (OpenSSL 3) and glibc 2.34 or newer. The formula does not install them: the binary has no RPATH and Homebrew's `openssl@3` is keg-only, so depending on it would not change which library loads.

Nix (x86_64-linux, verified), from `flake.nix` in this repo:

```sh
nix run github:belajarcarabelajar/snipset-cli
```

The package is marked `unfree` because of the EULA in `LICENSE`. The flake imports nixpkgs with `allowUnfree = true` for its own package, so you do not change your Nix config for it. CI builds the package with `nix build .#default` and runs the built `snipset --version`; `nix run` itself is not exercised.

Maintainers: every manifest above is rendered from `packaging/VERSION` and `packaging/SHA256SUMS` by `bun scripts/packaging/render.mjs`, and `--check` fails when a committed file differs. After changing the version, delete the previous version's folder under `packaging/winget/manifests` before running `--check`.

## Version managers

These are untested: no test runs these tools. They read the GitHub release directly and install the binary only.

```sh
mise use -g github:belajarcarabelajar/snipset-cli@0.3.6
eget belajarcarabelajar/snipset-cli --tag v0.3.6 --file snipset --to ~/.local/bin
ubi -p belajarcarabelajar/snipset-cli -t v0.3.6 -e snipset -i ~/.local/bin
```

mise checks the asset with the digest GitHub publishes. eget checks a checksum automatically only from a `<asset>.sha256` file, which this release does not have. ubi documents no checksum check. Compare with `SHA256SUMS` by hand when you use eget or ubi.

## Help

The Linux installer and the live wrapper print usage with `--help` and exit 0. A usage error exits 2; most print the usage text, and a few (such as `--dry-run --uninstall` or a malformed `--version`) print one line.

```sh
bash install-snipset.sh --help
bash install-snipset.sh -h
bash scripts/snipset-live.sh --help
```

The Windows installer has comment-based help:

```powershell
Get-Help ./install.ps1
```

## Querying the live database (companion workflow)

`scripts/snipset-live.sh` runs the installed `snipset` CLI against a snapshot
of the Snipset Desktop database, so reads never fight the running app for the
live file:

```sh
export SNIPSET_LIVE_DB="$LOCALAPPDATA/Snipset/snipset.db"
bash scripts/snipset-live.sh --json snippet search "query"
bash scripts/snipset-live.sh --refresh snippet get <uuid>
```

Only these commands are reads: `snippet list/get/search/expand`, `group list`,
every `stats` command, `reference list`, `clipboard list/get/search/export`,
`clipboard tag list`, `audio history list/get`, `audio dictionary list`,
`audio tts list`, `audio stats`, `journal list/get/export`,
`task list/get/subtasks/stats`, `task project list`, `task folder list`,
`note list/get/search/count/stats`, `settings list/get/export`,
`support categories`, `export`, and `backup` (it copies the snapshot, not the live file). `--version`, `-V`, `help`, and
`<command> --help` also skip the write check, because they never open the
database. `pomodoro` and `doctor` go through the write path. Reads use the snapshot in
`$SNIPSET_LIVE_SNAPSHOT_DIR` (default `${TMPDIR:-/tmp}/snipset-live-<uid>`,
where `<uid>` is your numeric user id). `snippet expand` is a read and never
touches the live file. Every other command is a write, including
`snippet add/update/delete` and the clipboard and audio commands that change
data. Writes target the live database, but only after `snipset doctor` proves
it is reachable. If the wrapper refuses a write (exit 3), it prints doctor's
reason after its own two lines; close Snipset Desktop and retry.

Before each command, the wrapper refreshes the snapshot when `--refresh` is
passed, when the snapshot is missing, or when the live database or its `-wal`
file is newer than the snapshot.
Use `--refresh` to force a fresh copy, `--live-db PATH` instead of
`SNIPSET_LIVE_DB`, and `--snapshot-dir DIR` instead of
`SNIPSET_LIVE_SNAPSHOT_DIR`. Pass `--` before the snipset command when args
could look like wrapper flags. The wrapper owns `--db` (snapshot for reads,
live for gated writes) and drops any user supplied `--db` or `--db=...`
value; wrapper flags require a space and `--flag=value` is rejected.

A refresh runs `snipset --db <live> backup --to <snap> --force` when
`snipset backup --help` exits 0. `backup`, new in 0.3.0, copies the live
database to the snapshot file with SQLite's online backup, which is safe while
Snipset Desktop writes. If the backup fails, its error goes to stderr and the
wrapper exits with the CLI's exit code; it does not fall back to copying files.
With an older CLI, such as v0.2.0, `snipset backup --help` exits 2 for the
unknown subcommand, and the wrapper prints this line on stderr and copies the
whole live database, plus its `-wal` and `-shm` files when they exist, into the
snapshot directory:

```text
snipset-live: this snipset has no backup command; copying files instead, which can be inconsistent while Snipset Desktop writes
```

Any other exit code from `snipset backup --help` stops a refresh: the wrapper
prints one line on stderr naming that code and exits with it, without
refreshing the snapshot or running your command. If `snipset` is not on `PATH`
when a refresh is due, the wrapper says so and exits 127.

## Manual downloads

Download the archive for your platform and `SHA256SUMS` from the release page. Check the archive against its line in `SHA256SUMS`, then extract it only into a directory you own.

The Linux asset `snipset-cli-v0.3.6-x86_64-unknown-linux-gnu.tar.gz` holds the `snipset` executable, `LICENSE`, `THIRD-PARTY-NOTICES.txt` (the license texts of the components built into the binary), and the `shell/` bundle (`snipset.sh`, `completion.bash`, `tab.sh`, `snipset-shims.sh`).

The Windows asset `snipset-cli-v0.3.6-x86_64-pc-windows-msvc.zip` holds `snipset.exe`, `LICENSE`, and `THIRD-PARTY-NOTICES.txt`.

The CLI works against a standalone database created by `snipset init`, or against an existing compatible database created by Snipset Desktop. It never migrates a schema it does not own. Clipboard, journal, pomodoro, note, and task operations that use the live bridge need the desktop app to be running. Database-only operations work while the app is closed.

## Known limits

- Linux needs x86_64, glibc 2.34 or newer, `libcrypto.so.3` (OpenSSL 3), and bash 4.4 or newer.
- macOS, ARM, and musl (Alpine) are refused.
- Windows 10 on Arm is refused; Windows 11 on Arm runs the x64 build under emulation.
- The Windows exe is unsigned, so Smart App Control can block it.
- wget cannot refuse a redirect from https to http; curl can, and the installer uses curl when it is present.
- `--check` or `--uninstall` with `--with-mcp=claude` runs `claude mcp get`, which updates Claude's own state files.
- The output formats of `codex`, `gemini`, and VS Code were not observed, and the Windows config paths for Cursor, Codex, and Gemini are inferred.
- Uninstall removes only the empty directories the install created. A directory that existed before the install, still holds a file, or was made by an older installer stays; on Windows the empty install dir is removed.
- The Homebrew formula relies on the host's `libcrypto.so.3` (OpenSSL 3) and glibc 2.34 or newer.
- `--check` needs the same flags as the install.
- The EULA in `LICENSE` applies to every channel.

## Updates and uninstall

Use `--update` and `--uninstall` on Linux, or `-Update` and `-Uninstall` on Windows, with the same flags as the install. See [Check, update, uninstall, dry run](#check-update-uninstall-dry-run) and [Windows x64](#windows-x64). Uninstall never deletes a database.

If the Windows installer cannot run, remove the install directory from the User `Path` value by hand. Search Windows for environment variables, or inspect the value with `[Environment]::GetEnvironmentVariable('Path','User')`. Then delete `snipset.exe` from the install directory.
