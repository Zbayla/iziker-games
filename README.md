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
- **xtool 1.20.1**, the last version that runs on macOS 13. Don't install it with Homebrew, which gives a newer one.
- `xtool auth login`, then choose Password for a free Apple ID.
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

## Play on the iPhone without signing in to Apple
`live/` holds games written in JavaScript (Expo, React Native). They run on the phone while you edit them:
no cable, Xcode or app signing. The Mac and the iPhone must be on the same Wi-Fi.

```bash
cd live && npm install && npm start
```

- **Safari:** open `http://<Mac's IP address>:8081` on the iPhone. No account needed, no vibration.
- **Expo Go** (free, App Store): runs as a native app, with vibration. Sign in to the same free Expo account in the
  app and on the Mac (`npx expo login`), then scan the QR code with the iPhone camera.

Expo Go supports one SDK version at a time. If it says the project is incompatible, run
`npx expo install expo@latest --fix` in `live/`.
