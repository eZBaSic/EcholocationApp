//
//  EcholocationAppUITests.swift
//  EcholocationAppUITests
//
//  Created by Ezekiel James Diloy on 11/5/25.
//

import XCTest

final class EcholocationAppUITests: XCTestCase {

    override func setUpWithError() throws {

        continueAfterFailure = false

    }

    override func tearDownWithError() throws {
    }

    @MainActor
    func testExample() throws {
        let app = XCUIApplication()
        app.launch()

    }

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
