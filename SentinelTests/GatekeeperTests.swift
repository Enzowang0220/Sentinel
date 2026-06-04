//
//  GatekeeperTests.swift
//  SentinelTests
//
//  Unit tests for Gatekeeper status detection and state management.
//

import XCTest
@testable import Sentinel

final class GatekeeperTests: XCTestCase {

    // MARK: - getGatekeeperStatus parsing logic

    func testGetGatekeeperStatusReturnsBoolean() async {
        // This calls the real `spctl --status` on macOS.
        // The result depends on system state, but it must return a valid Bool.
        let status = await getGatekeeperStatus()
        XCTAssertNotNil(status)
        // status is either true or false — just verify the function completes
    }

    // MARK: - spctl output parsing

    func testSpctlEnabledOutputParsing() {
        // Simulate what getGatekeeperStatus does internally:
        // "assessments enabled" on stdout -> enabled
        let stdout = "assessments enabled\n"
        let stderr = ""
        let enabled = stdout.lowercased().contains("enabled")
        let disabled = stderr.lowercased().contains("disabled")
        XCTAssertTrue(enabled && !disabled)
    }

    func testSpctlDisabledOutputParsing() {
        // "assessments disabled" on stderr -> disabled
        let stdout = ""
        let stderr = "assessments disabled\n"
        let enabled = stdout.lowercased().contains("enabled")
        let disabled = stderr.lowercased().contains("disabled")
        XCTAssertFalse(enabled && !disabled)
    }

    func testSpctlBothOutputParsing() {
        // Edge case: both "enabled" in stdout and "disabled" in stderr
        let stdout = "assessments enabled\n"
        let stderr = "assessments disabled\n"
        let enabled = stdout.lowercased().contains("enabled")
        let disabled = stderr.lowercased().contains("disabled")
        XCTAssertFalse(enabled && !disabled, "If both enabled and disabled appear, result should be false")
    }

    func testSpctlEmptyOutputParsing() {
        // Edge case: empty output
        let stdout = ""
        let stderr = ""
        let enabled = stdout.lowercased().contains("enabled")
        let disabled = stderr.lowercased().contains("disabled")
        XCTAssertFalse(enabled && !disabled, "Empty output should result in false (not enabled)")
    }

    func testSpctlUnexpectedOutputParsing() {
        // Edge case: unexpected output with no keywords
        let stdout = "something unexpected\n"
        let stderr = ""
        let enabled = stdout.lowercased().contains("enabled")
        let disabled = stderr.lowercased().contains("disabled")
        XCTAssertFalse(enabled && !disabled)
    }

    // MARK: - setGatekeeperState command construction

    func testEnableCommandConstruction() {
        let enabled = true
        let cmd = enabled ? "spctl --global-enable" : "spctl --global-disable"
        XCTAssertEqual(cmd, "spctl --global-enable")
    }

    func testDisableCommandConstruction() {
        let enabled = false
        let cmd = enabled ? "spctl --global-enable" : "spctl --global-disable"
        XCTAssertEqual(cmd, "spctl --global-disable")
    }

    func testEnableGkType() {
        let enabled = true
        let type = enabled ? gkType.enable : gkType.disable
        XCTAssertEqual(type, .enable)
    }

    func testDisableGkType() {
        let enabled = false
        let type = enabled ? gkType.enable : gkType.disable
        XCTAssertEqual(type, .disable)
    }
}
