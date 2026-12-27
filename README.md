# LiquidGlassTabBar

A small SwiftUI library for an interactive Liquid Glass tab bar and lightweight glassmorphic cards.

Press and slide across the tab bar: the selection pill follows your finger continuously, snaps to the tab under it, and gives a light haptic tick as the selection changes. Cards use a frosted material, a subtle sheen, and a thin specular border so colored content behind the glass stays readable.

## Features

- Continuous press-and-drag scrubbing across tabs
- Glassmorphic selection pill that tracks the finger and springs into place on release
- Custom tab items: any `Hashable` identifier, title, and SF Symbols
- Light haptic feedback when the selection changes (iOS)
- VoiceOver actions and selected traits on each tab
- Reusable `glassCard()` modifier and a few theme tokens
- Swift Package Manager, iOS 16+ and macOS 13+

## Installation

In Xcode, choose **File → Add Package Dependencies** and enter:

```
https://github.com/Vince-programming/LiquidGlassTabBar
```

Or add the package to `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/Vince-programming/LiquidGlassTabBar", from: "1.0.0")
]
```

Then add `LiquidGlassTabBar` to your target.

## Usage

```swift
import SwiftUI
import LiquidGlassTabBar

enum AppTab: Hashable {
    case home, search, profile
}

struct RootView: View {
    @State private var tab: AppTab = .home

    var body: some View {
        VStack(spacing: 16) {
            Text("Hello")
                .font(.headline)
                .glassCard()

            Spacer()

            LiquidGlassTabBar(
                selection: $tab,
                items: [
                    LiquidGlassTabItem(id: AppTab.home, title: "Home", icon: "house", activeIcon: "house.fill"),
                    LiquidGlassTabItem(id: AppTab.search, title: "Search", icon: "magnifyingglass"),
                    LiquidGlassTabItem(id: AppTab.profile, title: "Profile", icon: "person", activeIcon: "person.fill"),
                ]
            )
        }
        .padding(.bottom, 8)
    }
}
```

Place the tab bar in a bottom `safeAreaInset` if the content should scroll above it.

## Roadmap

- Polish the iOS interaction, layout, and accessibility across device sizes
- Planned Jetpack Compose / Android port of the same tab bar and glass card

## License

MIT License. See [LICENSE](LICENSE).
