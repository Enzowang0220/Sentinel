//
//  Utilities.swift
//  Sentinel
//
//  Created by Alin Lupascu on 7/28/25.
//

import Foundation
import AlinFoundation
import SwiftUI


func manageFinderPlugin(install: Bool) {
    let task = Process()
    task.launchPath = "/usr/bin/pluginkit"

    task.arguments = ["-e", "\(install ? "use" : "ignore")", "-i", "com.alienator88.Sentinel"]

    task.launch()
    task.waitUntilExit()
}


// MARK: - Quarantine Removal

/// Shared helper that initiates quarantine removal for a given path.
/// Deduplicates the identical pattern used in DropQuarantine, and both
/// branches of handleDeepLinkedApps.
func startQuarantineRemoval(path: String, appState: AppState) {
    updateOnMain {
        appState.status = "Attempting to remove app from quarantine"
        appState.isLoading = true
    }
    Task {
        _ = await CmdRunDrop(cmd: "xattr -rd com.apple.quarantine", path: path, type: .quarantine, appState: appState)
    }
}


// MARK: - Done-State Flash

/// Temporarily sets a published Bool to `true`, then resets it after 2 seconds.
/// Replaces the repeated `doneQuarantine/doneSign = true; updateOnMain(after:2) { … = false }` pattern.
func flashDoneState(_ keyPath: ReferenceWritableKeyPath<AppState, Bool>, on appState: AppState) {
    appState[keyPath: keyPath] = true
    updateOnMain(after: 2) {
        appState[keyPath: keyPath] = false
    }
}


// MARK: - File Cleanup

/// Removes a file at `path` if it exists, logging any errors.
/// Replaces the 3× duplicated zip-cleanup block in notarizeApp.
func removeFileIfExists(atPath path: String) {
    do {
        if FileManager.default.fileExists(atPath: path) {
            try FileManager.default.removeItem(atPath: path)
        }
    } catch {
        printOS("Failed to remove file at path \(path): \(error)")
    }
}


// MARK: - Drop Delegate URL Extraction

/// Loads a file URL from a single NSItemProvider, calling `completion`
/// with the resolved URL.  Deduplicates the identical item-provider
/// loading logic shared by DropQuarantine and DropSign.
func loadFileURL(from provider: NSItemProvider, completion: @escaping (URL) -> Void) {
    provider.loadItem(forTypeIdentifier: "public.file-url", options: nil) { item, error in
        guard let data = item as? Data else {
            dump(error)
            return
        }
        guard let url = URL(dataRepresentation: data, relativeTo: nil) else {
            printOS("Error: Not a valid URL.")
            return
        }
        completion(url)
    }
}
