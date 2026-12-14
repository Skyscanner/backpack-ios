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
@testable import Backpack_SwiftUI

class BPKBadgeRoundedTests: XCTestCase {
    private let styles: [BPKBadgeRounded.Style] = [.inverse, .loyalty]

    private func testView(icon: BPKIcon? = nil) -> some View {
        VStack(spacing: .md) {
            ForEach(styles, id: \.self) { style in
                BPKBadgeRounded("£80", icon: icon)
                    .badgeRoundedStyle(style)
            }
        }
        .padding(.md)
        .background(BPKColor.canvasContrastColor)
    }

    func test_allBadgesWithoutIcon() {
        assertSnapshot(testView())
    }

    func test_allBadgesWithIcon() {
        assertSnapshot(testView(icon: .trendDown))
    }

    func test_longText() {
        assertSnapshot(
            VStack(spacing: .md) {
                BPKBadgeRounded("Earn 1,250 loyalty points on this booking", icon: .trendDown)
                    .badgeRoundedStyle(.loyalty)
            }
            .frame(width: 375)
            .padding(.md)
            .background(BPKColor.canvasContrastColor)
        )
    }

    func test_accessibility() {
        let badge = BPKBadgeRounded("£80", icon: .trendDown)
            .badgeRoundedStyle(.loyalty)
        assertA11ySnapshot(badge)
    }
}
