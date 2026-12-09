//
//  Spill_AppUITests.swift
//  Spill AppUITests
//
//  Created by Ashutosh Bhatt on 19/11/26.
//

import XCTest

final class Spill_AppUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    // MARK: - Initial Screen
    func testRecordingViewDisplayInitialElements() {
        let title = app.staticTexts["brainDumpTitle"]
        let instruction = app.staticTexts["recordingInstruction"]
        let recordingButton = app.descendants(matching: .any)
            .matching(identifier: "recordingButton")
            .firstMatch
        
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        XCTAssertEqual(title.label, "BrainDump")
        XCTAssertTrue(instruction.exists)
        XCTAssertEqual(recordingButton.label, "Hold to record")
    }
    // MARK: - Recording Interaction
    func testRecordingButtonCanBePressedAndReleased() {
        let recordingButton = app.descendants(matching: .any)
            .matching(identifier: "recordingButton")
            .firstMatch
        
        XCTAssertTrue(recordingButton.exists)
        recordingButton.press(forDuration: 1.0)
        let nextViewTestItem = app.staticTexts["test-item"]
        XCTAssertTrue(nextViewTestItem.waitForExistence(timeout: 5))
        
        // The view should return to its initial state after release.
//        let instruction = app.staticTexts["recordingInstruction"]
//        XCTAssertTrue(instruction.exists)
//        
//        XCTAssertEqual(instruction.label, "Press and hold to speak")
//        XCTAssertTrue(
//            app.staticTexts["brainDumpTitle"].exists
//        )
    }
    @MainActor
    func testExample() throws {
        // UI tests must launch the application that they test.
        let app = XCUIApplication()
        app.launch()

        // Use XCTAssert and related functions to verify your tests produce the correct results.
        // XCUIAutomation Documentation
        // https://developer.apple.com/documentation/xcuiautomation
    }

    @MainActor
    func testLaunchPerformance() throws {
        // This measures how long it takes to launch your application.
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
