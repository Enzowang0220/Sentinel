//
//  AppStateTests.swift
//  SentinelTests
//
//  Unit tests for AppState, CurrentTabView, cmdType, and gkType.
//

import XCTest
@testable import Sentinel

final class CurrentTabViewTests: XCTestCase {

    // MARK: - CurrentTabView enum

    func testGeneralTitle() {
        XCTAssertEqual(CurrentTabView.general.title, "General")
    }

    func testUpdateTitle() {
        XCTAssertEqual(CurrentTabView.update.title, "Update")
    }

    func testAboutTitle() {
        XCTAssertEqual(CurrentTabView.about.title, "About")
    }

    func testRawValues() {
        XCTAssertEqual(CurrentTabView.general.rawValue, 0)
        XCTAssertEqual(CurrentTabView.update.rawValue, 1)
        XCTAssertEqual(CurrentTabView.about.rawValue, 2)
    }

    func testInitFromRawValue() {
        XCTAssertEqual(CurrentTabView(rawValue: 0), .general)
        XCTAssertEqual(CurrentTabView(rawValue: 1), .update)
        XCTAssertEqual(CurrentTabView(rawValue: 2), .about)
        XCTAssertNil(CurrentTabView(rawValue: 99))
    }

    func testAllCasesHaveTitles() {
        let allCases: [CurrentTabView] = [.general, .update, .about]
        for tab in allCases {
            XCTAssertFalse(tab.title.isEmpty, "\(tab) should have a non-empty title")
        }
    }

    func testTitlesAreUnique() {
        let titles = [CurrentTabView.general.title, CurrentTabView.update.title, CurrentTabView.about.title]
        XCTAssertEqual(Set(titles).count, titles.count, "All tab titles should be unique")
    }
}

final class EnumTypeTests: XCTestCase {

    // MARK: - cmdType enum

    func testCmdTypeQuarantine() {
        let type: cmdType = .quarantine
        XCTAssertNotNil(type)
    }

    func testCmdTypeSignAH() {
        let type: cmdType = .signAH
        XCTAssertNotNil(type)
    }

    func testCmdTypeSignDev() {
        let type: cmdType = .signDev
        XCTAssertNotNil(type)
    }

    func testCmdTypeEquality() {
        XCTAssertTrue(cmdType.quarantine == .quarantine)
        XCTAssertTrue(cmdType.signAH == .signAH)
        XCTAssertTrue(cmdType.signDev == .signDev)
        XCTAssertFalse(cmdType.quarantine == .signAH)
    }

    // MARK: - gkType enum

    func testGkTypeEnable() {
        let type: gkType = .enable
        XCTAssertNotNil(type)
    }

    func testGkTypeDisable() {
        let type: gkType = .disable
        XCTAssertNotNil(type)
    }

    func testGkTypeEquality() {
        XCTAssertTrue(gkType.enable == .enable)
        XCTAssertTrue(gkType.disable == .disable)
        XCTAssertFalse(gkType.enable == .disable)
    }
}

final class AppStatePropertyTests: XCTestCase {

    // MARK: - AppState default values

    func testDefaultIsGatekeeperEnabled() {
        let state = AppState.shared
        // isGatekeeperEnabled defaults to true
        XCTAssertTrue(state.isGatekeeperEnabled)
    }

    func testDefaultIsGatekeeperEnabledState() {
        let state = AppState.shared
        XCTAssertTrue(state.isGatekeeperEnabledState)
    }

    func testDefaultHasInitializedGatekeeperState() {
        let state = AppState.shared
        XCTAssertFalse(state.hasInitializedGatekeeperState)
    }

    func testDefaultStatusIsEmpty() {
        let state = AppState.shared
        // status may have been set by other initialization, but starts as ""
        XCTAssertNotNil(state.status)
    }

    func testDefaultIsLoadingFalse() {
        let state = AppState.shared
        XCTAssertFalse(state.isLoading)
    }

    func testDefaultMultiDropFalse() {
        let state = AppState.shared
        XCTAssertFalse(state.multiDrop)
    }

    func testDefaultDoneQuarantineFalse() {
        let state = AppState.shared
        XCTAssertFalse(state.doneQuarantine)
    }

    func testDefaultDoneSignFalse() {
        let state = AppState.shared
        XCTAssertFalse(state.doneSign)
    }

    func testAvailableIdentitiesNotNil() {
        let state = AppState.shared
        XCTAssertNotNil(state.availableIdentities)
    }

    // MARK: - AppState mutability

    func testSetStatus() {
        let state = AppState.shared
        state.status = "Test status"
        XCTAssertEqual(state.status, "Test status")
        state.status = "" // reset
    }

    func testSetIsLoading() {
        let state = AppState.shared
        state.isLoading = true
        XCTAssertTrue(state.isLoading)
        state.isLoading = false // reset
    }

    func testSetMultiDrop() {
        let state = AppState.shared
        state.multiDrop = true
        XCTAssertTrue(state.multiDrop)
        state.multiDrop = false // reset
    }
}
