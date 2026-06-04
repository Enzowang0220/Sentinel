//
//  Shell.swift
//  Sentinel
//
//  Created by Alin Lupascu on 3/21/23.
//

import Foundation

func OsaScript(source: String) -> TerminalOutput
{

    var errorDict: NSDictionary? = nil
    let script = NSAppleScript(source: source)

    if let scriptOutput = script?.executeAndReturnError(&errorDict) {
        let output = scriptOutput.stringValue ?? ""
        return TerminalOutput(standardOutput: output, standardError: "")
    } else {
        let errorDescription = errorDict?.description ?? "Unknown error"
        return TerminalOutput(standardOutput: "", standardError: errorDescription)
    }

}


struct TerminalOutput
{
    var standardOutput: String
    var standardError: String
}


/// Escapes a string for safe use inside single-quoted shell arguments.
/// Replaces each `'` with `'\''` (end quote, escaped quote, reopen quote).
func shellEscape(_ string: String) -> String {
    return string.replacingOccurrences(of: "'", with: "'\\''")
}

/// Escapes a string for safe use inside double-quoted shell arguments.
/// Escapes `\`, `"`, `$`, and `` ` `` which are interpreted inside double quotes.
func shellEscapeDouble(_ string: String) -> String {
    var result = string
    result = result.replacingOccurrences(of: "\\", with: "\\\\")
    result = result.replacingOccurrences(of: "\"", with: "\\\"")
    result = result.replacingOccurrences(of: "$", with: "\\$")
    result = result.replacingOccurrences(of: "`", with: "\\`")
    return result
}

/// Runs a command directly using Process with an argument array, bypassing shell interpretation.
/// Use this instead of `runShCommand` when possible to avoid shell injection.
func runProcess(_ executable: String, arguments: [String]) -> TerminalOutput {
    let process = Process()
    let stdout = Pipe()
    let stderr = Pipe()

    process.standardOutput = stdout
    process.standardError = stderr
    process.executableURL = URL(fileURLWithPath: executable)
    process.arguments = arguments

    do {
        try process.run()
        process.waitUntilExit()
    } catch {
        return TerminalOutput(standardOutput: "", standardError: error.localizedDescription)
    }

    let dataOut = stdout.fileHandleForReading.readDataToEndOfFile()
    let dataErr = stderr.fileHandleForReading.readDataToEndOfFile()
    let output = String(data: dataOut, encoding: .utf8) ?? ""
    let errorStr = String(data: dataErr, encoding: .utf8) ?? ""

    return TerminalOutput(standardOutput: output, standardError: errorStr)
}

func runShCommand(_ command: String) -> TerminalOutput {
    let process = Process()
    let stdout = Pipe()
    let sterr = Pipe()

    process.standardOutput = stdout
    process.standardError = sterr
    process.arguments = ["-c", command]
    process.launchPath = "/bin/zsh"

    process.launch()
    process.waitUntilExit()

    let dataOut = stdout.fileHandleForReading.readDataToEndOfFile()
    let dataErr = sterr.fileHandleForReading.readDataToEndOfFile()
    let output = String(data: dataOut, encoding: .utf8) ?? ""
    let error = String(data: dataErr, encoding: .utf8) ?? ""

    return TerminalOutput(standardOutput: output, standardError: error)
}
