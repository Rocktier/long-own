import XCTest

/// Smoke coverage of the three main tabs before every release build.
@MainActor
final class SimulatorCoverageUITests: XCTestCase {
    private let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testAllTabsReachable() {
        app.launchArguments = [
            "-uiTestSeed",
            "-AppleLanguages", "(en)", "-AppleLocale", "en_US",
        ]
        app.launch()

        for identifier in ["tab.items", "tab.insights", "tab.settings"] {
            let tab = app.buttons[identifier]
            XCTAssertTrue(tab.waitForExistence(timeout: 15), "\(identifier) missing")
            XCTAssertTrue(tab.isHittable, "\(identifier) not hittable")
            tab.tap()
        }
        XCTAssertEqual(app.state, .runningForeground)
    }
}
