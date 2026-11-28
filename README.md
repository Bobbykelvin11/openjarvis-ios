# OpenJarvis for iOS (unofficial client)

A thin native iOS shell (SwiftUI + WKWebView) for the open-source
[OpenJarvis](https://github.com/open-jarvis/OpenJarvis) personal AI assistant (Apache-2.0).
OpenJarvis has no official iOS app; its server (`jarvis serve`) already ships the web UI,
so this app just connects to your server's address and shows that UI full-screen.

1. On your computer: `jarvis serve --host 0.0.0.0`
2. Open the app, enter the address (e.g. `192.168.1.20:8000`).

The build produces an **unsigned** IPA (GitHub Actions, macOS runner). Sideload with
AltStore / Sideloadly / TrollStore, which re-sign it. Bundle id `com.bobbymedia.openjarvis`, iOS 16+.
