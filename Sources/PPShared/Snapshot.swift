// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 KC2RGW Chris
//
// Everything the GUI shows, sent as one piece.

import Foundation

public struct DeviceRow: Codable, Sendable, Identifiable, Hashable {
    public var id: String { uid }
    public var uid: String
    public var name: String
    public var transport: String
    public var inputs: Int
    public var outputs: Int
    /// Its rate now, and which of PatchPrimeMac's rates it can run at.
    public var rate: Double = 0
    public var rates: [Double] = []
    /// The buffer sizes it allows, and the one the engine is using (0 if not open).
    public var bufferMin = 0
    public var bufferMax = 0
    public var buffer = 0

    public init(uid: String, name: String, transport: String, inputs: Int, outputs: Int) {
        self.uid = uid
        self.name = name
        self.transport = transport
        self.inputs = inputs
        self.outputs = outputs
    }
}

public struct VirtualRow: Codable, Sendable, Identifiable, Hashable {
    public var id: Int { slot }
    public var slot: Int
    public var isOutput: Bool
    public var name: String

    public init(slot: Int, isOutput: Bool, name: String) {
        self.slot = slot
        self.isOutput = isOutput
        self.name = name
    }
}

public struct Snapshot: Codable, Sendable, Equatable {
    public var running = false
    /// When this helper started. A change means it restarted, and the GUI must open
    /// its meters again: they're a new shared memory block.
    public var engineStarted: Double = 0
    public var note: String?
    public var settings = Settings()
    public var devices: [DeviceRow] = []
    public var virtuals: [VirtualRow] = []
    public var offline: [String] = []
    /// Strips with a working route that are delivering exact zeros, which real inputs
    /// never do: permission refused, or a channel with nothing on it.
    public var silent: [String] = []
    public var defaultOutput = ""
    public var defaultInput = ""
    public var clockText = "Patch Prime"
    public var underruns: UInt64 = 0
    public var overruns: UInt64 = 0
    public var relocks: UInt64 = 0
    /// The engine's rate and block as running, which can differ from the settings
    /// for a moment while it restarts.
    public var engineRate: Double = 0
    public var engineBlock = 0
    /// Preset names: the user's chains, the built-in ones, and single effects by type.
    public var chainPresets: [String] = []
    public var builtInChains: [String] = []
    public var effectPresets: [String: [String]] = [:]
    public var scenes: [String] = []
    /// What's cued now: "s0", "b1", "o2".
    public var cued: [String] = []
    public var pluginScan = PluginScanState()
    /// Recording now: seconds written, by strip ("s0", "b1", "o2"); whether a
    /// multitrack take is running; where recordings go, and whether that's the
    /// default folder; and where the soundboard's sounds are (always the default).
    public var recording: [String: Double] = [:]
    public var takeRunning = false
    public var recordFolder = ""
    public var recordFolderIsDefault = true
    public var soundboardFolder = ""
    /// The player: the file it's playing (nil when stopped), and where it plays now.
    public var player: PlayerState?
    public var playInto = ""
    /// The soundboard: the pads playing now (by id: seconds played, length), and the
    /// strip they play into.
    public var padsPlaying: [String: [Double]] = [:]
    public var padsInto = ""

    public init() {}
}

public struct PlayerState: Codable, Sendable, Equatable {
    public var path: String
    public var paused: Bool
    public var position: Double
    public var duration: Double
    public init(path: String, paused: Bool, position: Double, duration: Double) {
        self.path = path
        self.paused = paused
        self.position = position
        self.duration = duration
    }
}

/// Where a plugin scan is.
public struct PluginScanState: Codable, Sendable, Equatable {
    public var scanning = false
    public var done = 0
    public var total = 0
    public var current: [String] = []
    /// Over everything in the cache.
    public var ok = 0
    public var failed = 0
    public init() {}
}

/// A plugin as the browser shows it: what it is, what the scan found, and whether it's hidden.
public struct PluginRow: Codable, Sendable, Identifiable, Hashable {
    public var id: String { entry.id }
    public var entry: PluginEntry
    public var status: PluginCheck.Status?
    public var message: String
    public var hidden: Bool
    public var hasView: Bool
    public var latencySeconds: Double

    public init(entry: PluginEntry, status: PluginCheck.Status?, message: String, hidden: Bool, hasView: Bool, latencySeconds: Double) {
        self.entry = entry
        self.status = status
        self.message = message
        self.hidden = hidden
        self.hasView = hasView
        self.latencySeconds = latencySeconds
    }
}
