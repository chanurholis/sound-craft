import Foundation

// MARK: - Frequency Band Model
public struct FrequencyBand: Identifiable, Hashable {
    public let id: Int
    public let frequency: Float // in Hz
    public let label: String
    public var gain: Float // in dB (-12.0 ... +12.0)
    
    public init(id: Int, frequency: Float, label: String, gain: Float = 0.0) {
        self.id = id
        self.frequency = frequency
        self.label = label
        self.gain = gain
    }
}

// MARK: - EQ Preset Model
public struct EQPreset: Identifiable, Hashable {
    public let id: String
    public let name: String
    public let icon: String
    public let gains: [Float] // 10 band gains
    
    public static let standardBands: [Float] = [32, 64, 125, 250, 500, 1000, 2000, 4000, 8000, 16000]
    public static let standardLabels = ["32Hz", "64Hz", "125Hz", "250Hz", "500Hz", "1kHz", "2kHz", "4kHz", "8kHz", "16kHz"]
    
    public static let defaultPresets: [EQPreset] = [
        EQPreset(id: "flat", name: "Flat (Default)", icon: "slider.horizontal.3", gains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]),
        EQPreset(id: "bass_boost", name: "Bass Boost", icon: "speaker.wave.3.fill", gains: [6, 5, 4, 2, 0, 0, 0, 1, 2, 2]),
        EQPreset(id: "vocal_clarity", name: "Vocal Polish", icon: "mic.fill", gains: [-2, -1, 0, 2, 4, 5, 4, 3, 2, 1]),
        EQPreset(id: "treble_boost", name: "Crisp Treble", icon: "sparkles", gains: [0, 0, 0, 1, 2, 3, 5, 6, 7, 7]),
        EQPreset(id: "electronic", name: "Electronic / Club", icon: "bolt.horizontal.fill", gains: [5, 4, 2, 0, -1, 2, 3, 4, 4, 3]),
        EQPreset(id: "rock", name: "Rock & Metal", icon: "guitars.fill", gains: [4, 3, 1, 0, -1, 1, 3, 4, 4, 5]),
        EQPreset(id: "pop", name: "Pop & Dance", icon: "music.note", gains: [2, 3, 3, 1, 0, 1, 2, 3, 3, 2]),
        EQPreset(id: "acoustic", name: "Acoustic / Folk", icon: "waveform", gains: [3, 2, 1, 2, 3, 3, 2, 3, 2, 1]),
        EQPreset(id: "jazz", name: "Smooth Jazz", icon: "music.quaver", gains: [3, 2, 0, 2, 2, 2, 1, 2, 3, 3]),
        EQPreset(id: "movie", name: "Movie / Cinema", icon: "film.fill", gains: [5, 4, 2, 0, 1, 2, 3, 4, 3, 2])
    ]
}

// MARK: - Audio File Model
public struct AudioTrack: Identifiable, Hashable {
    public let id = UUID()
    public let url: URL
    public let title: String
    public let artist: String
    public let duration: TimeInterval
    
    public init(url: URL, title: String? = nil, artist: String? = nil, duration: TimeInterval = 0) {
        self.url = url
        self.title = title ?? url.deletingPathExtension().lastPathComponent
        self.artist = artist ?? "Unknown Artist"
        self.duration = duration
    }
}
