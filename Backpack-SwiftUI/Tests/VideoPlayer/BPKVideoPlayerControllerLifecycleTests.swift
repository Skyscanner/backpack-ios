/*
 * Backpack - Skyscanner's Design System
 *
 * Copyright © 2026 Skyscanner Ltd. All rights reserved.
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

import AVFoundation
import UIKit
import XCTest
@testable import Backpack_SwiftUI

@MainActor
final class BPKVideoPlayerControllerLifecycleTests: XCTestCase {

    // MARK: - Resume

    func test_givenPlaying_whenBackgroundedThenActivated_resumesPlayback() async {
        // Given
        let nc = NotificationCenter()
        let sut = await makeSUT(notificationCenter: nc, state: .playing)

        // When
        await post(UIScene.didEnterBackgroundNotification, on: nc)

        // Then
        XCTAssertEqual(sut.player.rate, 0)
        XCTAssertTrue(sut.testOnly_wasPlayingBeforeBackground)

        // When
        await post(UIScene.didActivateNotification, on: nc)

        // Then
        XCTAssertEqual(sut.player.rate, 1)
        XCTAssertFalse(sut.testOnly_wasPlayingBeforeBackground)
    }

    func test_givenBuffering_whenBackgroundedThenActivated_resumesPlayback() async {
        // Given
        let nc = NotificationCenter()
        let sut = await makeSUT(notificationCenter: nc, state: .buffering)

        // When
        await post(UIScene.didEnterBackgroundNotification, on: nc)
        await post(UIScene.didActivateNotification, on: nc)

        // Then
        XCTAssertEqual(sut.player.rate, 1)
    }

    // MARK: - Does not resume

    func test_givenPausedExplicitly_whenBackgroundedThenActivated_staysPaused() async {
        // Given
        let nc = NotificationCenter()
        let sut = await makeSUT(notificationCenter: nc, state: .playing)
        sut.pause()

        // When
        await post(UIScene.didEnterBackgroundNotification, on: nc)
        await post(UIScene.didActivateNotification, on: nc)

        // Then
        XCTAssertEqual(sut.player.rate, 0)
        XCTAssertTrue(sut.testOnly_hasExplicitPauseRequest)
    }

    func test_givenAutoPlayDisabledAndNeverStarted_whenActivated_staysIdle() async {
        // Given
        let nc = NotificationCenter()
        let sut = await makeSUT(notificationCenter: nc, state: .readyToPlay)

        // When
        await post(UIScene.didEnterBackgroundNotification, on: nc)
        await post(UIScene.didActivateNotification, on: nc)

        // Then
        XCTAssertEqual(sut.player.rate, 0)
    }

    func test_givenPaused_whenActivatedWithoutBackgrounding_staysPaused() async {
        // Given
        let nc = NotificationCenter()
        let sut = await makeSUT(notificationCenter: nc, state: .playing)
        sut.pause()

        // When
        await post(UIScene.didActivateNotification, on: nc)

        // Then
        XCTAssertEqual(sut.player.rate, 0)
    }

    func test_givenBackgroundedTwiceWhilePlaying_whenActivated_stillResumes() async {
        // Given
        let nc = NotificationCenter()
        let sut = await makeSUT(notificationCenter: nc, state: .playing)

        // When
        await post(UIScene.didEnterBackgroundNotification, on: nc)
        await post(UIScene.didEnterBackgroundNotification, on: nc)
        await post(UIScene.didActivateNotification, on: nc)

        // Then
        XCTAssertEqual(sut.player.rate, 1)
    }

    func test_givenResumed_whenActivatedAgain_doesNotRestartAfterAppPause() async {
        // Given
        let nc = NotificationCenter()
        let sut = await makeSUT(notificationCenter: nc, state: .playing)
        await post(UIScene.didEnterBackgroundNotification, on: nc)
        await post(UIScene.didActivateNotification, on: nc)

        // When
        sut.pause()
        await post(UIScene.didActivateNotification, on: nc)

        // Then
        XCTAssertEqual(sut.player.rate, 0)
    }

    // MARK: - Background pause is not an explicit pause

    func test_whenBackgrounded_doesNotMarkExplicitPause() async {
        // Given
        let nc = NotificationCenter()
        let sut = await makeSUT(notificationCenter: nc, state: .playing)

        // When
        await post(UIScene.didEnterBackgroundNotification, on: nc)

        // Then
        XCTAssertEqual(sut.player.rate, 0)
        XCTAssertFalse(sut.testOnly_hasExplicitPauseRequest)
    }

    // MARK: - Helpers

    /// Block observers registered with `queue: .main` run asynchronously on the main queue.
    /// Enqueuing a continuation behind them guarantees they have been delivered.
    private func post(_ name: Notification.Name, on notificationCenter: NotificationCenter) async {
        notificationCenter.post(name: name, object: nil)
        await withCheckedContinuation { continuation in
            OperationQueue.main.addOperation { continuation.resume() }
        }
    }

    /// Lets the KVO callbacks queued by `init` settle before the state is forced,
    /// otherwise they would overwrite it with `.loading`.
    private func makeSUT(
        notificationCenter: NotificationCenter,
        state: BPKVideoPlayerState
    ) async -> BPKVideoPlayerController {
        let sut = makeController(notificationCenter: notificationCenter)
        await withCheckedContinuation { continuation in
            DispatchQueue.main.async { continuation.resume() }
        }
        sut.testOnly_setState(state)
        return sut
    }

    private func makeController(notificationCenter: NotificationCenter) -> BPKVideoPlayerController {
        BPKVideoPlayerController(
            url: URL(string: "data:video/mp4,stub")!,
            autoPlay: false,
            loop: false,
            loadTimeout: 0,
            periodicTimeObserver: LifecycleTestNoOpTimeObserver(),
            durationProvider: { _ in nil },
            notificationCenter: notificationCenter,
            audioSession: LifecycleTestAudioSessionStub()
        )
    }
}

// MARK: - Private stubs

private final class LifecycleTestNoOpTimeObserver: BPKVideoPlayerPeriodicTimeObserving {
    func addPeriodicTimeObserver(
        to player: AVPlayer,
        interval: CMTime,
        queue: DispatchQueue,
        using callback: @escaping (CMTime) -> Void
    ) -> Any { NSObject() }

    func removePeriodicTimeObserver(_ token: Any, from player: AVPlayer) {}
}

private final class LifecycleTestAudioSessionStub: BPKVideoPlayerAudioSessionManaging {
    func setCategory(
        _ category: AVAudioSession.Category,
        mode: AVAudioSession.Mode,
        options: AVAudioSession.CategoryOptions
    ) throws {}

    func setActive(_ active: Bool, options: AVAudioSession.SetActiveOptions) throws {}
}
