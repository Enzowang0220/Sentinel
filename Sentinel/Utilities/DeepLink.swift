//
//  DeepLink.swift
//  Sentinel
//
//  Created by Alin Lupascu on 7/28/25.
//

import Foundation
import AlinFoundation

func handleDeepLinkedApps(url: URL, appState: AppState) {
    // Case 1: Direct file URL (from Dock drop)
    if url.isFileURL {
        guard FileManager.default.fileExists(atPath: url.path) else {
            printOS("DLM: Direct file URL doesn't exist: \(url.path)")
            return
        }

        startQuarantineRemoval(path: url.path, appState: appState)
        return
    }

    // Case 2: URL scheme with query parameters (from deep link)
    if let components = URLComponents(url: url, resolvingAgainstBaseURL: true),
       let queryItems = components.queryItems {

        // Check for "path" query item first
        if let path = queryItems.first(where: { $0.name == "path" })?.value {
            let pathURL = URL(fileURLWithPath: path)
            guard FileManager.default.fileExists(atPath: pathURL.path) else {
                printOS("DLM: sent path doesn't exist: \(pathURL.path)")
                return
            }

            startQuarantineRemoval(path: pathURL.path, appState: appState)

        } else {
            printOS("DLM: No valid query items for 'path' found in the URL.")
        }
    } else {
        printOS("DLM: URL does not match expected format")
    }
}
