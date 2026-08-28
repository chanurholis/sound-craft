import SwiftUI

public enum NavigationTab: String, CaseIterable, Identifiable {
    case equalizer = "Equalizer"
    case enhancer = "Audio Enhancer"
    case player = "Local Music Player"
    case webStream = "YouTube Music & Web"
    case guide = "System Audio Guide"
    
    public var id: String { rawValue }
    
    public var icon: String {
        switch self {
        case .equalizer: return "slider.vertical.3"
        case .enhancer: return "wand.and.stars"
        case .player: return "music.note"
        case .webStream: return "play.tv.fill"
        case .guide: return "speaker.badge.exclamationmark"
        }
    }
}

public struct MainView: View {
    @State private var selectedTab: NavigationTab = .equalizer
    @ObservedObject var audioEngine = AudioEngineManager.shared
    
    public var body: some View {
        NavigationView {
            // Sidebar Navigation
            List {
                Section(header: Text("AUDIO CONTROL").font(.caption).foregroundColor(.secondary)) {
                    ForEach(NavigationTab.allCases) { tab in
                        Button(action: {
                            selectedTab = tab
                        }) {
                            HStack(spacing: 10) {
                                Image(systemName: tab.icon)
                                    .font(.system(size: 16))
                                    .foregroundColor(selectedTab == tab ? .blue : .primary)
                                Text(tab.rawValue)
                                    .fontWeight(selectedTab == tab ? .semibold : .regular)
                                Spacer()
                            }
                            .padding(.vertical, 6)
                            .padding(.horizontal, 8)
                            .background(selectedTab == tab ? Color.blue.opacity(0.15) : Color.clear)
                            .cornerRadius(8)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .listStyle(SidebarListStyle())
            .frame(minWidth: 220, idealWidth: 240, maxWidth: 280)
            
            // Main View Area
            VStack(spacing: 0) {
                // Top Mini Status & Visualizer Bar
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(selectedTab.rawValue)
                            .font(.headline)
                        Text(audioEngine.isPlaying ? "Playing: \(audioEngine.currentTrack?.title ?? "")" : "Audio Craft EQ Ready")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    if audioEngine.isPlaying {
                        AudioVisualizerView(levels: audioEngine.spectrumLevels, barColor: .blue)
                            .frame(width: 100, height: 24)
                    }
                    
                    HStack(spacing: 12) {
                        Button(action: {
                            audioEngine.toggleLiveSystemCapture()
                        }) {
                            HStack(spacing: 6) {
                                Circle()
                                    .fill(audioEngine.isLiveCaptureActive ? Color.red : Color.gray)
                                    .frame(width: 8, height: 8)
                                Text(audioEngine.isLiveCaptureActive ? "LIVE AUDIO ON" : "Capture System Audio")
                                    .font(.caption)
                                    .fontWeight(.bold)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(audioEngine.isLiveCaptureActive ? Color.red.opacity(0.2) : Color.secondary.opacity(0.1))
                            .cornerRadius(12)
                        }
                        .buttonStyle(.plain)

                        HStack(spacing: 6) {
                            Circle()
                                .fill(audioEngine.enhancerEnabled ? Color.green : Color.gray)
                                .frame(width: 8, height: 8)
                            Text(audioEngine.enhancerEnabled ? "Enhancer ON" : "Enhancer OFF")
                                .font(.caption2)
                                .fontWeight(.bold)
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.secondary.opacity(0.1))
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 10)
                .background(Color(NSColor.windowBackgroundColor))
                
                Divider()
                
                // Tab Content Switcher
                Group {
                    switch selectedTab {
                    case .equalizer:
                        EqualizerView()
                    case .enhancer:
                        EnhancerView()
                    case .player:
                        PlayerView()
                    case .webStream:
                        WebStreamView()
                    case .guide:
                        SystemAudioGuideView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(minWidth: 900, minHeight: 620)
    }
}
