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

public struct BPKCardList<Element: Identifiable, Content: View>: View {
    private let title: String
    private let description: String?
    private let layout: BPKCardListLayout
    private let initiallyShownCardsCount: Int
    private let elements: [Element]
    private let cardForElement: (_ element: Element) -> Content
    private let headerPadding: (Edge.Set, BPKSpacing)
    private var controlsContentView: AnyView?
    private var emptyContentView: AnyView?
    private var usesTwoColumnsWhenWide = false
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Binding private var showingAllCards: Bool

    public init(
        title: String,
        description: String?,
        layout: BPKCardListLayout,
        initiallyShownCardsCount: Int = 3,
        elements: [Element],
        headerPadding: (Edge.Set, BPKSpacing) = (.all, .base),
        showingAllCards: Binding<Bool> = .constant(false),
        @ViewBuilder cardForElement: @escaping (_: Element) -> Content
    ) {
        self.title = title
        self.description = description
        self.layout = layout
        self.initiallyShownCardsCount = initiallyShownCardsCount
        self.elements = elements
        self.headerPadding = headerPadding
        self._showingAllCards = showingAllCards
        self.cardForElement = cardForElement
    }

    public var body: some View {
        switch layout {
        case .rail(let sectionHeaderAction, let cardWidth):
            railLayout(with: sectionHeaderAction, cardWidth: cardWidth)
        case .stack(let accessory):
            stackLayout(with: accessory)
        }
    }

    /// Enables two equal-width columns for stack layouts when wide.
    /// On iOS, "wide" means the `horizontalSizeClass` environment value is `.regular`. This is based on
    /// the available width, not the device: e.g. full-screen iPad and larger iPhones in landscape are
    /// wide, while iPad split view or Slide Over can be compact.
    /// Disabled by default. Rail layouts are unaffected. Counts always refer to cards, not rows.
    /// - Parameter enabled: Whether the stack should use two columns when wide.
    /// - Returns: A card list with the requested wide behaviour.
    public func useTwoColumnsWhenWide(_ enabled: Bool) -> Self {
        var result = self
        result.usesTwoColumnsWhenWide = enabled
        return result
    }

    /// Adds optional, full-width controls below the section header, even when the list is empty.
    /// The content is edge to edge so scrolling controls aren't clipped. Supply your own horizontal inset,
    /// e.g. `.contentMargins(.horizontal, BPKSpacing.base.value, for: .scrollContent)` for a chip rail.
    /// - Parameter content: Content such as a single-select chip group. Absent by default.
    /// - Returns: A card list with the supplied controls content.
    public func controlsContent<ControlsContent: View>(@ViewBuilder _ content: () -> ControlsContent) -> Self {
        var result = self
        result.controlsContentView = AnyView(content())
        return result
    }

    /// Adds optional, full-width content shown only when there are no elements.
    /// Expansion is preserved while empty. Footer and expansion controls are hidden;
    /// section-header actions remain visible.
    /// - Parameter content: The empty state to display. Absent by default.
    /// - Returns: A card list with the supplied empty content.
    public func emptyContent<EmptyContent: View>(@ViewBuilder _ content: () -> EmptyContent) -> Self {
        var result = self
        result.emptyContentView = AnyView(content())
        return result
    }

    private func railLayout(
        with sectionHeaderAction: BPKCardListLayout.SectionHeaderAction?,
        cardWidth: CGFloat?
    ) -> some View {
        cardListSkeleton(with: sectionHeaderAction) {
            if elements.count == 1, let only = elements.first {
                VStack {
                    cardForElement(only)
                        .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, .base)
                .padding(.vertical, .sm)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: .base) {
                        ForEach(elements) { element in
                            cardForElement(element)
                                .applyCardWidth(cardWidth)
                        }
                    }
                    .padding(.horizontal, .base)
                    .padding(.vertical, .sm)
                }
            }
        }
    }

    private var filteredCards: ArraySlice<Element> {
        let cardsShown = (showingAllCards) ? elements.count : min(initiallyShownCardsCount, elements.count)
        return elements[0..<cardsShown]
    }

    private func stackLayout(with accessory: BPKCardListLayout.Accessory?) -> some View {
        cardListSkeleton(with: accessory?.sectionHeaderAction) {
            stackCards
                .padding(.horizontal, .base)
            accessoryView(accessory: accessory)
                .padding(.horizontal, .base)
        }
    }

    private var stackCards: some View {
        LazyVGrid(
            columns: Array(
                repeating: GridItem(.flexible(), spacing: BPKSpacing.base.value, alignment: .topLeading),
                count: usesTwoColumnsWhenWide && horizontalSizeClass == .regular ? 2 : 1
            ),
            alignment: .leading,
            spacing: BPKSpacing.base.value
        ) {
            ForEach(filteredCards) { element in
                cardForElement(element)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func sectionHeader(with sectionHeaderAction: BPKCardListLayout.SectionHeaderAction?) -> some View {
        if let sectionHeaderAction {
            return BPKSectionHeader(title: title, description: description) {
                BPKButton(
                    icon: sectionHeaderAction.icon,
                    accessibilityLabel: sectionHeaderAction.accessibilityLabel,
                    action: sectionHeaderAction.action)
                .buttonStyle(.primary)
            }
            .padding(headerPadding.0, headerPadding.1)
        } else {
            return BPKSectionHeader(title: title, description: description)
                .padding(headerPadding.0, headerPadding.1)
        }
    }

    private func cardListSkeleton<LayoutContent: View>(
        with sectionHeaderAction: BPKCardListLayout.SectionHeaderAction?,
        @ViewBuilder andContent content: () -> LayoutContent) -> some View {
            VStack(alignment: .leading, spacing: BPKSpacing.none) {
                sectionHeader(with: sectionHeaderAction)
                VStack(alignment: .leading, spacing: .base) {
                    if let controlsContentView {
                        controlsContentView
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    if elements.isEmpty {
                        if let emptyContentView {
                            emptyContentView
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, .base)
                        }
                    } else {
                        content()
                    }
                }
            }
        }

    @ViewBuilder private func accessoryView(accessory: BPKCardListLayout.Accessory?) -> some View {
        if case .footerButton(let button) = accessory {
            BPKButton(
                button.title,
                icon: button.icon,
                action: button.action
            )
            .buttonStyle(.primary)
            .stretchable()
        }
        // swiftlint:disable:next line_length
        if case .expand(let expandingText, let collapsingText, _, let action) = accessory, initiallyShownCardsCount < elements.count {
            BPKButton(
                (showingAllCards) ? collapsingText : expandingText,
                icon: .trailing(icon: BPKIcon(name: (showingAllCards) ? "chevron-up" : "chevron-down"))
            ) {
                withAnimation {
                    showingAllCards.toggle()
                    action?(showingAllCards)
                }
            }
            .buttonStyle(.link)
            .stretchable()
            .accessibilityIdentifier("BPKCardListExpandButton")
        }
    }
}

private extension View {
    @ViewBuilder
    func applyCardWidth(_ width: CGFloat?) -> some View {
        if let width {
            self.frame(width: width)
        } else {
            self
        }
    }
}
