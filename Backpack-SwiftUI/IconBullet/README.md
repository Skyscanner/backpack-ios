# IconBullet

[![class reference](https://img.shields.io/badge/Class%20reference-iOS-blue)](https://backpack.github.io/ios/versions/latest/swiftui/Structs/BPKIconBullet.html)
[![view on Github](https://img.shields.io/badge/Source%20code-GitHub-lightgrey)](https://github.com/Skyscanner/backpack-ios/tree/main/Backpack-SwiftUI/IconBullet)

Icon Bullet renders a single icon inside a filled circular container, in one of four sizes and four color types.

## Default

| Day | Night |
| --- | --- |
| <img src="https://raw.githubusercontent.com/Skyscanner/backpack-ios/main/screenshots/iPhone-swiftui_icon-bullet___default_lm.png" alt="" width="375" /> | <img src="https://raw.githubusercontent.com/Skyscanner/backpack-ios/main/screenshots/iPhone-swiftui_icon-bullet___default_dm.png" alt="" width="375" /> |

## Usage

If you don't specify a `.iconBulletStyle(<style>)` and a `.iconBulletSize(<size>)` it will use the `.loyalty` style and the `.xsmall` size.

```swift
import Backpack_SwiftUI

BPKIconBullet(.trendDown)

BPKIconBullet(.trendDown)
    .iconBulletStyle(.brand)
    .iconBulletSize(.medium)
```


### Available styles

`BPKIconBullet` supports four styles:
- `.strong`
- `.brand`
- `.loyalty`
- `.default`
                   
and four sizes:
- `.xsmall`
- `.small`
- `.medium`
- `.large`
