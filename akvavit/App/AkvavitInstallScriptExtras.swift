// SPDX-License-Identifier: GPL-3.0-or-later
//
// The "Copy Folders" part of a game's Steam install script (installscript.vdf):
// folders Steam copies before a game's first start, e.g. Skyrim's default
// settings into Documents\My Games\Skyrim. Madeira does the script's other two
// parts, "Run Process" and "Registry" (DockInstallers.swift).
//
// On a PC, Steam's Windows service does this. Dock has no such service, so it
// is done here before each Dock start, while no session runs. Only missing
// files are copied.
//
// Hook in Madeira's DockInstallers.swift, marked "Akvavit:": DockInstallers.prepare.

import Foundation

enum AkvavitInstallScriptExtras {
    /// A text VDF tree with its keys' case kept.
    indirect enum Node {
        case text(String)
        case list([(key: String, value: Node)])

        var entries: [(key: String, value: Node)] { if case .list(let entries) = self { entries } else { [] } }
        var text: String? { if case .text(let text) = self { text } else { nil } }
        func first(_ key: String) -> Node? {
            entries.first { $0.key.caseInsensitiveCompare(key) == .orderedSame }?.value
        }
    }

    @MainActor static func apply(_ game: DockGame, drive: URL, prefix: URL) {
        let folder = drive.appendingPathComponent(game.library + "/common/" + game.installDir, isDirectory: true)
        let documents = documentsFolder(prefix: prefix)
        let variables = [
            "%INSTALLDIR%": game.windowsInstallPath,
            "%ROOTDRIVE%": "C:",
            "%USER_MYDOCS%": documents ?? "",
        ]
        for script in scripts(folder: folder) {
            guard let data = try? Data(contentsOf: script), data.count <= 1 << 20,
                  let root = try? parse(data).first("InstallScript") else { continue }
            let name = script.lastPathComponent
            for (source, target) in copyFolders(root, variables: variables) {
                guard let from = unixPath(source, drive: drive), let to = unixPath(target, drive: drive) else {
                    LogStore.shared.log("[akvavit-script] app=\(game.id) copy skipped: \(source) -> \(target)")
                    continue
                }
                let copied = copyMissing(from: from, to: to)
                LogStore.shared.log("[akvavit-script] app=\(game.id) copy \(source) -> \(target): files=\(copied)")
            }
        }
    }

    // MARK: Reading

