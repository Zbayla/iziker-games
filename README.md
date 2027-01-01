# iziker-games

iPhone games in Swift. One command builds a game and installs it on an iPhone connected by USB:

```bash
./play Stack
```

## How it works
1. `scripts/build.sh` compiles `games/<Name>` with Apple's Swift compiler and iOS SDK.
   With Xcode on this Mac it builds here. Without it, `play` pushes a snapshot to the branch `play/<Name>`,
   a free GitHub Mac runner compiles it, and the app is downloaded back.
2. [xtool](https://github.com/xtool-org/xtool) signs the app with your Apple ID and installs it over USB.

**This repo is public, so a snapshot is public too.** Don't put keys or passwords in a game folder.

## One-time setup
- Colima and Docker (`brew install colima docker`). `scripts/xtool` runs xtool's Linux build in them and passes the
  iPhone's USB connection through. xtool's Mac build needs macOS 14, and Apple rejects sign-ins from older versions.
- `scripts/xtool auth login`, then choose Password for a free Apple ID. The sign-in token is kept in the Docker
  volume `iziker-xtool-login`; the password is not saved.
- iPhone: plug in, unlock, tap **Trust**. After the first install:
  - Settings > General > VPN & Device Management: trust your Apple ID.
  - Settings > Privacy & Security > Developer Mode: turn on, restart.

With a free Apple ID an installed game stops opening after 7 days. Run `./play` again to renew it.

## Add a game
```
games/<Name>/
  Info.plist          bundle ID, display name, orientation
  Sources/            Swift code (SwiftUI, SpriteKit)
  Sources/Rules/      game rules with no UIKit or SpriteKit, so they can be tested on the Mac
  Tests/main.swift    rule tests, run by scripts/test.sh
  Resources/          icon, images and sounds, copied into the app
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for the branch workflow.
