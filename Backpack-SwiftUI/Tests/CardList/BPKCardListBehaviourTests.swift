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
import SwiftUI
import Backpack_SwiftUI

@MainActor
final class BPKCardListBehaviourTests: XCTestCase {
    func test_givenWideOptIn_whenSizeClassChanges_thenColumnsAdaptWithoutDroppingOddCard() async throws {
        let model = CardListTestModel()
        model.expanded = true
        let fixture = await host(model: model, adaptive: true)
        defer { dismiss(fixture) }
        let compact = try frames(model)
        XCTAssertGreaterThan(compact[1].minY, compact[0].minY)

        model.sizeClass = .regular
        await waitForFrames(model, in: fixture) { $0.count == 3 && $0["card-0"]?.minY == $0["card-1"]?.minY }
        let regular = try frames(model)
        XCTAssertEqual(regular[0].minY, regular[1].minY, accuracy: 1)
        XCTAssertEqual(regular[0].width, regular[1].width, accuracy: 1)
        XCTAssertEqual(regular[0].width, regular[2].width, accuracy: 1)
        XCTAssertGreaterThan(regular[2].minY, regular[0].minY)
        XCTAssertTrue(model.expanded)

        model.sizeClass = .compact
        await waitForFrames(model, in: fixture) { ($0["card-1"]?.minY ?? 0) > ($0["card-0"]?.minY ?? 0) }
        XCTAssertGreaterThan(try frames(model)[1].minY, try frames(model)[0].minY)
    }

    func test_givenStatefulCards_whenSizeClassChanges_thenStateIsPreserved() async {
        let model = CardListTestModel()
        model.expanded = true
        let fixture = await host(model: model, adaptive: true)
        defer { dismiss(fixture) }
        let initialState = model.measurements.compactMapValues(\.stateID)
        XCTAssertEqual(initialState.count, 3)

        model.sizeClass = .regular
        await waitForFrames(model, in: fixture) { $0.count == 3 && $0["card-0"]?.minY == $0["card-1"]?.minY }
        XCTAssertEqual(model.measurements.compactMapValues(\.stateID), initialState)

        model.sizeClass = .compact
        await waitForFrames(model, in: fixture) { ($0["card-1"]?.minY ?? 0) > ($0["card-0"]?.minY ?? 0) }
        XCTAssertEqual(model.measurements.compactMapValues(\.stateID), initialState)
    }

    func test_givenDefaultOrFalseOptIn_whenRegular_thenUsesOneColumn() async throws {
        for adaptive: Bool? in [nil, false] {
            let model = CardListTestModel()
            model.sizeClass = .regular
            let fixture = await host(model: model, adaptive: adaptive)
            defer { dismiss(fixture) }
            let cards = try frames(model, count: 2)
            XCTAssertGreaterThan(cards[1].minY, cards[0].minY)
        }
    }

    func test_givenExpandedList_whenEmptyThenPopulated_thenBindingAndControlsSurvive() async throws {
        let model = CardListTestModel()
        let fixture = await host(model: model, adaptive: true, controls: true, empty: true)
        defer { dismiss(fixture) }
        XCTAssertNil(model.frames["card-2"])
        model.expanded = true
        await waitForFrames(model, in: fixture) { $0["card-2"] != nil }
        XCTAssertEqual(try frames(model).count, 3)

        model.count = 0
        model.sizeClass = .regular
        await waitForFrames(model, in: fixture) { Set($0.keys) == ["controls", "empty"] }
        XCTAssertNotNil(model.frames["controls"])
        XCTAssertNotNil(model.frames["empty"])
        XCTAssertFalse(model.frames.keys.contains { $0.hasPrefix("card-") })
        XCTAssertTrue(model.expanded)

        model.count = 3
        await waitForFrames(model, in: fixture) { $0["card-2"] != nil && $0["empty"] == nil }
        XCTAssertEqual(try frames(model).count, 3)
        XCTAssertNil(model.frames["empty"])
        XCTAssertTrue(model.expanded)
    }

