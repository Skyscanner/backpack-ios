/*
 * Backpack - Skyscanner's Design System
 *
 * Copyright 2018 Skyscanner Ltd
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *   http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import SwiftUI
import Backpack_Common

/// A pill shaped badge that displays one line of text with an optional leading icon.
/// By default the style of BPKBadgeRounded is set to `.inverse`
///
/// Use `badgeRoundedStyle(_ style: BPKBadgeRounded.Style)` to change the style of the badge
///
/// This is a separate design from `BPKBadge`, it does not share its styles, padding or
/// interactive affordance.
public struct BPKBadgeRounded: View {
    private static let iconContainerDimension: CGFloat = 24

    private let text: String
    private let icon: BPKIcon?
    private var style: BPKBadgeRounded.Style = .inverse

    @ScaledMetric private var scaledIconContainerDimension: CGFloat = BPKBadgeRounded.iconContainerDimension

    public init(_ text: String, icon: BPKIcon? = nil) {
        self.text = text
        self.icon = icon
    }

    private var iconContainerDimension: CGFloat {
        BPKFont.enableDynamicType ? scaledIconContainerDimension : Self.iconContainerDimension
    }

    public var body: some View {
        HStack(spacing: .md) {
            if let icon {
                iconView(icon)
            }
            BPKText(text, style: .bodyDefault)
                .foregroundColor(style.foregroundColor())
        }
        .padding(.leading, icon == nil ? .md : .sm)
        .padding(.trailing, .md)
        .padding(.vertical, .sm)
        .background(style.backgroundColor())
        .clipShape(Capsule())
        .accessibilityElement()
        .accessibilityLabel(text)
        .if(!BPKFont.enableDynamicType, transform: {
            $0.sizeCategory(.large)
        })
    }

    /// Sets the style of the badge
    ///
    /// - Parameter style: The `BPKBadgeRounded.Style` to change the appearance
    ///   view.
    ///
    /// - Returns: A BPKBadgeRounded that uses the style you supply.
    public func badgeRoundedStyle(_ style: BPKBadgeRounded.Style) -> BPKBadgeRounded {
        var result = self
        result.style = style
        return result
    }

    private func iconView(_ icon: BPKIcon) -> some View {
        BPKIconView(icon, size: .small)
            .overrideDimension(iconContainerDimension / 2)
            .foregroundColor(style.iconColor())
            .frame(width: iconContainerDimension, height: iconContainerDimension)
            .background(style.iconContainerColor())
            .clipShape(Circle())
    }
}

struct BPKBadgeRounded_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            ForEach([ColorScheme.light, ColorScheme.dark], id: \.self) { scheme in
                VStack(alignment: .leading, spacing: .md) {
                    ForEach([BPKBadgeRounded.Style.inverse, .loyalty], id: \.self) { style in
                        HStack(spacing: .md) {
                            BPKBadgeRounded("£80")
                                .badgeRoundedStyle(style)
                            BPKBadgeRounded("£80", icon: .trendDown)
                                .badgeRoundedStyle(style)
                        }
                    }
                }
                .padding()
                .background(BPKColor.canvasContrastColor)
                .previewLayout(.sizeThatFits)
                .preferredColorScheme(scheme)
            }
        }
    }
}
