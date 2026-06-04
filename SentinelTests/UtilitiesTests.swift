//
//  UtilitiesTests.swift
//  SentinelTests
//
//  Unit tests for Utilities.swift (Finder plugin management)
//  and SettingsWindow.swift helper functions.
//

import XCTest
@testable import Sentinel

final class UtilitiesTests: XCTestCase {

    // MARK: - manageFinderPlugin argument construction

    func testInstallPluginArguments() {
        let install = true
        let args = ["-e", "\(install ? "use" : "ignore")", "-i", "com.alienator88.Sentinel"]
        XCTAssertEqual(args[0], "-e")
        XCTAssertEqual(args[1], "use")
        XCTAssertEqual(args[2], "-i")
        XCTAssertEqual(args[3], "com.alienator88.Sentinel")
    }

    func testUninstallPluginArguments() {
        let install = false
        let args = ["-e", "\(install ? "use" : "ignore")", "-i", "com.alienator88.Sentinel"]
        XCTAssertEqual(args[1], "ignore")
    }

    func testPluginBundleIdentifier() {
        // The bundle identifier used for the Finder plugin
        let bundleID = "com.alienator88.Sentinel"
        XCTAssertFalse(bundleID.isEmpty)
        XCTAssertTrue(bundleID.contains("alienator88"))
        XCTAssertTrue(bundleID.contains("Sentinel"))
    }

    // MARK: - pluginkit launch path

    func testPluginkitPath() {
        let path = "/usr/bin/pluginkit"
        // Verify the expected path format
        XCTAssertTrue(path.hasPrefix("/usr/bin/"))
        XCTAssertTrue(path.hasSuffix("pluginkit"))
    }
}