    func test_givenIndependentSlots_whenEmpty_thenOnlySuppliedSlotsRender() async {
        for controls in [false, true] {
            for empty in [false, true] {
                let model = CardListTestModel()
                model.count = 0
                let fixture = await host(model: model, controls: controls, empty: empty)
                defer { dismiss(fixture) }
                XCTAssertEqual(model.frames["controls"] != nil, controls)
                XCTAssertEqual(model.frames["empty"] != nil, empty)
                XCTAssertFalse(model.frames.keys.contains { $0.hasPrefix("card-") })
            }
        }
    }

    func test_givenTwoColumns_whenOnlyOneCard_thenRetainsHalfWidth() async throws {
        let model = CardListTestModel()
        model.sizeClass = .regular
        model.expanded = true
        let fixture = await host(model: model, adaptive: true)
        defer { dismiss(fixture) }
        let columnWidth = try frames(model)[0].width
        model.count = 1
        await waitForFrames(model, in: fixture) { Set($0.keys) == ["card-0"] }
        XCTAssertEqual(try frames(model, count: 1)[0].width, columnWidth, accuracy: 1)
    }

    func test_givenRail_whenWideOptInEnabled_thenSingleCardStillFillsWidth() async throws {
        let model = CardListTestModel()
        model.sizeClass = .regular
        model.count = 1
        let fixture = await host(model: model, adaptive: true, layout: .rail())
        defer { dismiss(fixture) }
        XCTAssertEqual(try frames(model, count: 1)[0].width, 600 - 2 * BPKSpacing.base.value, accuracy: 1)
    }

    func test_givenNoWidthProposal_whenStacked_thenListIsAsWideAsWidestCard() async throws {
        let model = CardListTestModel()
        model.expanded = true
        let fixture = await host(model: model, intrinsicWidth: true)
        defer { dismiss(fixture) }
        let cards = try frames(model)
        let list = try XCTUnwrap(model.frames["list"])
        XCTAssertGreaterThan(cards[1].width, cards[0].width)
        XCTAssertEqual(list.width, cards[1].width + 2 * BPKSpacing.base.value, accuracy: 1)
    }

    func test_givenNoWidthProposal_whenTwoColumns_thenEachColumnIsAsWideAsWidestCard() async throws {
        let model = CardListTestModel()
        model.expanded = true
        model.sizeClass = .regular
        let fixture = await host(model: model, adaptive: true, intrinsicWidth: true)
        defer { dismiss(fixture) }
        let cards = try frames(model)
        let list = try XCTUnwrap(model.frames["list"])
        let spacing = BPKSpacing.base.value
        XCTAssertEqual(cards[0].minY, cards[1].minY, accuracy: 1)
        XCTAssertEqual(cards[1].minX - cards[0].minX, cards[1].width + spacing, accuracy: 1)
        XCTAssertEqual(list.width, 2 * cards[1].width + spacing + 2 * spacing, accuracy: 1)
    }

    private func frames(_ model: CardListTestModel, count: Int = 3) throws -> [CGRect] {
        try (0..<count).map { try XCTUnwrap(model.frames["card-\($0)"]) }
    }

