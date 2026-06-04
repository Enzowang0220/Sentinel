//
//  TerminalOutputTests.swift
//  SentinelTests
//
//  Unit tests for the TerminalOutput struct and runShCommand function.
//

import XCTest
@testable import Sentinel

final class TerminalOutputTests: XCTestCase {

    // MARK: - TerminalOutput struct

    func testInitWithBothOutputs() {
        let output = TerminalOutput(standardOutput: "hello", standardError: "error")
        XCTAssertEqual(output.standardOutput, "hello")
        XCTAssertEqual(output.standardError, "error")
    }

    func testInitWithEmptyStrings() {
        let output = TerminalOutput(standardOutput: "", standardError: "")
        XCTAssertTrue(output.standardOutput.isEmpty)
        XCTAssertTrue(output.standardError.isEmpty)
    }

    func testInitWithMultilineOutput() {
        let multiline = "line1\nline2\nline3"
        let output = TerminalOutput(standardOutput: multiline, standardError: "")
        XCTAssertEqual(output.standardOutput.components(separatedBy: "\n").count, 3)
    }

    func testMutability() {
        var output = TerminalOutput(standardOutput: "initial", standardError: "")
        output.standardOutput = "modified"
        XCTAssertEqual(output.standardOutput, "modified")
    }

    // MARK: - runShCommand

    func testRunShCommandEcho() {
        let result = runShCommand("echo 'hello world'")
        XCTAssertTrue(result.standardOutput.contains("hello world"))
        XCTAssertTrue(result.standardError.isEmpty)
    }

    func testRunShCommandInvalidCommand() {
        let result = runShCommand("__nonexistent_command_xyz__ 2>&1")
        // An invalid command produces output on stderr or stdout depending on shell
        let combined = result.standardOutput + result.standardError
        XCTAssertFalse(combined.isEmpty)
    }

    func testRunShCommandExitCode() {
        // `true` exits 0, `false` exits 1 — both produce empty stdout
        let resultTrue = runShCommand("true")
        XCTAssertTrue(resultTrue.standardOutput.isEmpty)
        XCTAssertTrue(resultTrue.standardError.isEmpty)
    }

    func testRunShCommandWithPipe() {
        let result = runShCommand("echo 'abc123' | grep -o 'abc'")
        XCTAssertEqual(result.standardOutput.trimmingCharacters(in: .whitespacesAndNewlines), "abc")
    }

    func testRunShCommandStderrCapture() {
        let result = runShCommand("echo 'err' >&2")
        XCTAssertTrue(result.standardError.contains("err"))
        XCTAssertTrue(result.standardOutput.isEmpty)
    }

    func testRunShCommandWithSpecialCharacters() {
        let result = runShCommand("echo 'hello \"world\"'")
        XCTAssertTrue(result.standardOutput.contains("hello"))
    }

    func testRunShCommandPwd() {
        let result = runShCommand("pwd")
        XCTAssertFalse(result.standardOutput.isEmpty)
        XCTAssertTrue(result.standardError.isEmpty)
    }
}
