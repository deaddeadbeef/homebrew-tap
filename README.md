# OxideNES Homebrew Tap

Official Homebrew tap for [OxideNES](https://github.com/deaddeadbeef/OxideNES), installing both `/Applications/OxideNES.app` and the `oxidenes` CLI command.

## Install

```bash
brew install --cask deaddeadbeef/tap/oxidenes
```

On macOS Apple Silicon (`arm64`), Homebrew automatically runs a `postflight_steps` check that clears `com.apple.quarantine` on `/Applications/OxideNES.app` so it launches immediately without manual Gatekeeper prompts. On Linux (`x86_64`), the prebuilt `oxidenes` binary is linked into `$(brew --prefix)/bin/oxidenes`.

## Upgrade

Trust the tap once so `brew upgrade` updates `oxidenes` cleanly alongside your other packages:

```bash
brew tap deaddeadbeef/tap
brew trust deaddeadbeef/tap
brew upgrade --cask oxidenes
```

Or run `brew upgrade --cask deaddeadbeef/tap/oxidenes` directly.

## Run from Terminal

```bash
# Open MetaOS Home (or launch with a .nes ROM)
oxidenes
oxidenes path/to/game.nes

# Headless verification & screenshot capture
oxidenes --headless --test-game --frames 60 --render-mode cabinet --screenshot out.png
```

## Uninstall

```bash
# Remove app and CLI binary
brew uninstall --cask oxidenes

# Remove app, CLI binary, and ~/.nes-emulator data/config/saves
brew uninstall --cask --zap oxidenes
```
