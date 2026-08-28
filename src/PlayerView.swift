import SwiftUI
import UniformTypeIdentifiers

public struct PlayerView: View {
    @ObservedObject var audioEngine = AudioEngineManager.shared
    @State private var isTargetedForDrop = false
    
    public var body: some View {
        VStack(spacing: 20) {
            // Track Info Card & Spectrum Display
            VStack(spacing: 16) {
                HStack(spacing: 16) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [.blue, .purple]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 72, height: 72)
                        
                        Image(systemName: audioEngine.isPlaying ? "waveform" : "music.note")
                            .font(.system(size: 32))
                            .foregroundColor(.white)
                    }
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text(audioEngine.currentTrack?.title ?? "No Audio File Loaded")
                            .font(.title3)
                            .fontWeight(.bold)
                            .lineLimit(1)
                        
                        Text(audioEngine.currentTrack?.artist ?? "Select or drag an MP3, WAV, AAC, or FLAC file to play with enhanced audio")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                    
                    Spacer()
                    
                    Button(action: selectFile) {
                        Label("Open File", systemImage: "doc.badge.plus")
                            .font(.subheadline)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.borderedProminent)
                }
                
                // Visualizer Spectrum
                AudioVisualizerView(levels: audioEngine.spectrumLevels, barColor: .blue)
                    .frame(height: 70)
                    .background(Color.black.opacity(0.15))
                    .cornerRadius(10)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(NSColor.controlBackgroundColor).opacity(0.6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(isTargetedForDrop ? Color.blue : Color.clear, lineWidth: 2)
                    )
            )
            .onDrop(of: [.fileURL], isTargeted: $isTargetedForDrop) { providers in
                guard let provider = providers.first else { return false }
                _ = provider.loadObject(ofClass: URL.self) { url, _ in
                    if let url = url {
                        DispatchQueue.main.async {
                            audioEngine.loadFile(url: url)
                        }
                    }
                }
                return true
            }
            
            // Timeline & Controls
            VStack(spacing: 14) {
                // Seek Bar
                VStack(spacing: 4) {
                    Slider(
                        value: Binding(
                            get: { audioEngine.currentTime },
                            set: { audioEngine.seek(to: $0) }
                        ),
                        in: 0...max(1.0, audioEngine.duration)
                    )
                    .accentColor(.blue)
                    
                    HStack {
                        Text(formatTime(audioEngine.currentTime))
                            .font(.system(.caption, design: .monospaced))
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(formatTime(audioEngine.duration))
                            .font(.system(.caption, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                }
                
                // Playback Buttons & Volume
                HStack(spacing: 30) {
                    // Volume Control
                    HStack(spacing: 8) {
                        Image(systemName: audioEngine.volume == 0 ? "speaker.slash.fill" : "speaker.wave.2.fill")
                            .foregroundColor(.secondary)
                        Slider(
                            value: Binding(
                                get: { Double(audioEngine.volume) },
                                set: { audioEngine.volume = Float($0) }
                            ),
                            in: 0.0...1.0
                        )
                        .frame(width: 100)
                    }
                    
                    Spacer()
                    
                    // Stop
                    Button(action: { audioEngine.stop() }) {
                        Image(systemName: "square.fill")
                            .font(.title2)
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                    
                    // Play/Pause Main Button
                    Button(action: { audioEngine.togglePlayPause() }) {
                        ZStack {
                            Circle()
                                .fill(Color.blue)
                                .frame(width: 54, height: 54)
                            Image(systemName: audioEngine.isPlaying ? "pause.fill" : "play.fill")
                                .font(.title)
                                .foregroundColor(.white)
                        }
                    }
                    .buttonStyle(.plain)
                    
                    Spacer()
                    
                    // Active EQ Status Badge
                    HStack(spacing: 6) {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 8, height: 8)
                        Text("EQ & Enhancer Active")
                            .font(.caption2)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor).opacity(0.6))
            .cornerRadius(16)
            
            Spacer()
        }
        .padding()
    }
    
    private func selectFile() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.allowedContentTypes = [.audio, .mp3]
        
        if panel.runModal() == .OK, let url = panel.url {
            audioEngine.loadFile(url: url)
        }
    }
    
    private func formatTime(_ seconds: TimeInterval) -> String {
        guard !seconds.isNaN && !seconds.isInfinite else { return "00:00" }
        let totalSeconds = Int(seconds)
        let min = totalSeconds / 60
        let sec = totalSeconds % 60
        return String(format: "%02d:%02d", min, sec)
    }
}
