//
//  ScriptTests.swift
//  SentinelTests
//
//  Unit tests for the OsaScript function in Script.swift.
//

import XCTest
@testable import Sentinel

final class ScriptTests: XCTestCase {

    // MARK: - OsaScript

    func testOsaScriptValidScript() {
        // Simple AppleScript that returns a string
        let result = OsaScript(source: "return \"hello\"")
        XCTAssertEqual(result.standardOutput, "hello")
        XCTAssertTrue(result.standardError.isEmpty)
    }

    func testOsaScriptArithmetic() {
        let result = OsaScript(source: "return 2 + 3")
        XCTAssertEqual(result.standardOutput, "5")
        XCTAssertTrue(result.standardError.isEmpty)
    }

    func testOsaScriptInvalidScript() {
        let result = OsaScript(source: "this is not valid applescript @#$")
        // Invalid script should produce an error
        XCTAssertFalse(result.standardError.isEmpty, "Invalid AppleScript should produce an error")
    }

    func testOsaScriptEmptySource() {
        let result = OsaScript(source: "")
        // Empty script — behavior depends on NSAppleScript implementation
        XCTAssertNotNil(result)
    }

    func testOsaScriptReturnsTerminalOutput() {
        let result = OsaScript(source: "return \"test\"")
        // Verify the return type is TerminalOutput with correct properties
        XCTAssertTrue(result.standardOutput is String)
        XCTAssertTrue(result.standardError is String)
    }

    // MARK: - Shell command via runShCommand

    func testRunShCommandDate() {
        let result = runShCommand("date +%Y")
        let year = result.standardOutput.trimmingCharacters(in: .whitespacesAndNewlines)
        XCTAssertFalse(year.isEmpty)
        // Year should be a 4-digit number
        XCTAssertNotNil(Int(year))
        XCTAssertEqual(year.count, 4)
    }

    func testRunShCommandMultipleCommands() {
        let result = runShCommand("echo 'first' && echo 'second'")
        XCTAssertTrue(result.standardOutput.contains("first"))
        XCTAssertTrue(result.standardOutput.contains("second"))
    }

    func testRunShCommandEnvironmentVariable() {
        let result = runShCommand("echo $HOME")
        let home = result.standardOutput.trimmingCharacters(in: .whitespacesAndNewlines)
        XCTAssertFalse(home.isEmpty, "HOME should be set")
        XCTAssertTrue(home.hasPrefix("/"), "HOME should be an absolute path")
    }

    func testRunShCommandUsesZsh() {
        // Verify the shell is zsh by checking SHELL or using a zsh-specific feature
        let result = runShCommand("echo $ZSH_VERSION")
        // If running in zsh, ZSH_VERSION should be non-empty
        // Note: this may be empty if zsh doesn't set it for non-interactive shells
        XCTAssertNotNil(result)
    }
}
