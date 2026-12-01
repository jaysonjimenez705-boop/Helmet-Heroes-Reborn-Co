# Helmet Heroes Reborn Co.

A personal iPhone prototype that opens the official Helmet Heroes website in a WKWebView and displays an on-screen controller.

## Project files

- `project.yml` — XcodeGen project definition.
- `HelmetHeroesRebornCo/` — SwiftUI app and controller.
- `codemagic.yaml` — Codemagic macOS build workflow.

## Build

1. Connect this GitHub repository to Codemagic.
2. Start the `ios-unsigned-build` workflow.
3. The workflow installs XcodeGen, generates the Xcode project, and builds an unsigned iOS app.

An unsigned build is not directly installable on a normal iPhone. Installation requires an appropriate Apple signing setup.

## Important controller limitation

The buttons send synthetic JavaScript keyboard events into the page loaded by WKWebView. Some games ignore synthetic events, listen only for physical keyboard input, or run inside a separately-originated embedded frame. Therefore, the controller is an experimental prototype and must be tested with the live game. It is not guaranteed to control gameplay yet.

This project loads the official game website and is not affiliated with or endorsed by Helmet Heroes.
