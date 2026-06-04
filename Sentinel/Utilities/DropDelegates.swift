//
//  DropDelegates.swift
//  Sentinel
//
//  Created by Alin Lupascu on 4/19/25.
//

import SwiftUI
import UniformTypeIdentifiers
import AlinFoundation


struct DropQuarantine: DropDelegate {

    @ObservedObject var appState: AppState

    func performDrop(info: DropInfo) -> Bool {

        let itemProviders = info.itemProviders(for: [UTType.fileURL])

//        guard itemProviders.count == 1 else {
//            return false
//        }

        if itemProviders.count == 1 {
            updateOnMain {
                appState.multiDrop = false
            }
        } else {
            updateOnMain {
                appState.multiDrop = true
            }
        }

        for itemProvider in itemProviders {
            itemProvider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, error in
                if let error = error {
                    printOS("Failed to load dropped item: \(error.localizedDescription)")
                    updateOnMain {
                        appState.status = "Failed to read dropped file: \(error.localizedDescription)"
                        appState.isLoading = false
                    }
                    return
                }
                guard let data = item as? Data else {
                    printOS("Failed to load dropped item: unexpected data type")
                    updateOnMain {
                        appState.status = "Failed to read dropped file"
                        appState.isLoading = false
                    }
                    return
                }
                guard let url = URL(dataRepresentation: data, relativeTo: nil) else {
                    printOS("Error: Not a valid URL.")
                    updateOnMain {
                        appState.status = "Dropped item is not a valid file URL"
                        appState.isLoading = false
                    }
                    return
                }

                updateOnMain {
                    appState.status = "Attempting to remove app from quarantine"
                    appState.isLoading = true
                }
                Task
                {
                    _ = await CmdRunDrop(cmd: "xattr -rd com.apple.quarantine", path: url.path, type: .quarantine, appState: appState)
                }

            }
        }

        return true
    }
}


struct DropSign: DropDelegate {

    @ObservedObject var appState: AppState

    func performDrop(info: DropInfo) -> Bool {

        let itemProviders = info.itemProviders(for: [UTType.fileURL])

        guard itemProviders.count == 1 else {
            return false
        }
        for itemProvider in itemProviders {
            itemProvider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, error in
                if let error = error {
                    printOS("Failed to load dropped item: \(error.localizedDescription)")
                    updateOnMain {
                        appState.status = "Failed to read dropped file: \(error.localizedDescription)"
                        appState.isLoading = false
                    }
                    return
                }
                guard let data = item as? Data else {
                    printOS("Failed to load dropped item: unexpected data type")
                    updateOnMain {
                        appState.status = "Failed to read dropped file"
                        appState.isLoading = false
                    }
                    return
                }
                guard let url = URL(dataRepresentation: data, relativeTo: nil) else {
                    printOS("Error: Not a valid URL.")
                    updateOnMain {
                        appState.status = "Dropped item is not a valid file URL"
                        appState.isLoading = false
                    }
                    return
                }

                updateOnMain {
                    appState.status = "Attempting to self-sign the app"
                    appState.isLoading = true
                }
                Task {
                    let identity = UserDefaults.standard.string(forKey: "sentinel.general.codesignIdentity") ?? "None"
                    let signCmd = identity == "None"
                    ? "codesign -f -s - --deep"
                    : "codesign -f -s '\(identity)' --deep --options runtime"

                    if identity != "None" {
                        _ = await CmdRunDrop(cmd: signCmd, path: url.path, type: .signDev, sudo: true, appState: appState)
                    } else {
                        _ = await CmdRunDrop(cmd: signCmd, path: url.path, type: .signAH, appState: appState)
                    }
                }

            }
        }

        return true
    }
}
