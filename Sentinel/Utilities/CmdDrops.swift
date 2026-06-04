//
//  CmdRunner.swift
//  Sentinel
//
//  Created by Alin Lupascu on 3/21/23.
//

import Foundation
import AlinFoundation
import AppKit
import SwiftUI


// DROP ZONES =================================================================================================

func CmdRunDrop(cmd: String, path: String, type: cmdType, sudo: Bool = false, appState: AppState) async {
    @AppStorage("sentinel.general.autoLaunch") var autoLaunch = true
    @AppStorage("sentinel.general.notaryProfile") var notaryProfile = ""

    let fullCMD: String
    if type == .signDev {
        fullCMD = "xattr -cr '\(path)' && \(cmd) '\(path)'"
    } else {
        fullCMD = "\(cmd) '\(path)'"
    }

    Task {
        do {
            // Execute the command, using privileges if needed
            let out: TerminalOutput
            if sudo {
                let (success, output) = performPrivilegedCommands(commands: fullCMD)
                guard success else {
                    updateOnMain {
                        appState.status = "Operation cancelled or failed"
                        appState.isLoading = false
                    }
                    return
                }
                out = TerminalOutput(standardOutput: output, standardError: "")
            } else {
                out = runShCommand(fullCMD)
            }

            switch type {
            case .quarantine:
                let succeeded = await checkQuarantineRemoved(path: path)
                handleCommandResult(
                    succeeded: succeeded,
                    sudo: sudo,
                    output: out,
                    cmd: cmd,
                    path: path,
                    type: type,
                    appState: appState,
                    successMessage: "App has been removed from quarantine",
                    failureMessage: "Failed to remove app from quarantine",
                    doneKeyPath: \.doneQuarantine,
                    onSuccess: {
                        if autoLaunch && !appState.multiDrop {
                            NSWorkspace.shared.open(URL(fileURLWithPath: path))
                        }
                    }
                )

            case .signAH:
                let succeeded = await checkAppSigned(path: path)
                handleCommandResult(
                    succeeded: succeeded,
                    sudo: sudo,
                    output: out,
                    cmd: cmd,
                    path: path,
                    type: type,
                    appState: appState,
                    successMessage: "App has been successfully self-signed",
                    failureMessage: "Failed to self-sign the app",
                    doneKeyPath: \.doneSign
                )

            case .signDev:
                let succeeded = await checkAppSigned(path: path)
                if succeeded && !notaryProfile.isEmpty {
                    updateOnMain {
                        appState.status = "App is being notarized.."
                    }
                    notarizeApp(path: path, profile: notaryProfile, appState: appState)
                } else {
                    handleCommandResult(
                        succeeded: succeeded,
                        sudo: sudo,
                        output: out,
                        cmd: cmd,
                        path: path,
                        type: type,
                        appState: appState,
                        successMessage: "App has been successfully signed with development identity",
                        failureMessage: "Failed to sign the app with development identity",
                        doneKeyPath: \.doneSign
                    )
                }
            }

            updateOnMain {
                appState.isLoading = false
            }
        }
    }

}


/// Shared handler for the success / retry-with-sudo / failure pattern
/// used by every `cmdType` branch inside `CmdRunDrop`.
private func handleCommandResult(
    succeeded: Bool,
    sudo: Bool,
    output: TerminalOutput,
    cmd: String,
    path: String,
    type: cmdType,
    appState: AppState,
    successMessage: String,
    failureMessage: String,
    doneKeyPath: ReferenceWritableKeyPath<AppState, Bool>,
    onSuccess: (() -> Void)? = nil
) {
    if succeeded {
        updateOnMain {
            appState.status = successMessage
            flashDoneState(doneKeyPath, on: appState)
        }
        onSuccess?()
    } else if !sudo {
        printOS(output.standardError)
        updateOnMain {
            appState.status = "Retrying with elevated privileges"
        }
        Task {
            _ = await CmdRunDrop(cmd: cmd, path: path, type: type, sudo: true, appState: appState)
        }
    } else {
        printOS(output.standardError)
        updateOnMain {
            appState.status = failureMessage
        }
    }
}


func checkQuarantineRemoved(path: String) async -> Bool {
    let out = runShCommand("xattr -p com.apple.quarantine '\(path)'")
    return out.standardOutput.isEmpty
}

func checkAppSigned(path: String) async -> Bool {
    let out = runShCommand("codesign -v '\(path)'")
    return out.standardError.isEmpty
}


func notarizeApp(path: String, profile: String, appState: AppState) {
    let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
    let zipDir = appSupport.appendingPathComponent(Bundle.main.name)
    let zipPath = zipDir.appendingPathComponent((path as NSString).lastPathComponent + ".zip").path

    // Step 1: Zip the app
    let zipCmd = "ditto -c -k --keepParent '\(path)' '\(zipPath)'"
    let zipResult = runShCommand(zipCmd)
    printOS(zipResult.standardOutput)
    printOS(zipResult.standardError)
    if !zipResult.standardError.isEmpty {
        updateOnMain {
            appState.status = "Notarization zipping failed, check Debug console for more info (CMD+D)"
        }
    }

    // Step 2: Submit to notarytool
    let notaryCmd = "xcrun notarytool submit '\(zipPath)' --keychain-profile \"\(profile)\" --wait"
    let notaryResult = runShCommand(notaryCmd)
    printOS(notaryResult.standardOutput)
    printOS(notaryResult.standardError)
    if !notaryResult.standardError.isEmpty {
        updateOnMain {
            appState.status = "Notarization failed, check Debug console for more info (CMD+D)"
        }
        removeFileIfExists(atPath: zipPath)
        return
    }
    if notaryResult.standardOutput.contains("status: Invalid") {
        updateOnMain {
            printOS("Make sure you did not sign using an Apple Development certificate as those are only for local testing and cannot notarize an application.")
            appState.status = "Notarization failed, check Debug console for more info (CMD+D)"
        }
        removeFileIfExists(atPath: zipPath)
        return
    }

    // Step 3: Staple the ticket
    let stapleCmd = "xcrun stapler staple '\(path)'"
    let stapleResult = runShCommand(stapleCmd)
    printOS(stapleResult.standardOutput)
    printOS(stapleResult.standardError)
    if !stapleResult.standardError.isEmpty {
        updateOnMain {
            appState.status = "Notarization staple failed, check Debug console for more info (CMD+D)"
        }
    }

    // Step 4: Remove zip
    removeFileIfExists(atPath: zipPath)

    updateOnMain {
        appState.status = "App has been signed and notarized successfully"
    }
}
