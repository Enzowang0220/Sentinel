//
//  Utilities.swift
//  Sentinel
//
//  Created by Alin Lupascu on 7/28/25.
//

import Foundation
import AlinFoundation


@discardableResult
func manageFinderPlugin(install: Bool) -> Bool {
    let task = Process()
    let errorPipe = Pipe()
    task.launchPath = "/usr/bin/pluginkit"
    task.arguments = ["-e", "\(install ? "use" : "ignore")", "-i", "com.alienator88.Sentinel"]
    task.standardError = errorPipe

    task.launch()
    task.waitUntilExit()

    if task.terminationStatus != 0 {
        let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()
        let errorMessage = String(data: errorData, encoding: .utf8) ?? "Unknown error"
        printOS("manageFinderPlugin failed (exit \(task.terminationStatus)): \(errorMessage)")
        return false
    }
    return true
}
