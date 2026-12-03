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

import XCTest
import SwiftUI
@testable import Backpack_SwiftUI

class BPKSegmentedControlTests: XCTestCase {
    private func assertWidths(
        _ actual: [CGFloat],
        equalTo expected: [CGFloat],
        accuracy: CGFloat = 0.001,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertEqual(actual.count, expected.count, file: file, line: line)
        for (actualWidth, expectedWidth) in zip(actual, expected) {
            XCTAssertEqual(actualWidth, expectedWidth, accuracy: accuracy, file: file, line: line)
        }
    }

    func test_equalWidthSegments_whenAllLabelsFit() {
        let widths = SegmentedControlLayout.distributeWidths(
            [40, 60, 50],
            availableWidth: 180
        )

        assertWidths(widths, equalTo: [60, 60, 60])
    }

    func test_longLabelReceivesAdditionalWidth_whenAllLabelsFit() {
        let widths = SegmentedControlLayout.distributeWidths(
            [100, 30, 20],
            availableWidth: 180
        )

        assertWidths(widths, equalTo: [92, 44, 44])
        XCTAssertTrue(widths.allSatisfy { $0 >= 44 })
        XCTAssertEqual(widths.reduce(0, +), 180)
    }

    func test_twoLongLabelsReceiveAdditionalWidth_whenBothFit() {
        let widths = SegmentedControlLayout.distributeWidths(
            [110, 100, 30],
            availableWidth: 300
        )

        assertWidths(widths, equalTo: [130, 120, 50])
        XCTAssertEqual(widths.reduce(0, +), 300)
    }

    func test_segmentsRemainWithinAvailableWidth_whenLabelsCannotAllFit() {
        let widths = SegmentedControlLayout.distributeWidths(
            [100, 50, 40],
            availableWidth: 150
        )

        assertWidths(widths, equalTo: [50, 50, 50])
    }

    func test_twoLongLabelsRemainBounded_whenTheyCannotBothFit() {
        let widths = SegmentedControlLayout.distributeWidths(
            [180, 160, 30],
            availableWidth: 240
        )

        assertWidths(widths, equalTo: [80, 80, 80])
        XCTAssertLessThanOrEqual(widths.reduce(0, +), 240)
    }

    func test_segmentsHaveMinimumTapTargetWidth_whenSpaceAllows() {
        let widths = SegmentedControlLayout.distributeWidths(
            [150, 10, 10],
            availableWidth: 220
        )

        assertWidths(widths, equalTo: [132, 44, 44])
        XCTAssertTrue(widths.allSatisfy { $0 >= 44 })
        XCTAssertEqual(widths.reduce(0, +), 220)
    }

    func test_segmentsUseEqualFallback_whenMinimumTapTargetsCannotFit() {
        let widths = SegmentedControlLayout.distributeWidths(
            [100, 20, 20],
            availableWidth: 120
        )

        assertWidths(widths, equalTo: [40, 40, 40])
    }

    func test_twoLongLabels_areNotTruncated_whenTheyFit() {
        assertSnapshot(
            BPKSegmentedControl(
                items: ["Heen- en terugvlucht", "Enkele reis", "Meerdere steden"],
                selectedIndex: .constant(0),
                accessibilityLabel: "bpk_segmented_control_long_labels"
            )
            .frame(width: 375)
        )
    }

    func test_arabicLabels_areNotTruncated_whenTheyFit() {
        assertSnapshot(
            BPKSegmentedControl(
                items: ["ذهاب وعودة", "ذهاب فقط", "مدن متعددة أو رحلة"],
                selectedIndex: .constant(2),
                accessibilityLabel: "bpk_segmented_control_arabic_labels"
            )
            .frame(width: 375)
            .environment(\.layoutDirection, .rightToLeft)
        )
    }

    func test_boundaryWidth_keepsAllocationStable_whenFirstTabIsSelected() {
        assertSnapshot(
            BPKSegmentedControl(
                items: ["Long label", "Short", "Short"],
                selectedIndex: .constant(0),
                accessibilityLabel: "bpk_segmented_control_boundary_first"
            )
            .frame(width: 222)
        )
    }

    func test_boundaryWidth_keepsAllocationStable_whenMiddleTabIsSelected() {
        assertSnapshot(
            BPKSegmentedControl(
                items: ["Long label", "Short", "Short"],
                selectedIndex: .constant(1),
                accessibilityLabel: "bpk_segmented_control_boundary_middle"
            )
            .frame(width: 222)
        )
    }

    func test_firstSegmentSelected() {
        assertSnapshot(
            BPKSegmentedControl(
                items: ["One", "Two", "Three"],
                selectedIndex: .constant(0),
                accessibilityLabel: "bpk_segmented_control_example",
                style: .defaultStyle)
            .frame(width: 200)
        )
    }
    
    func test_firstSegmentSelectedSurfaceContrastStyle() {
        assertSnapshot(
            BPKSegmentedControl(
                items: ["One", "Two", "Three"],
                selectedIndex: .constant(0),
                accessibilityLabel: "bpk_segmented_control_example",
                style: .surfaceContrastStyle)
            .background(.surfaceContrastColor)
            .frame(width: 200)
        )
    }
    
    func test_accessibility() {
        let segmentedControl = BPKSegmentedControl(
            items: ["One", "Two", "Three"],
            selectedIndex: .constant(0),
            accessibilityLabel: "bpk_segmented_control_example"
        )
        .frame(width: 200)
        assertA11ySnapshot(segmentedControl)

    }
}
