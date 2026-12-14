# Backpack-SwiftUI/Badge

[![class reference](https://img.shields.io/badge/Class%20reference-iOS-blue)](https://backpack.github.io/ios/versions/latest/swiftui/Structs/BPKBadge.html)
[![view on Github](https://img.shields.io/badge/Source%20code-GitHub-lightgrey)](https://github.com/Skyscanner/backpack-ios/tree/main/Backpack-SwiftUI/Badge)

## Default

| Day | Night |
| --- | --- |
| <img src="https://raw.githubusercontent.com/Skyscanner/backpack-ios/main/screenshots/iPhone-swiftui_badge___default_lm.png" alt="" width="375" /> |<img src="https://raw.githubusercontent.com/Skyscanner/backpack-ios/main/screenshots/iPhone-swiftui_badge___default_dm.png" alt="" width="375" /> |
 
## Usage

### Basic text badge
If you don't specify a `.badgeStyle(<style>)` it will use the `.normal` style.

```swift
import Backpack_SwiftUI

BPKBadge("Hello World")

BPKBadge("Hello World")
    .badgeStyle(.strong)
```

### Available styles

`BPKBadge` supports ten styles:

- `.normal`
- `.subtle`
- `.strong`
- `.success`
- `.warning`
- `.destructive`
- `.inverse`
- `.outline`
- `.brand`
- `.loyalty`

### Badge with explicit icon

Pass an icon using the `icon` parameter:

```swift
import Backpack_SwiftUI

BPKBadge("Hello World", icon: .tickCircle)
```

### Automatic icons

For `.success`, `.warning`, and `.destructive`, an icon is provided automatically when no `icon` is supplied:

```swift
BPKBadge("Hello World")
    .badgeStyle(.destructive)
```

- `.success` uses `.tickCircle`
- `.warning` uses `.informationCircle`
- `.destructive` uses `.exclamation`

Passing an explicit `icon` overrides the automatically selected icon.

## Rounded badge

`BPKBadgeRounded` is a pill shaped badge with its own design, separate from `BPKBadge`. It shows one line of text and an optional leading icon displayed in a circle.

```swift
import Backpack_SwiftUI

BPKBadgeRounded("£80")

BPKBadgeRounded("£80", icon: .trendDown)
    .badgeRoundedStyle(.loyalty)
```

If you don't specify a `.badgeRoundedStyle(<style>)` it will use the `.inverse` style.

### Available styles

`BPKBadgeRounded` supports two styles:

- `.inverse`
- `.loyalty`
