// Akvavit: stand-ins for the few pieces of Madeira's interface code that the
// Madeira engine files compiled into AkvavitKit refer to. Madeira's own
// versions live in its interface files (Library.swift and others), which
// AkvavitKit leaves out.

import SwiftUI

/// Madeira's ExternalDrives (folders on USB drives as Windows drives). Akvavit
/// has no external drives yet: every library is on drive C.
enum ExternalDrives {
    static var steamLibraries: [String] { [] }
    static func nativeURL(_ relative: String, write: Bool = false) throws -> URL {
        _ = try ExternalStoragePath.components(relative)
        return MadeiraDock.drive.appendingPathComponent(relative)
    }
    /// The connected drive a path under C:\External belongs to: never one.
    static func externalRoot(for relative: String) throws -> (root: URL, identity: String?)? { nil }
}

/// Madeira's setup walkthrough, offered from its JIT settings view
/// (JITSetup.swift). Akvavit's interface has its own setup, so Madeira's is
/// never offered.
final class OnboardingModel: ObservableObject {
    static let shared = OnboardingModel()
    var available: Bool { false }
    func rerun() {}
}

enum DeviceLoadDiagnostics {
    static func thermalName(_ state: ProcessInfo.ThermalState) -> String {
        switch state {
        case .nominal: return "nominal"
        case .fair: return "fair"
        case .serious: return "serious"
        case .critical: return "critical"
        @unknown default: return "unknown"
        }
    }
}

// MARK: - Since Madeira 0.3.0

/// Madeira's lookup of a text in the device's language (Library.swift). Akvavit
/// has no translations of Madeira's texts, so each stays as written.
func L(_ text: String) -> String { text }

/// Madeira's trail of a session for its reports (LogTrail.swift), which Madeira
/// uploads. Akvavit's log stays on the device, and the trail isn't kept.
enum LogTrail {
    static let enabled = false
    static func see(_ line: String) {}
    static func during() -> String { "" }
}

/// The summary block at the top of Madeira's log (LogTrail.swift).
enum LogRuns {
    static func initialHeader() -> String { "" }
}

/// Madeira's Steam friends (DockFriends.swift). Akvavit doesn't offer them.
@MainActor final class DockFriends {
    static let shared = DockFriends()
    func endSession() {}
}

/// Madeira's automatic downloads of runtimes (VCRedist.swift): Akvavit has none.
enum RuntimesAuto {
    enum Part { case wineMono }
    static func noteRemoved(_ part: Part) {}
}

/// Madeira's library model (Library.swift), which its JIT settings views read.
/// Akvavit never shows those views.
@MainActor final class LibraryModel: ObservableObject {
    static let shared = LibraryModel()
    @Published var jitFailure: JITFailure?
    var jitRowVisible = false
    var retryJIT: (() -> Void)?
}

enum DockGameSession {
    /// Whether an install script's registry key is one of Microsoft's own
    /// (Software\Microsoft\…, also under Wow6432Node): those runtimes need no
    /// Windows service while a game runs. The same answer as Madeira's.
    static func isMicrosoftKey(_ key: String) -> Bool {
        let parts = key.lowercased().split { $0 == "\\" || $0 == "/" }
        return parts.drop { $0 == "software" || $0 == "wow6432node" }.first == "microsoft"
    }
}

/// A game's own madeira.cfg lines (GameProfiles.swift). Akvavit keeps a game's
/// settings itself (GameSettingsStore) and passes no such lines.
enum GameProfile {
    static func parse(_ text: String) -> [String: String] { [:] }
}

/// Madeira's editing of a game's own settings files before its start
/// (GameIniFiles.swift, used by DockInstallers). Akvavit doesn't change them:
/// no folder matches and no file is read, so nothing is ever written.
enum GameConfigFolders {
    static func matches(_ pattern: String, drive: URL) -> [String] { [] }
}

struct IniFileText {
    let text: String
    init?(data: Data) { return nil }
    func data(_ text: String) -> Data? { nil }
}

struct IniDocument {
    struct Setting { let line: Int, key: String, value: String }
    let text: String
    var settings: [Setting] { [] }
    init(text: String, cfgLines: Bool = false) { self.text = text }
    func value(section: String, key: String) -> String? { nil }
    mutating func set(line: Int, to value: String) {}
    @discardableResult mutating func add(section: String, key: String, value: String) -> Int { 0 }
}

/// Madeira's controller navigation in its settings lists (PadHighlight.swift).
extension View {
    func padRow(_ id: String, when: Bool = true, adjust: ((Int) -> Void)? = nil, opens: Bool = false,
                press: @escaping () -> Void) -> some View { self }
    func padToggle(_ id: String, _ isOn: Binding<Bool>, when: Bool = true) -> some View { self }
    func padPicker<T: Equatable>(_ id: String, _ selection: Binding<T>, _ values: [T], when: Bool = true) -> some View { self }
}
