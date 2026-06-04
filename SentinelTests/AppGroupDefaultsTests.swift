//
//  AppGroupDefaultsTests.swift
//  SentinelTests
//
//  Unit tests for AppGroupDefaults UserDefaults extensions.
//

import XCTest
@testable import Sentinel

final class AppGroupDefaultsTests: XCTestCase {

    // MARK: - Key constants

    func testEnableMountedVolumesSyncKey() {
        XCTAssertEqual(UserDefaults.Keys.enableMountedVolumesSync, "enableMountedVolumesSync")
    }

    func testShowAppIconInMenuKey() {
        XCTAssertEqual(UserDefaults.Keys.showAppIconInMenu, "showAppIconInMenu")
    }

    func testKeysAreDistinct() {
        XCTAssertNotEqual(
            UserDefaults.Keys.enableMountedVolumesSync,
            UserDefaults.Keys.showAppIconInMenu,
            "Keys should be distinct to avoid collisions"
        )
    }

    // MARK: - App group UserDefaults

    func testAppGroupDefaultsNotNil() {
        // UserDefaults(suiteName:) should not crash with the app group identifier
        let defaults = UserDefaults(suiteName: "group.com.alienator88.Sentinel")
        XCTAssertNotNil(defaults)
    }

    // MARK: - enableMountedVolumesSync property

    func testSetAndGetEnableMountedVolumesSync() {
        let original = UserDefaults.enableMountedVolumesSync

        UserDefaults.enableMountedVolumesSync = true
        XCTAssertTrue(UserDefaults.enableMountedVolumesSync)

        UserDefaults.enableMountedVolumesSync = false
        XCTAssertFalse(UserDefaults.enableMountedVolumesSync)

        // Restore original value
        UserDefaults.enableMountedVolumesSync = original
    }

    func testEnableMountedVolumesSyncDefaultValue() {
        // Clear the key to test default behavior
        let defaults = UserDefaults(suiteName: "group.com.alienator88.Sentinel")!
        let key = UserDefaults.Keys.enableMountedVolumesSync

        let savedValue = defaults.object(forKey: key)
        defaults.removeObject(forKey: key)

        // bool(forKey:) returns false when key doesn't exist
        XCTAssertFalse(UserDefaults.enableMountedVolumesSync)

        // Restore
        if let saved = savedValue {
            defaults.set(saved, forKey: key)
        }
    }

    // MARK: - showAppIconInMenu property

    func testSetAndGetShowAppIconInMenu() {
        let original = UserDefaults.showAppIconInMenu

        UserDefaults.showAppIconInMenu = true
        XCTAssertTrue(UserDefaults.showAppIconInMenu)

        UserDefaults.showAppIconInMenu = false
        XCTAssertFalse(UserDefaults.showAppIconInMenu)

        // Restore original value
        UserDefaults.showAppIconInMenu = original
    }

    func testShowAppIconInMenuDefaultValue() {
        let defaults = UserDefaults(suiteName: "group.com.alienator88.Sentinel")!
        let key = UserDefaults.Keys.showAppIconInMenu

        let savedValue = defaults.object(forKey: key)
        defaults.removeObject(forKey: key)

        XCTAssertFalse(UserDefaults.showAppIconInMenu)

        // Restore
        if let saved = savedValue {
            defaults.set(saved, forKey: key)
        }
    }

    // MARK: - Persistence round-trip

    func testMountedVolumesSyncPersistence() {
        UserDefaults.enableMountedVolumesSync = true
        // Read from the same app group suite directly to verify persistence
        let defaults = UserDefaults(suiteName: "group.com.alienator88.Sentinel")!
        XCTAssertTrue(defaults.bool(forKey: UserDefaults.Keys.enableMountedVolumesSync))
        UserDefaults.enableMountedVolumesSync = false
    }

    func testShowAppIconInMenuPersistence() {
        UserDefaults.showAppIconInMenu = true
        let defaults = UserDefaults(suiteName: "group.com.alienator88.Sentinel")!
        XCTAssertTrue(defaults.bool(forKey: UserDefaults.Keys.showAppIconInMenu))
        UserDefaults.showAppIconInMenu = false
    }
}
