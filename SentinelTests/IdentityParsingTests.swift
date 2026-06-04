//
//  IdentityParsingTests.swift
//  SentinelTests
//
//  Unit tests for loadIdentities() output parsing logic
//  from GeneralSettingsView.swift.
//

import XCTest
@testable import Sentinel

final class IdentityParsingTests: XCTestCase {

    // MARK: - loadIdentities output parsing

    /// Simulates the parsing logic from loadIdentities() on sample `security find-identity` output
    private func parseIdentities(from output: String, showDevCerts: Bool) -> [String] {
        let lines = output.split(separator: "\n")
        let ids = lines.compactMap { line -> String? in
            let parts = line.split(separator: "\"")
            guard parts.count >= 2 else { return nil }
            let identity = String(parts[1])
            if !showDevCerts && identity.starts(with: "Apple Development") {
                return nil
            }
            return identity
        }
        return ["None"] + ids
    }

    func testParseTypicalSecurityOutput() {
        let output = """
          1) ABCDEF1234567890ABCDEF1234567890ABCDEF12 "Developer ID Application: Test User (TEAMID)"
          2) 1234567890ABCDEF1234567890ABCDEF12345678 "Apple Development: test@example.com (TEAMID2)"
             2 valid identities found
        """
        let result = parseIdentities(from: output, showDevCerts: true)
        XCTAssertEqual(result.count, 3) // None + 2 identities
        XCTAssertEqual(result[0], "None")
        XCTAssertTrue(result[1].contains("Developer ID Application"))
        XCTAssertTrue(result[2].contains("Apple Development"))
    }

    func testParseWithDevCertsHidden() {
        let output = """
          1) ABCDEF1234567890ABCDEF1234567890ABCDEF12 "Developer ID Application: Test User (TEAMID)"
          2) 1234567890ABCDEF1234567890ABCDEF12345678 "Apple Development: test@example.com (TEAMID2)"
             2 valid identities found
        """
        let result = parseIdentities(from: output, showDevCerts: false)
        XCTAssertEqual(result.count, 2) // None + 1 non-dev identity
        XCTAssertEqual(result[0], "None")
        XCTAssertTrue(result[1].contains("Developer ID Application"))
    }

    func testParseEmptyOutput() {
        let output = ""
        let result = parseIdentities(from: output, showDevCerts: true)
        XCTAssertEqual(result, ["None"])
    }

    func testParseNoValidIdentities() {
        let output = """
             0 valid identities found
        """
        let result = parseIdentities(from: output, showDevCerts: true)
        XCTAssertEqual(result, ["None"])
    }

    func testParseMultipleDevIDIdentities() {
        let output = """
          1) AAA "Developer ID Application: User One (TEAM1)"
          2) BBB "Developer ID Application: User Two (TEAM2)"
          3) CCC "Developer ID Installer: User One (TEAM1)"
             3 valid identities found
        """
        let result = parseIdentities(from: output, showDevCerts: true)
        XCTAssertEqual(result.count, 4) // None + 3
        XCTAssertEqual(result[0], "None")
    }

    func testParseOnlyAppleDevelopmentCerts() {
        let output = """
          1) AAA "Apple Development: dev1@example.com (TEAM1)"
          2) BBB "Apple Development: dev2@example.com (TEAM2)"
             2 valid identities found
        """
        // With dev certs hidden, only "None" should remain
        let resultHidden = parseIdentities(from: output, showDevCerts: false)
        XCTAssertEqual(resultHidden, ["None"])

        // With dev certs shown, both should appear
        let resultShown = parseIdentities(from: output, showDevCerts: true)
        XCTAssertEqual(resultShown.count, 3)
    }

    func testParseOutputWithExtraQuotes() {
        // Edge case: identity name contains quotes
        let output = """
          1) AAA "Developer ID Application: O'Brien (TEAM1)"
             1 valid identities found
        """
        let result = parseIdentities(from: output, showDevCerts: true)
        // The split by "\"" will produce parts, second element should be the identity
        XCTAssertEqual(result.count, 2)
        XCTAssertEqual(result[0], "None")
    }

    func testAlwaysStartsWithNone() {
        // Regardless of input, the result should always start with "None"
        let empty = parseIdentities(from: "", showDevCerts: true)
        XCTAssertEqual(empty.first, "None")

        let withCerts = parseIdentities(from: "1) AAA \"Cert\" ", showDevCerts: true)
        XCTAssertEqual(withCerts.first, "None")
    }

    // MARK: - loadIdentities integration

    func testLoadIdentitiesReturnsNoneFirst() {
        let identities = loadIdentities()
        XCTAssertFalse(identities.isEmpty)
        XCTAssertEqual(identities.first, "None", "First identity should always be 'None'")
    }

    func testLoadIdentitiesReturnsArray() {
        let identities = loadIdentities()
        XCTAssertTrue(identities.count >= 1, "Should have at least 'None'")
    }
}
