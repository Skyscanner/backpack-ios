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

import XCTest
import SnapshotTesting
import SwiftUI
import Backpack_SwiftUI
import Backpack_Common

class BPKCardListViewTests: XCTestCase {
    
    override func setUp() {
        super.setUp()
        isRecording = false
    }
    
    func testCardListRail() {
        assertSnapshot(
            BPKCardList(
                title: "Must-visit spots",
                description: "Check out these world-famous destinations perfect for visiting in spring.",
                layout: .rail(cardWidth: 281),
                initiallyShownCardsCount: 2,
                elements: Array(TestLocation.placeholders[0..<4]),
                cardForElement: locationRailCard(element:))
            .padding()
            .frame(width: 375)
        )
    }

    func testCardListRailWithSectionHeaderButton() {
        assertSnapshot(
            BPKCardList(
                title: "Must-visit spots",
                description: "Check out these world-famous destinations perfect for visiting in spring.",
                layout: .rail(
                    sectionHeaderAction: .init(
                        icon: .addCircle,
                        accessibilityLabel: "Add item") {
                            print("Tap add button")
                    },
                    cardWidth: 281
                ),
                initiallyShownCardsCount: 2,
                elements: Array(TestLocation.placeholders[0..<4]),
                cardForElement: locationRailCard(element:))
            .padding()
            .frame(width: 375)
        )
    }

    func testCardListRailSingleElement() {
        assertSnapshot(
            BPKCardList(
                title: "Recommended",
                description: nil,
                layout: .rail(cardWidth: 281),
                initiallyShownCardsCount: 1,
                elements: [TestLocation.placeholders[0]],
                cardForElement: locationRailCard(element:))
            .frame(width: 375)
        )
    }

    func testCardListStack() {
        assertSnapshot(
            BPKCardList(
                title: "Popular right now",
                description: "Other travellers are loving these destinations. " +
                "Search flights, hotels and car hire and join them on the adventure.",
                layout: .stack(),
                initiallyShownCardsCount: 2,
                elements: Array(TestLocation.placeholders[0..<4]),
                cardForElement: locationStackCard(element:))
            .padding()
            .frame(width: 375)
        )
    }

    func testCardListStackWithFooterButtonAccessory() {
        assertSnapshot(
            BPKCardList(
                title: "Popular right now",
                description: "Other travellers are loving these destinations. " +
                "Search flights, hotels and car hire and join them on the adventure.",
                layout: .stack(
                    accessory: .footerButton(
                        .init(
                            title: "Add item",
                            icon: .init(icon: .addCircle, position: .trailing),
                            accessibilityLabel: "Add item") {
                                print("Tap add button")
                        }
                    )
                ),
                initiallyShownCardsCount: 2,
                elements: Array(TestLocation.placeholders[0..<4]),
                cardForElement: locationStackCard(element:))
            .padding()
            .frame(width: 375)
        )
    }

    func testCardListStackWithExpandAccessory() {
        assertSnapshot(
            BPKCardList(
                title: "Popular right now",
                description: "Other travellers are loving these destinations. " +
                "Search flights, hotels and car hire and join them on the adventure.",
                layout: .stack(accessory: .expand(expandText: "Show more", collapseText: "Show less")),
                initiallyShownCardsCount: 2,
                elements: Array(TestLocation.placeholders[0..<4]),
                cardForElement: locationStackCard(element:))
            .padding()
            .frame(width: 375)
        )
    }
    
    func testCardListStackWithoutExpandAccessory() {
        assertSnapshot(
            BPKCardList(
                title: "Popular right now",
                description: "Other travellers are loving these destinations. " +
                "Search flights, hotels and car hire and join them on the adventure.",
                layout: .stack(accessory: .expand(expandText: "Show more", collapseText: "Show less")),
                initiallyShownCardsCount: 3,
                elements: Array(TestLocation.placeholders[0..<2]),
                cardForElement: locationStackCard(element:))
            .padding()
            .frame(width: 375)
        )
    }

    func testCardListStackWithSectionHeaderButton() {
        assertSnapshot(
            BPKCardList(
                title: "Popular right now",
                description: "Other travellers are loving these destinations. " +
                "Search flights, hotels and car hire and join them on the adventure.",
                layout: .stack(
                    accessory: .sectionHeaderButton(
                        .init(
                            icon: .addCircle,
                            accessibilityLabel: "Add item") {
                                print("Tap add button")
                        }
                    )
                ),
                initiallyShownCardsCount: 2,
                elements: Array(TestLocation.placeholders[0..<4]),
                cardForElement: locationStackCard(element:))
            .padding()
            .frame(width: 375)
        )
    }

    func testCardListStackWithExpandAccessoryAndSectionHeaderButton() {
        assertSnapshot(
            BPKCardList(
                title: "Popular right now",
                description: "Other travellers are loving these destinations. " +
                "Search flights, hotels and car hire and join them on the adventure.",
                layout: .stack(
                    accessory: .expand(
                        expandText: "Show more",
                        collapseText: "Show less",
                        sectionHeaderButton: .init(
                            icon: .addCircle,
                            accessibilityLabel: "Add item") {
                                print("Tap add button")
                        }
                    )
                ),
                initiallyShownCardsCount: 2,
                elements: Array(TestLocation.placeholders[0..<4]),
                cardForElement: locationStackCard(element:))
            .padding()
            .frame(width: 375)
        )
    }

