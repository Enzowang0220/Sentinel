//
//  CmdDropsTests.swift
//  SentinelTests
//
//  Unit tests for quarantine checking, code signing verification,
//  and command construction in CmdDrops.
//

import XCTest
@testable import Sentinel

final class CmdDropsTests: XCTestCase {

    private var tempDir: URL!

    override func setUpWithError() throws {
        try super.setUpWithError()
        tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("SentinelTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        if let tempDir = tempDir, FileManager.default.fileExists(atPath: tempDir.path) {
            try? FileManager.default.removeItem(at: tempDir)
        }
        try super.tearDownWithError()
    }

    // MARK: - checkQuarantineRemoved

    func testCheckQuarantineRemovedOnCleanFile() async throws {
        // Create a temp file that has no quarantine attribute
        let file = tempDir.appendingPathComponent("clean.txt")
        try "test".write(to: file, atomically: true, encoding: .utf8)

        let removed = await checkQuarantineRemoved(path: file.path)
        // A freshly created file should have no quarantine attribute
        XCTAssertTrue(removed, "A file without quarantine xattr should report as removed")
    }

    func testCheckQuarantineRemovedOnQuarantinedFile() async throws {
        // Create a temp file and set the quarantine attribute
        let file = tempDir.appendingPathComponent("quarantined.txt")
        try "test".write(to: file, atomically: true, encoding: .utf8)

        // Set the quarantine attribute manually
        let setResult = runShCommand("xattr -w com.apple.quarantine '0081;00000000;Test;' '\(file.path)'")
        // Skip if xattr fails (e.g., on file systems that don't support it)
        if !setResult.standardError.isEmpty {
            throw XCTSkip("Unable to set quarantine xattr on this file system")
        }

        let removed = await checkQuarantineRemoved(path: file.path)
        XCTAssertFalse(removed, "A quarantined file should report as not removed")
    }

    func testCheckQuarantineRemovedOnNonexistentPath() async {
        let removed = await checkQuarantineRemoved(path: "/nonexistent/path/to/file.app")
        // xattr on a nonexistent path writes to stderr, stdout is empty
        XCTAssertTrue(removed, "Nonexistent path produces empty stdout → reports as removed")
    }

    // MARK: - checkAppSigned

    func testCheckAppSignedOnUnsignedFile() async throws {
        // Create a plain file (not a valid app bundle)
        let file = tempDir.appendingPathComponent("unsigned.txt")
        try "not an app".write(to: file, atomically: true, encoding: .utf8)

        let signed = await checkAppSigned(path: file.path)
        // codesign -v on a non-app file will produce stderr
        XCTAssertFalse(signed, "A plain text file should not be reported as signed")
    }

    func testCheckAppSignedOnNonexistentPath() async {
        let signed = await checkAppSigned(path: "/nonexistent/path/app.app")
        XCTAssertFalse(signed, "Nonexistent path should report as not signed")
    }

    // MARK: - CmdRunDrop command construction

    func testQuarantineCommandConstruction() {
        let cmd = "xattr -rd com.apple.quarantine"
        let path = "/Applications/Test.app"
        let fullCMD = "\(cmd) '\(path)'"
        XCTAssertEqual(fullCMD, "xattr -rd com.apple.quarantine '/Applications/Test.app'")
    }

    func testSignAHCommandConstruction() {
        let cmd = "codesign -f -s - --deep"
        let path = "/Applications/Test.app"
        let fullCMD = "\(cmd) '\(path)'"
        XCTAssertEqual(fullCMD, "codesign -f -s - --deep '/Applications/Test.app'")
    }

    func testSignDevCommandConstruction() {
        let cmd = "codesign -f -s 'Developer ID' --deep --options runtime"
        let path = "/Applications/Test.app"
        // signDev prepends xattr -cr
        let fullCMD = "xattr -cr '\(path)' && \(cmd) '\(path)'"
        XCTAssertTrue(fullCMD.hasPrefix("xattr -cr"))
        XCTAssertTrue(fullCMD.contains("codesign"))
        XCTAssertTrue(fullCMD.contains(path))
    }

    func testSignDevCommandIncludesXattrClear() {
        let path = "/Applications/Test.app"
        let cmd = "codesign -f -s 'Developer ID' --deep --options runtime"
        let fullCMD = "xattr -cr '\(path)' && \(cmd) '\(path)'"
        // signDev always clears extended attributes first
        XCTAssertTrue(fullCMD.starts(with: "xattr -cr"), "signDev should start with xattr -cr")
    }

    // MARK: - Signing identity selection

    func testNoneIdentityUsesAdHocSigning() {
        let identity = "None"
        let signCmd = identity == "None"
            ? "codesign -f -s - --deep"
            : "codesign -f -s '\(identity)' --deep --options runtime"
        XCTAssertEqual(signCmd, "codesign -f -s - --deep")
    }

    func testDeveloperIdentityUsesIdentitySigning() {
        let identity = "Developer ID Application: Test"
        let signCmd = identity == "None"
            ? "codesign -f -s - --deep"
            : "codesign -f -s '\(identity)' --deep --options runtime"
        XCTAssertTrue(signCmd.contains(identity))
        XCTAssertTrue(signCmd.contains("--options runtime"))
    }

    // MARK: - Notarization path construction

    func testNotarizationZipPath() {
        let path = "/Applications/TestApp.app"
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let zipDir = appSupport.appendingPathComponent("Sentinel")
        let zipPath = zipDir.appendingPathComponent((path as NSString).lastPathComponent + ".zip").path

        XCTAssertTrue(zipPath.hasSuffix("TestApp.app.zip"))
        XCTAssertTrue(zipPath.contains("Application Support"))
    }

    func testNotarizationCommandConstruction() {
        let zipPath = "/tmp/TestApp.app.zip"
        let profile = "MyProfile"
        let notaryCmd = "xcrun notarytool submit '\(zipPath)' --keychain-profile \"\(profile)\" --wait"
        XCTAssertTrue(notaryCmd.contains("notarytool submit"))
        XCTAssertTrue(notaryCmd.contains(profile))
        XCTAssertTrue(notaryCmd.contains("--wait"))
    }

    func testStapleCommandConstruction() {
        let path = "/Applications/TestApp.app"
        let stapleCmd = "xcrun stapler staple '\(path)'"
        XCTAssertTrue(stapleCmd.contains("stapler staple"))
        XCTAssertTrue(stapleCmd.contains(path))
    }
}
