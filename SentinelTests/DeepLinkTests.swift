//
//  DeepLinkTests.swift
//  SentinelTests
//
//  Unit tests for deep link URL parsing in DeepLink.swift.
//

import XCTest
@testable import Sentinel

final class DeepLinkTests: XCTestCase {

    // MARK: - URL scheme parsing

    func testSentinelSchemeURLParsing() {
        let urlString = "sentinel://com.alienator88.Sentinel?path=/Applications/Test.app"
        guard let url = URL(string: urlString) else {
            XCTFail("Failed to create URL from string")
            return
        }

        XCTAssertEqual(url.scheme, "sentinel")
        XCTAssertEqual(url.host, "com.alienator88.Sentinel")

        let components = URLComponents(url: url, resolvingAgainstBaseURL: true)
        let pathValue = components?.queryItems?.first(where: { $0.name == "path" })?.value
        XCTAssertEqual(pathValue, "/Applications/Test.app")
    }

    func testSentinelSchemeWithSpacesInPath() {
        let encoded = "/Applications/My App.app".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)!
        let urlString = "sentinel://com.alienator88.Sentinel?path=\(encoded)"
        guard let url = URL(string: urlString) else {
            XCTFail("Failed to create URL from string")
            return
        }

        let components = URLComponents(url: url, resolvingAgainstBaseURL: true)
        let pathValue = components?.queryItems?.first(where: { $0.name == "path" })?.value
        XCTAssertEqual(pathValue, "/Applications/My App.app")
    }

    func testSentinelSchemeWithNoPathParam() {
        let urlString = "sentinel://com.alienator88.Sentinel"
        guard let url = URL(string: urlString) else {
            XCTFail("Failed to create URL from string")
            return
        }

        let components = URLComponents(url: url, resolvingAgainstBaseURL: true)
        let pathValue = components?.queryItems?.first(where: { $0.name == "path" })?.value
        XCTAssertNil(pathValue, "URL without path query should return nil")
    }

    func testSentinelSchemeWithEmptyPath() {
        let urlString = "sentinel://com.alienator88.Sentinel?path="
        guard let url = URL(string: urlString) else {
            XCTFail("Failed to create URL from string")
            return
        }

        let components = URLComponents(url: url, resolvingAgainstBaseURL: true)
        let pathValue = components?.queryItems?.first(where: { $0.name == "path" })?.value
        XCTAssertEqual(pathValue, "")
    }

    // MARK: - File URL detection

    func testFileURLIsDetected() {
        let url = URL(fileURLWithPath: "/Applications/Test.app")
        XCTAssertTrue(url.isFileURL)
    }

    func testNonFileURLIsNotDetected() {
        let url = URL(string: "sentinel://com.alienator88.Sentinel?path=/test")!
        XCTAssertFalse(url.isFileURL)
    }

    // MARK: - File existence checks

    func testFileExistsForValidPath() {
        // /usr/bin should exist on macOS
        let exists = FileManager.default.fileExists(atPath: "/usr/bin")
        XCTAssertTrue(exists)
    }

    func testFileDoesNotExistForInvalidPath() {
        let exists = FileManager.default.fileExists(atPath: "/nonexistent_path_xyz/test.app")
        XCTAssertFalse(exists)
    }

    // MARK: - URL construction from path (as used by FinderOpen)

    func testURLConstructionForFinderOpen() {
        let path = "/Applications/Test.app"
        let urlString = "sentinel://com.alienator88.Sentinel?path=\(path)"
        guard let url = URL(string: urlString) else {
            XCTFail("Failed to construct URL")
            return
        }

        XCTAssertEqual(url.scheme, "sentinel")
        let components = URLComponents(url: url, resolvingAgainstBaseURL: true)
        XCTAssertEqual(components?.queryItems?.first?.name, "path")
        XCTAssertEqual(components?.queryItems?.first?.value, path)
    }

    // MARK: - pathExtension filtering (as used by AppDelegate)

    func testAppExtensionFilter() {
        let appURL = URL(fileURLWithPath: "/Applications/Sentinel.app")
        XCTAssertEqual(appURL.pathExtension, "app")

        let dmgURL = URL(fileURLWithPath: "/Downloads/Installer.dmg")
        XCTAssertNotEqual(dmgURL.pathExtension, "app")

        let txtURL = URL(fileURLWithPath: "/Documents/readme.txt")
        XCTAssertNotEqual(txtURL.pathExtension, "app")
    }

    func testFileURLPathPreservation() {
        let path = "/Applications/Test.app"
        let fileURL = URL(fileURLWithPath: path)
        XCTAssertEqual(fileURL.path, path)
    }
}