    /// The game folder's .vdf files (and one level below) with a
    /// Copy Folders section.
    static func scripts(folder: URL, depth: Int = 1) -> [URL] {
        let keys: [URLResourceKey] = [.isDirectoryKey, .isSymbolicLinkKey, .fileSizeKey]
        guard let items = try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: keys,
                                                                       options: [.skipsHiddenFiles]) else { return [] }
        var found: [URL] = []
        for item in items.sorted(by: { $0.path < $1.path }).prefix(500) {
            guard let values = try? item.resourceValues(forKeys: Set(keys)), values.isSymbolicLink != true else { continue }
            if values.isDirectory == true {
                if depth > 0 { found += scripts(folder: item, depth: depth - 1) }
            } else if item.pathExtension.lowercased() == "vdf", (values.fileSize ?? .max) <= 1 << 20,
                      let data = try? Data(contentsOf: item) {
                let text = String(decoding: data, as: UTF8.self)
                if text.range(of: "\"copy folders\"", options: .caseInsensitive) != nil {
                    found.append(item)
                }
            }
        }
        return found
    }

    /// Valve's text format: quoted or bare words, braces, // comments. Keys
    /// may repeat, so each object is a list.
    static func parse(_ data: Data) throws -> Node {
        var bytes = Array(data)
        if bytes.starts(with: [0xef, 0xbb, 0xbf]) { bytes.removeFirst(3) }
        var position = 0
        enum Token { case word(String), open, close }
        func token() throws -> Token? {
            while position < bytes.count {
                if bytes[position] <= 32 { position += 1; continue }
                if bytes[position] == 47, position + 1 < bytes.count, bytes[position + 1] == 47 {
                    while position < bytes.count, bytes[position] != 10 { position += 1 }
                    continue
                }
                break
            }
            guard position < bytes.count else { return nil }
            let first = bytes[position]
            position += 1
            if first == 123 { return .open }
            if first == 125 { return .close }
            var word: [UInt8] = []
            if first == 34 {
                while position < bytes.count {
                    let byte = bytes[position]
                    position += 1
                    if byte == 34 { return .word(String(decoding: word, as: UTF8.self)) }
                    if byte == 92, position < bytes.count, bytes[position] == 34 || bytes[position] == 92 {
                        word.append(bytes[position])
                        position += 1
                    } else {
                        word.append(byte)
                    }
                }
                throw CocoaError(.fileReadCorruptFile)
            }
            word.append(first)
            while position < bytes.count, bytes[position] > 32, bytes[position] != 123, bytes[position] != 125 {
                word.append(bytes[position])
                position += 1
            }
            return .word(String(decoding: word, as: UTF8.self))
        }
        func list(depth: Int) throws -> Node {
            guard depth < 32 else { throw CocoaError(.fileReadCorruptFile) }
            var entries: [(key: String, value: Node)] = []
            while let next = try token() {
                switch next {
                case .close:
                    guard depth > 0 else { throw CocoaError(.fileReadCorruptFile) }
                    return .list(entries)
                case .open:
                    throw CocoaError(.fileReadCorruptFile)
                case .word(let key):
                    switch try token() {
                    case .word(let text): entries.append((key, .text(text)))
                    case .open: entries.append((key, try list(depth: depth + 1)))
                    default: throw CocoaError(.fileReadCorruptFile)
                    }
                }
            }
            guard depth == 0 else { throw CocoaError(.fileReadCorruptFile) }
            return .list(entries)
        }
        return try list(depth: 0)
    }

    /// The Copy Folders section's pairs ("SrcFolder 1" with "DstFolder 1").
    static func copyFolders(_ root: Node, variables: [String: String]) -> [(String, String)] {
        var pairs: [(String, String)] = []
        for (_, entry) in root.first("Copy Folders")?.entries ?? [] {
            for (key, node) in entry.entries where key.lowercased().hasPrefix("srcfolder") {
                let number = key.dropFirst("srcfolder".count)
                guard let source = node.text.flatMap({ substitute($0, variables) }),
                      let target = entry.first("DstFolder" + number)?.text.flatMap({ substitute($0, variables) }) else { continue }
                pairs.append((source, target))
            }
        }
        return pairs
    }

    /// The text with the known variables replaced; nil when one is unknown or empty.
    static func substitute(_ text: String, _ variables: [String: String]) -> String? {
        var result = text
        for (name, value) in variables where result.range(of: name, options: .caseInsensitive) != nil {
            guard !value.isEmpty else { return nil }
            result = result.replacingOccurrences(of: name, with: value, options: .caseInsensitive)
        }
        return result.contains("%") && result.range(of: "%[A-Za-z_]+%", options: .regularExpression) != nil ? nil : result
    }

    // MARK: Folders

    /// The Windows user's Documents (C:\users\<name>\Documents), as Wine
    /// recorded it under Shell Folders.
    static func documentsFolder(prefix: URL) -> String? {
        guard let data = try? Data(contentsOf: prefix.appendingPathComponent("user.reg")) else { return nil }
        let lines = String(decoding: data, as: UTF8.self).components(separatedBy: "\n")
        let header = "[software\\\\microsoft\\\\windows\\\\currentversion\\\\explorer\\\\shell folders]"
        guard let start = lines.firstIndex(where: { $0.lowercased().hasPrefix(header) }) else { return nil }
        for line in lines[(start + 1)...] {
            if line.hasPrefix("[") { break }
            if line.lowercased().hasPrefix("\"personal\"=\""), line.hasSuffix("\"") {
                let value = line.dropFirst("\"personal\"=\"".count).dropLast()
                return value.replacingOccurrences(of: "\\\\", with: "\\")
            }
        }
        return nil
    }

    /// A C:\ path on the drive, each existing part matched without regard to
    /// case (as Windows does). nil for other drives or a parent reference.
    static func unixPath(_ windows: String, drive: URL) -> URL? {
        let parts = windows.replacingOccurrences(of: "/", with: "\\").split(separator: "\\").map(String.init)
        guard let first = parts.first, first.caseInsensitiveCompare("C:") == .orderedSame,
              !parts.contains("..") else { return nil }
        var url = drive
        for part in parts.dropFirst() where part != "." {
            let names = (try? FileManager.default.contentsOfDirectory(atPath: url.path)) ?? []
            let match = names.first { $0 == part } ?? names.first { $0.caseInsensitiveCompare(part) == .orderedSame }
            url.appendPathComponent(match ?? part)
        }
        return url
    }

    /// Copies the files under `from` that `to` lacks. Returns how many.
    static func copyMissing(from: URL, to: URL) -> Int {
        let manager = FileManager.default
        guard let items = manager.enumerator(at: from, includingPropertiesForKeys: [.isDirectoryKey, .isSymbolicLinkKey]) else { return 0 }
        var copied = 0
        for case let item as URL in items {
            guard let values = try? item.resourceValues(forKeys: [.isDirectoryKey, .isSymbolicLinkKey]),
                  values.isSymbolicLink != true, values.isDirectory != true else { continue }
            let base = from.resolvingSymlinksInPath().path + "/", path = item.resolvingSymlinksInPath().path
            guard path.hasPrefix(base) else { continue }
            let relative = String(path.dropFirst(base.count))
            let target = to.appendingPathComponent(relative)
            guard !manager.fileExists(atPath: target.path) else { continue }
            do {
                try manager.createDirectory(at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
                try manager.copyItem(at: item, to: target)
                copied += 1
            } catch {
                LogStore.shared.log("[akvavit-script] copy failed: \(relative): \(error.localizedDescription)", level: .error)
            }
        }
        return copied
    }
}