    func testCardListStackWithExpandAccessoryAndSectionHeaderButtonAndLongTitleAndDescription() {
        assertSnapshot(
            BPKCardList(
                title: "Lorem ipsum dolor sit amet, consectetur adipiscing elit,"
                + " sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.",
                description: "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt"
                + "ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris"
                + "nisi ut aliquip ex ea commodo consequat.",
                layout: .stack(),
                initiallyShownCardsCount: 2,
                elements: Array(TestLocation.placeholders[0..<4]),
                cardForElement: locationStackCard(element:))
            .padding()
            .frame(width: 375)
        )
    }

    func testCardListTabletWithChipsAndPartialRow() {
        assertSnapshot(adaptiveList(count: 3, expanded: true).frame(width: 750))
    }

    func testCardListTabletCollapsed() {
        assertSnapshot(adaptiveList(count: 5, expanded: false).frame(width: 750))
    }

    func testCardListTabletEmptyWithChips() {
        assertSnapshot(adaptiveList(count: 0, expanded: true).frame(width: 750))
    }

    func testCardListTabletAccessibility() {
        let wasDynamicTypeEnabled = BPKFont.enableDynamicType
        BPKFont.setDynamicType(enabled: true)
        defer { BPKFont.setDynamicType(enabled: wasDynamicTypeEnabled) }
        assertSnapshot(
            adaptiveList(count: 3, expanded: true)
                .sizeCategory(.accessibilityExtraLarge)
                .frame(width: 750, height: 900, alignment: .top)
        )
    }

    func testCardListControlsChipRailScrollsEdgeToEdge() {
        let chips: [BPKSingleSelectChipGroup.ChipItem] = [
            "All", "Flights", "Hotels", "Car hire", "Saved", "Recent", "Upcoming"
        ].map { .init(text: $0) }

        func chipRail() -> some View {
            BPKSingleSelectChipGroup(chips: chips, selectedIndex: .constant(0), onItemClick: { _ in })
        }

        func cardList(scrolledToEnd: Bool) -> some View {
            BPKCardList(
                title: "Destinations",
                description: nil,
                layout: .stack(),
                elements: Array(TestLocation.placeholders.prefix(1))
            ) { location in
                BPKText(location.name)
            }
            .controlsContent {
                chipRail()
                    .contentMargins(.horizontal, BPKSpacing.base.value, for: .scrollContent)
            }
            .defaultScrollAnchor(scrolledToEnd ? .trailing : .leading)
        }

        assertSnapshot(
            VStack(alignment: .leading, spacing: .lg) {
                cardList(scrolledToEnd: false)
                cardList(scrolledToEnd: true)
            }
            .background(.surfaceHighlightColor)
            .frame(width: 375)
        )
    }

    private func adaptiveList(count: Int, expanded: Bool) -> some View {
        BPKCardList(
            title: "Destinations",
            description: nil,
            layout: .stack(accessory: .expand(expandText: "Show more", collapseText: "Show less")),
            initiallyShownCardsCount: 2,
            elements: Array(TestLocation.placeholders.prefix(count)),
            showingAllCards: .constant(expanded)
        ) { location in
            BPKCard {
                VStack(alignment: .leading, spacing: .sm) {
                    BPKText(location.name, style: .heading5)
                        .lineLimit(nil)
                    BPKText("Find your next destination", style: .bodyDefault)
                        .lineLimit(nil)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .useTwoColumnsWhenWide(true)
        .controlsContent {
            BPKSingleSelectChipGroup(
                chips: [.init(text: "All"), .init(text: "Saved")],
                selectedIndex: .constant(0),
                onItemClick: { _ in }
            )
            .contentMargins(.horizontal, BPKSpacing.base.value, for: .scrollContent)
        }
        .emptyContent {
            BPKButton("Find a destination", action: {})
                .stretchable()
        }
        .environment(\.horizontalSizeClass, .regular)
    }

    private func locationRailCard(element: TestLocation) -> some View {
        BPKSnippet(
            image: Image("dialog_image", bundle: TestsBundle.bundle),
            headline: element.name,
            bodyText: element.description,
            imageOrientation: .landscape)
    }

    private func locationStackCard(element: TestLocation) -> some View {
        BPKCard(padding: .none) {
            HStack {
                Image("dialog_image", bundle: TestsBundle.bundle)
                    .resizable()
                    .aspectRatio(1, contentMode: .fit)
                VStack(alignment: .leading) {
                    BPKText(element.name, style: .heading5)
                    BPKText("Flights・Hotels・Car hire", style: .footnote)
                        .foregroundColor(.coreAccentColor)
                }
                .padding(.base)
                Spacer()
            }
        }
        .frame(height: 88)
    }
}

private struct TestLocation: Identifiable {
    let id: Int
    let name: String
    let description: String?

    static let placeholders: [TestLocation] = [
        .init(
            id: 1,
            name: "Amsterdam",
            description: "Fall in love with this artistic metropolis by boat or foot."),
        .init(
            id: 2,
            name: "London",
            description: "Watch the city come alive in bloom as the warmer climes approach."),
        .init(
            id: 3,
            name: "Dublin",
            description: "Immerse yourself in the rich history and culture of the Irish capital."),
        .init(
            id: 4,
            name: "Paris",
            description: nil),
        .init(
            id: 5,
            name: "Mallorca",
            description: nil),
        .init(
            id: 6,
            name: "Alicante",
            description: nil),
        .init(
            id: 7,
            name: "Barcelona",
            description: nil),
        .init(
            id: 8,
            name: "Berlin",
            description: nil),
        .init(
            id: 9,
            name: "London",
            description: "Watch the city come alive in bloom as the warmer climes approach."),
        .init(
            id: 10,
            name: "Paris",
            description: nil),
        .init(
            id: 11,
            name: "Mallorca",
            description: nil),
        .init(
            id: 12,
            name: "Alicante",
            description: nil),
        .init(
            id: 13,
            name: "Barcelona",
            description: nil)
    ]
}