    private func host(
        model: CardListTestModel,
        adaptive: Bool? = nil,
        controls: Bool = false,
        empty: Bool = false,
        intrinsicWidth: Bool = false,
        layout: BPKCardListLayout = .stack(accessory: .expand(expandText: "More", collapseText: "Less"))
    ) async -> UIWindow {
        let view = CardListTestFixture(
            model: model, adaptive: adaptive, controls: controls, empty: empty,
            intrinsicWidth: intrinsicWidth, layout: layout
        )
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 600, height: 900))
        window.rootViewController = UIHostingController(rootView: view)
        window.makeKeyAndVisible()
        let cardCount: Int
        switch layout {
        case .rail: cardCount = model.count
        case .stack: cardCount = model.expanded ? model.count : min(2, model.count)
        }
        var expectedKeys = Set((0..<cardCount).map { "card-\($0)" })
        if controls { expectedKeys.insert("controls") }
        if empty && model.count == 0 { expectedKeys.insert("empty") }
        if intrinsicWidth { expectedKeys.insert("list") }
        await waitForFrames(model, in: window) { Set($0.keys) == expectedKeys }
        return window
    }

    private func dismiss(_ window: UIWindow) {
        window.isHidden = true
        window.rootViewController = nil
    }

    private func waitForFrames(
        _ model: CardListTestModel,
        in window: UIWindow,
        file: StaticString = #filePath,
        line: UInt = #line,
        matching predicate: @escaping ([String: CGRect]) -> Bool
    ) async {
        let updated = expectation(description: "Card list has the expected layout")
        var matched = false
        let checkFrames = {
            if !matched && predicate(model.frames) {
                matched = true
                updated.fulfill()
            }
        }
        model.onFramesChange = checkFrames
        defer { model.onFramesChange = nil }
        window.rootViewController?.view.layoutIfNeeded()
        checkFrames()
        let result = await XCTWaiter.fulfillment(of: [updated], timeout: 3)
        XCTAssertEqual(result, .completed, file: file, line: line)
    }
}

private final class CardListTestModel: ObservableObject {
    @Published var count = 3
    @Published var expanded = false
    @Published var sizeClass = UserInterfaceSizeClass.compact
    var measurements: [String: CardListMeasurement] = [:] {
        didSet { onFramesChange?() }
    }
    var frames: [String: CGRect] { measurements.mapValues(\.frame) }
    var onFramesChange: (() -> Void)?
}

private struct CardListTestElement: Identifiable {
    let id: Int
}

private struct CardListTestFixture: View {
    @ObservedObject var model: CardListTestModel
    let adaptive: Bool?
    let controls: Bool
    let empty: Bool
    let intrinsicWidth: Bool
    let layout: BPKCardListLayout

    var body: some View {
        sizedList
            .environment(\.horizontalSizeClass, model.sizeClass)
            .onPreferenceChange(CardListFramesKey.self) { model.measurements = $0 }
    }

    @ViewBuilder private var sizedList: some View {
        if intrinsicWidth {
            configuredList
                .fixedSize(horizontal: true, vertical: false)
                .captureCardListFrame("list")
        } else {
            configuredList
        }
    }

    private var configuredList: some View {
        var list = BPKCardList(
            title: "Destinations", description: nil, layout: layout,
            initiallyShownCardsCount: 2,
            elements: (0..<model.count).map { CardListTestElement(id: $0) },
            showingAllCards: $model.expanded
        ) { element in
            if intrinsicWidth {
                BPKText(element.id == 1 ? "A much longer recent search card title" : "Card \(element.id)")
                    .captureCardListFrame("card-\(element.id)")
            } else {
                CardListStatefulTestCard(id: element.id)
            }
        }
        if let adaptive { list = list.useTwoColumnsWhenWide(adaptive) }
        if controls { list = list.controlsContent { BPKText("Filter").captureCardListFrame("controls") } }
        if empty { list = list.emptyContent { BPKText("No results").captureCardListFrame("empty") } }
        return list
    }
}

private struct CardListStatefulTestCard: View {
    let id: Int
    @State private var stateID = UUID()

    var body: some View {
        BPKText("Card \(id)")
            .frame(maxWidth: .infinity)
            .captureCardListFrame("card-\(id)", stateID: stateID)
    }
}

private struct CardListMeasurement: Equatable {
    let frame: CGRect
    let stateID: UUID?
}

private struct CardListFramesKey: PreferenceKey {
    static var defaultValue: [String: CardListMeasurement] = [:]
    static func reduce(value: inout [String: CardListMeasurement], nextValue: () -> [String: CardListMeasurement]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

private extension View {
    func captureCardListFrame(_ name: String, stateID: UUID? = nil) -> some View {
        background(GeometryReader { proxy in
            Color.clear.preference(
                key: CardListFramesKey.self,
                value: [name: CardListMeasurement(frame: proxy.frame(in: .global), stateID: stateID)]
            )
        })
    }
}
