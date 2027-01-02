# Kopya

<!--toc:start-->
- [Intro](#intro)
- [Features](#features)
- [Config](#config)
  - [Regex Filtering](#regex-filtering)
- [Install](#install)
  - [Troubleshooting startup](#troubleshooting-startup)
  - [Build from source](#build-from-source)
- [Clients](#clients)
- [Releasing](#releasing)
<!--toc:end-->

---

> [!WARNING]
> This is an alpha version. I am using it daily though.

---

## Intro

This is a headless/daemon-only clipboard manager[^1]. By itself, it's not useful, without a [client](#clients).

It exposes a REST API over HTTP. You can list, search, and delete entries.

You can read my introductory blog post[^2].

## Features

- Store your clipboard entries over time
- Limit how many are stored, with a rolling clean-up window
- Private Mode: Disable clipboard monitoring, and optionally re-enable after a set time, or at and end time
- Content filtering: Skip storing sensitive data matching regex patterns
- Optional: Run at login with the app bundle
- Optional: Backup hourly

## Config

There must be a config file at `~/.config/kopya/config.toml`, with contents like the following:

```toml
run-at-login = true
max-entries = 10000000
port = 9090

backup = true
backup-interval = 86400  # 24 hours in seconds (default)
backup-count = 2         # Number of backups to keep (default)

filter = true
filters = [
  "password\\w*",
  ".*token.*",
  ".*api_?key.*",
  ".*secret.*",
  "\\b\\d{4}[- ]?\\d{4}[- ]?\\d{4}[- ]?\\d{4}\\b"  # Credit card pattern
]
```

### Regex Filtering

Kopya supports filtering clipboard content based on Swift's native Regex patterns. When enabled, any clipboard content matching one of your filter patterns will be detected but not stored, helping protect sensitive information.

- Enable filtering with `filter = true`
- Define patterns with `filters = [...]`
- If `filter = true` but no filters are provided, no content will be filtered

## Install

The prebuilt app and CLI require an Apple silicon Mac running macOS 13 or later. On Intel Macs, build from source.

1. Download `Kopya.app.zip` from the [latest release](https://github.com/jesse-c/kopya/releases/latest), unzip it and drag `Kopya.app` to `/Applications`.
2. Create `~/.config/kopya/config.toml` using the [example above](#config) before opening Kopya. Set `run-at-login = true` to start it automatically at login.
3. Double-click Kopya. It runs in the background without a Dock icon.

Kopya is ad-hoc signed and has not been notarised by Apple. If macOS blocks the first launch because it cannot verify the developer, only proceed if you trust the download. Open **System Settings → Privacy & Security**, click **Open Anyway** for Kopya, then confirm **Open**. macOS remembers the exception for that copy. See [Apple’s Gatekeeper instructions](https://support.apple.com/en-gb/102445).

For optional CLI access, link the installed executable into a directory on your `PATH`:

```sh
mkdir -p ~/.local/bin
ln -s /Applications/Kopya.app/Contents/MacOS/kopya ~/.local/bin/kopya
```

### Troubleshooting startup

If Kopya exits immediately, check that the config file exists and try setting `run-at-login = false` to isolate login registration problems. Check **System Settings → General → Login Items** for approval requests.

To capture startup logs, quit any running copy first. Run the following in Terminal and press Control-C to stop Kopya. The log can contain private information, so review it before sharing.

```sh
mkdir -p ~/Library/Logs
/Applications/Kopya.app/Contents/MacOS/kopya 2>&1 | tee -a ~/Library/Logs/Kopya.log
```

### Build from source

```sh
mise install
mise run version
mise run build-app  # Creates build/Kopya.app and build/Kopya.app.zip
mise run install-app
mise run link-cli   # Optional, defaults to ~/.local/bin
```

If you previously linked the app, remove the symlink before switching to the standalone CLI. For a standalone CLI, set `run-at-login = false` and run `mise run version && mise run release && mise run install`.

## Clients

- Raycast extension: [WIP](https://github.com/jesse-c/extensions/tree/feat/add-kopya/extensions/kopya)
- Emacs package: [WIP](https://github.com/jesse-c/dotfiles/blob/main/home/dot_config/emacs/user/kopya.el)

## Releasing

Pull requests run separate Build and Test checks. Build verifies the release archive, signature, version, architecture and installation without creating a GitHub release.

Run **Actions → CD → Run workflow** on `main` after merging. CD calculates the next version from conventional commits, generates the changelog and publishes `kopya` and `Kopya.app.zip` for the selected commit.

[^1]: https://j-e-s-s-e.com/blog/multi-uis-for-a-daemon-and-using-grpc-to-communicate-locally-from-rust-swift
[^2]: https://j-e-s-s-e.com/blog/alpha-release-of-kopya
