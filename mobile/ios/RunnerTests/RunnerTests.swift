import UIKit
import XCTest

class RunnerTests: XCTestCase {
  @MainActor
  func testScreenStaysAwakeInForeground() throws {
    let application = UIApplication.shared
    let scene = try XCTUnwrap(application.connectedScenes.first as? UIWindowScene)
    let delegate = try XCTUnwrap(scene.delegate)
    let previousValue = application.isIdleTimerDisabled
    defer { application.isIdleTimerDisabled = previousValue }

    delegate.sceneDidBecomeActive?(scene)
    XCTAssertTrue(application.isIdleTimerDisabled)

    delegate.sceneDidEnterBackground?(scene)
    XCTAssertFalse(application.isIdleTimerDisabled)

    delegate.sceneDidBecomeActive?(scene)
    XCTAssertTrue(application.isIdleTimerDisabled)
  }
}
