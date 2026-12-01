import XCTest

/// Screenshots of every Showcase tab in light and dark mode, attached to the test results for the store and for review.
final class ScreenshotTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    func testLight() {
        shoot("light")
    }

    func testDark() {
        shoot("dark")
    }

    private func shoot(_ scheme: String) {
        let app = XCUIApplication()
        app.launchArguments = ["-demo", "YES", "-demoScheme", scheme, "-language", "en"]
        app.launch()
        let tabs = app.tabBars.buttons
        XCTAssertTrue(tabs.firstMatch.waitForExistence(timeout: 30))
        for index in 0..<tabs.count {
            tabs.element(boundBy: index).tap()
            Thread.sleep(forTimeInterval: 1)
            let attachment = XCTAttachment(screenshot: app.screenshot())
            attachment.name = String(format: "%02d-%@", index + 1, scheme)
            attachment.lifetime = .keepAlways
            add(attachment)
        }
    }
}
