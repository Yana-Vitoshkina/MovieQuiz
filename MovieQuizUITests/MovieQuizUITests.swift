//
//  MovieQuizUITests.swift
//  MovieQuizUITests
//
//  Created by Yana Vitoshkina on 06.12.2026.
//

import XCTest

final class MovieQuizUITests: XCTestCase {
    // swiftlint:disable:next implicitly_unwrapped_optional
        var app: XCUIApplication!
        
        override func setUpWithError() throws {
            try super.setUpWithError()
            
            app = XCUIApplication()
            app.launch()
            
            continueAfterFailure = false
        }
        override func tearDownWithError() throws {
            try super.tearDownWithError()
            
            app.terminate()
            app = nil
        }
    
    private func findResultsAlert() -> XCUIElement {
        if app.alerts["Game results"].exists {
            return app.alerts["Game results"]
        }
        return app.sheets["Game results"]
    }

    
    func testYesButton() {
        sleep(3)
        
        let firstPoster = app.images["Poster"]
        let firstPosterData = firstPoster.screenshot().pngRepresentation
        
        app.buttons["Yes"].tap()
        sleep(3)
        
        let secondPoster = app.images["Poster"]
        let secondPosterData = secondPoster.screenshot().pngRepresentation
        
        XCTAssertNotEqual(firstPosterData, secondPosterData)
    }
    
    func testNoButton() {
        sleep(3)
        
        let firstPoster = app.images["Poster"]
        let firstPosterData = firstPoster.screenshot().pngRepresentation
        
        app.buttons["No"].tap()
        sleep(3)
        
        let secondPoster = app.images["Poster"]
        let secondPosterData = secondPoster.screenshot().pngRepresentation

        let indexLabel = app.staticTexts["Index"]
       
        XCTAssertNotEqual(firstPosterData, secondPosterData)
        XCTAssertEqual(indexLabel.label, "2/10")
    }
    
    func testGameFinish() {
        sleep(2)
        for i in 1...9 {
            app.buttons["No"].tap()
            
            let counter = app.staticTexts["\(i + 1)/10"]
            XCTAssertTrue(counter.waitForExistence(timeout: 30),
                                  "Счётчик не обновился до \(i + 1)/10")
        }

        app.buttons["No"].tap()
        sleep(2)

        let alert = findResultsAlert()
        XCTAssertTrue(alert.waitForExistence(timeout: 30), "Алерт результатов не появился")
        
        XCTAssertTrue(alert.staticTexts["Этот раунд окончен!"].exists)
            XCTAssertTrue(alert.buttons["Сыграть ещё раз"].exists)
    }

    func testAlertDismiss() {
        sleep(2)
        for i in 1...9 {
            app.buttons["No"].tap()
            
            let counter = app.staticTexts["\(i + 1)/10"]
            XCTAssertTrue(counter.waitForExistence(timeout: 30),
                                  "Счётчик не обновился до \(i + 1)/10")

        }
        
        app.buttons["No"].tap()
        sleep(2)
        
        let alert = findResultsAlert()
        XCTAssertTrue(alert.waitForExistence(timeout: 30))
        
        alert.buttons["Сыграть ещё раз"].tap()
        sleep(2)
        
        XCTAssertFalse(findResultsAlert().exists)
        XCTAssertTrue(app.staticTexts["Index"].label == "1/10")
    }
}
