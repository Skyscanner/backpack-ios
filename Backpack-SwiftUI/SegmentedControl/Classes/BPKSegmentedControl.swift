/*
 * Backpack - Skyscanner's Design System
 *
 * Copyright © 2025 Skyscanner Ltd. All rights reserved.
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
/// A linear set of mutually exclusive buttons.
///
/// You create a segmented control by providing a list of `items` that will serve as the segments' titles
/// and a `selectedIndex` binding. Bind `selectedIndex`
/// to an Int property that determines which segment is selected.
/// The colours can be customised using the`style` parameter.
public struct BPKSegmentedControl: View {
    private static let separatorWidth: CGFloat = 1

    private var items: [String]
    private var accessibilityLabel: String
    @Binding private var selectedIndex: Int
    private let style: Style
    private let segmentHeight: CGFloat = 32
    @Namespace var namespace

    /// Creates a Segment Control that generates its labels from a list of Strings
    ///
    /// - Parameters:
    ///   - items: An Array of Strings that describes the purpose of each segment. Limited to 4 items.
    ///   - selectedIndex: A binding to an Int that indicates which segment is selected
    ///   - accessibilityLabel: A string used to identify the component and each segment
    ///   - style: A style defining the customised colours of the component
    public init(
        items: [String],
        selectedIndex: Binding<Int>,
        accessibilityLabel: String,
        style: Style = .defaultStyle
    ) {
        // Limit the number of items to 4
        self.items = Array(items.prefix(4))
        self.accessibilityLabel = accessibilityLabel
        self.style = style
        _selectedIndex = selectedIndex
    }

    public var body: some View {
        ZStack {
            SegmentedControlLayout {
                ForEach(items.indices, id: \.self) { index in
                    segmentButton(for: index)
                        .matchedGeometryEffect(id: index, in: namespace, isSource: true)
                }
            }
            .background {
                Rectangle()
                    .fill(Color(style.selectedBgColor))
                    .matchedGeometryEffect(id: selectedIndex, in: namespace, isSource: false)
            }
            .background(Color(style.bgColor))
            .animation(.spring(duration: 0.25), value: selectedIndex)
            .cornerRadius(8)
            .accessibilityIdentifier(accessibilityLabel)
            .frame(height: segmentHeight)
        }
    }

    @ViewBuilder
    private func segmentButton(for index: Int) -> some View {
        Button(
            action: {
                guard selectedIndex != index else { return }
                withAnimation { selectedIndex = index }
            },
            label: {
                Text(items[index])
                    .font(style: .label2)
                    .frame(maxWidth: .infinity, minHeight: segmentHeight)
                    .padding(.trailing, index < items.count - 1 ? Self.separatorWidth : 0)
                    .foregroundColor(selectedIndex == index ? style.selectedTextColor : style.textColor)
                    .accessibilityIdentifier("\(accessibilityLabel)_\(index)")
                    .accessibilityAddTraits(selectedIndex == index ? .isSelected : [])
                    .sizeCategory(.large)
            }
        )
        .frame(maxHeight: .infinity)
        .overlay(alignment: .trailing) {
            if index < items.count - 1 {
                Rectangle()
                    .fill(Color(.lineColor))
                    .frame(width: Self.separatorWidth, height: segmentHeight)
                    .opacity(selectedIndex == index || selectedIndex == index + 1 ? 0 : 1)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
    }

    public struct Style {
        let bgColor: BPKColor
        let textColor: BPKColor
        let selectedBgColor: BPKColor
        let selectedTextColor: BPKColor

        public init(bgColor: BPKColor, textColor: BPKColor, selectedBgColor: BPKColor, selectedTextColor: BPKColor) {
            self.bgColor = bgColor
            self.textColor = textColor
            self.selectedBgColor = selectedBgColor
            self.selectedTextColor = selectedTextColor
        }
    }
}

struct SegmentedControlLayout: Layout {
    struct Cache {
        var intrinsicSizes: [CGSize]
        var widths: [CGFloat] = []
        var cachedAvailableWidth: CGFloat? = nil
    }

    func makeCache(subviews: Subviews) -> Cache {
        Cache(intrinsicSizes: subviews.map { $0.sizeThatFits(.unspecified) })
    }

    func updateCache(_ cache: inout Cache, subviews: Subviews) {
        cache.intrinsicSizes = subviews.map { $0.sizeThatFits(.unspecified) }
        cache.widths = []
        cache.cachedAvailableWidth = nil
    }

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout Cache
    ) -> CGSize {
        let width = proposal.width ?? cache.intrinsicSizes.reduce(0) { $0 + $1.width }
        let height = cache.intrinsicSizes.map(\.height).max() ?? 0
        return CGSize(width: width, height: height)
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout Cache
    ) {
        refreshCacheIfNeeded(&cache, subviews: subviews)
        if cache.cachedAvailableWidth.map({ !Self.isApproximatelyEqual($0, bounds.width) }) ?? true {
            cache.widths = Self.distributeWidths(
                cache.intrinsicSizes.map(\.width),
                availableWidth: bounds.width
            )
            cache.cachedAvailableWidth = bounds.width
        }
        let isRightToLeft = subviews.layoutDirection == .rightToLeft
        var position = isRightToLeft ? bounds.maxX : bounds.minX
        for (subview, width) in zip(subviews, cache.widths) {
            subview.place(
                at: CGPoint(x: position, y: bounds.midY),
                anchor: isRightToLeft ? .trailing : .leading,
                proposal: ProposedViewSize(width: width, height: nil)
            )
            position += isRightToLeft ? -width : width
        }
    }

    private func refreshCacheIfNeeded(_ cache: inout Cache, subviews: Subviews) {
        guard cache.intrinsicSizes.count == subviews.count,
              cache.widths.isEmpty || cache.widths.count == subviews.count else {
            updateCache(&cache, subviews: subviews)
            return
        }
    }

    private static func isApproximatelyEqual(_ lhs: CGFloat, _ rhs: CGFloat) -> Bool {
        abs(lhs - rhs) <= 0.001
    }

    static func distributeWidths(_ intrinsicWidths: [CGFloat], availableWidth: CGFloat) -> [CGFloat] {
        guard !intrinsicWidths.isEmpty else { return [] }
        let equalWidth = availableWidth / CGFloat(intrinsicWidths.count)
        guard intrinsicWidths.contains(where: { $0 > equalWidth }) else {
            return Array(repeating: equalWidth, count: intrinsicWidths.count)
        }

        let intrinsicTotal = intrinsicWidths.reduce(0, +)
        guard intrinsicTotal <= availableWidth else {
            return Array(repeating: equalWidth, count: intrinsicWidths.count)
        }

        let extraWidth = (availableWidth - intrinsicTotal) / CGFloat(intrinsicWidths.count)
        let widths = intrinsicWidths.map { $0 + extraWidth }
        guard equalWidth >= Self.minimumSegmentWidth else {
            return Array(repeating: equalWidth, count: intrinsicWidths.count)
        }
        guard widths.contains(where: { $0 < Self.minimumSegmentWidth }) else { return widths }

        var result = widths
        var adjustableIndices = Array(result.indices)
        while true {
            let minimumIndices = adjustableIndices.filter { result[$0] < Self.minimumSegmentWidth }
            guard !minimumIndices.isEmpty else { break }

            let deficit = minimumIndices.reduce(0) { $0 + Self.minimumSegmentWidth - result[$1] }
            for index in minimumIndices {
                result[index] = Self.minimumSegmentWidth
            }
            adjustableIndices.removeAll { minimumIndices.contains($0) }
            guard !adjustableIndices.isEmpty else {
                return Array(repeating: equalWidth, count: intrinsicWidths.count)
            }

            let reduction = deficit / CGFloat(adjustableIndices.count)
            for index in adjustableIndices {
                result[index] -= reduction
            }
        }
        return result
    }

    private static let minimumSegmentWidth: CGFloat = 44
}

// MARK: - Default component style
public extension BPKSegmentedControl.Style {
    static let defaultStyle = Self(
        bgColor: .canvasContrastColor,
        textColor: .textPrimaryColor,
        selectedBgColor: .corePrimaryColor,
        selectedTextColor: .textOnDarkColor
    )
    
    static let surfaceContrastStyle = Self(
        bgColor: .segmentedControlSurfaceContrastColor,
        textColor: .textOnDarkColor,
        selectedBgColor: .segmentedControlSurfaceContrastOnColor,
        selectedTextColor: .textOnDarkColor
    )
}

#Preview {
    BPKSegmentedControl(items: ["1", "2", "3", "4"], selectedIndex: .constant(3), accessibilityLabel: "example_label")
}
