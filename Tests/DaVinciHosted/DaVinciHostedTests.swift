import XCTest

@MainActor
final class DaVinciHostedTests: XCTestCase {
    func testLocaleChangesOnTheMountedControls() {
        let app = launch("--locale")
        let english = app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", "Segmented control"))
        let spanish = app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", "Control segmentado"))

        XCTAssertTrue(english.firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Day"].isSelected)
        app.buttons["Week"].tap()
        XCTAssertTrue(app.buttons["Week"].isSelected)
        assertLabels(["Clear text", "Loading", "Progress", "Toggle", "Placeholder image"], in: app)
        assertValue("Loading", for: "Save", in: app)
        assertValue("Loading", for: "Add", in: app)
        assertValue("Loading", for: "Sync", in: app)
        assertValue("Selected", for: "Plan", in: app)
        assertValue("Off", for: "Toggle", in: app)

        app.buttons["Change language"].tap()

        XCTAssertTrue(spanish.firstMatch.waitForExistence(timeout: 5))
        XCTAssertFalse(english.firstMatch.exists)
        XCTAssertTrue(app.buttons["Week"].isSelected)
        assertLabels(["Borrar texto", "Cargando", "Progreso", "Interruptor", "Imagen provisional"], in: app)
        assertValue("Cargando", for: "Save", in: app)
        assertValue("Cargando", for: "Add", in: app)
        assertValue("Cargando", for: "Sync", in: app)
        assertValue("Seleccionado", for: "Plan", in: app)
        assertValue("Desactivado", for: "Interruptor", in: app)
        app.buttons["Borrar texto"].tap()
        XCTAssertTrue(app.buttons["Borrar texto"].waitForNonExistence(timeout: 5))
    }

    func testSmallIconButtonReceivesTapsInTheUnpaintedCorners() {
        let app = launch("--icon")
        let button = app.buttons["Add"]
        XCTAssertTrue(button.waitForExistence(timeout: 5))
        XCTAssertGreaterThanOrEqual(button.frame.width, 44)
        XCTAssertGreaterThanOrEqual(button.frame.height, 44)

        let center = button.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let corners = [
            CGVector(dx: -20, dy: -20), CGVector(dx: 20, dy: -20),
            CGVector(dx: -20, dy: 20), CGVector(dx: 20, dy: 20)
        ]
        for (index, corner) in corners.enumerated() {
            center.withOffset(corner).tap()
            XCTAssertEqual(app.staticTexts["tap-count"].label, "Taps: \(index + 1)")
        }

        // Well clear of the tolerance iOS itself adds around a button.
        center.withOffset(CGVector(dx: 80, dy: 0)).tap()
        for title in ["Disabled", "Busy"] {
            let inactive = app.buttons[title]
            XCTAssertFalse(inactive.isEnabled)
            inactive.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
        XCTAssertEqual(app.staticTexts["tap-count"].label, "Taps: 4")
    }

    func testResizesTheSameViewport() {
        assertLiveResize(in: launch())
    }

    func testResizesWithRightToLeftLayoutAndLargeText() {
        assertLiveResize(in: launch("--rtl-large"), rightToLeft: true)
    }

    private func launch(_ arguments: String...) -> XCUIApplication {
        let app = XCUIApplication()
        continueAfterFailure = false
        app.launchArguments = arguments
        app.launch()
        return app
    }

    private func assertLiveResize(in app: XCUIApplication, rightToLeft: Bool = false) {
        let state = app.staticTexts["viewport-state"]
        XCTAssertTrue(state.waitForExistence(timeout: 5))
        app.buttons["Week"].tap()
        XCTAssertEqual(state.label, "Selection: 1, actions: 0")

        let wideRow = assertLayout(in: app, width: 320)
        app.buttons["Narrow"].tap()
        let narrowRow = assertLayout(in: app, width: 180)
        let firstSegment = app.buttons["Day"].frame.midX
        let lastSegment = app.buttons["Month"].frame.midX
        XCTAssertEqual(firstSegment > lastSegment, rightToLeft)
        XCTAssertGreaterThanOrEqual(narrowRow, wideRow)
        XCTAssertEqual(state.label, "Selection: 1, actions: 0")
        XCTAssertTrue(app.buttons["Week"].isSelected)
        app.buttons["Continue"].tap()
        app.buttons["Settings"].tap()
        XCTAssertEqual(state.label, "Selection: 1, actions: 2")

        app.buttons["Medium"].tap()
        _ = assertLayout(in: app, width: 250)
        app.buttons["Month"].tap()
        app.buttons["Wide"].tap()
        XCTAssertEqual(assertLayout(in: app, width: 320), wideRow)
        XCTAssertEqual(state.label, "Selection: 2, actions: 2")
        XCTAssertTrue(app.buttons["Month"].isSelected)
    }

    private func assertLayout(in app: XCUIApplication, width: Int) -> Int {
        var rowHeight = 0
        for component in ["button", "row", "segments", "image"] {
            let size = app.staticTexts["size-\(component)"]
            let predicate = NSPredicate(format: "label BEGINSWITH %@", "\(width)×")
            let expectation = XCTNSPredicateExpectation(predicate: predicate, object: size)
            XCTAssertEqual(XCTWaiter.wait(for: [expectation], timeout: 5), .completed, component)
            let height = Int(size.label.split(separator: "×").last ?? "") ?? 0
            // Regular buttons keep their 1.x height, just under 44 pt.
            XCTAssertGreaterThanOrEqual(height, component == "button" ? 43 : 44, component)
            if component == "image" { XCTAssertEqual(height, 72) }
            if component == "row" { rowHeight = height }
        }

        let segments = ["Day", "Week", "Month"].map { app.buttons[$0].frame }.sorted { $0.minX < $1.minX }
        for segment in segments { XCTAssertGreaterThan(segment.width, 0) }
        XCTAssertLessThanOrEqual(segments[0].maxX, segments[1].minX + 1)
        XCTAssertLessThanOrEqual(segments[1].maxX, segments[2].minX + 1)
        XCTAssertLessThanOrEqual(segments[2].maxX - segments[0].minX, CGFloat(width) + 1)
        return rowHeight
    }

    private func assertLabels(_ labels: [String], in app: XCUIApplication) {
        for label in labels {
            let matches = app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", label))
            XCTAssertTrue(matches.firstMatch.exists, label)
        }
    }

    private func assertValue(_ value: String, for label: String, in app: XCUIApplication) {
        let predicate = NSPredicate(format: "label == %@ AND value == %@", label, value)
        XCTAssertTrue(app.descendants(matching: .any).matching(predicate).firstMatch.exists, label)
    }
}
