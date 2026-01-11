# iOS Toggler

A custom, fully interactive iOS toggle component built with SwiftUI.

## Overview

This project provides a highly polished `Toggler` view that mimics the native iOS toggle behavior but adds custom animations, haptics, and a "squish" effect during interaction. It is designed to be a drop-in replacement or a reference for building custom controls in SwiftUI.

## Features

- **Custom Animations:** Smooth spring animations for toggling and dragging.
- **Interactive Drag:** Users can drag the toggle to switch states, complete with a "squish" effect that responds to drag direction and boundaries.
- **Haptic Feedback:** Integrates `sensoryFeedback` for a tactile experience.
- **Dynamic Type Support:** Scales appropriately with system font size settings (Dynamic Type).
- **Label Support:** Optional built-in labels (e.g., I/O symbols) that animate with the toggle.

## Usage

Simply drop the `Toggler` struct into your SwiftUI project.

```swift
struct ContentView: View {
    @State private var isOn = false

    var body: some View {
        Toggler(isOn: $isOn)
    }
}
```

You can also enable labels:

```swift
Toggler(isOn: $isOn, showLabels: true)
```

## Requirements

- iOS 17.0+ (Uses `sensoryFeedback` and `NavigationStack`)
- Xcode 15+
- Swift 5.9+

## License

This project is open source and available for use in your own projects.
