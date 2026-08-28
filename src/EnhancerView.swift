import SwiftUI

public struct EnhancerView: View {
    @ObservedObject var audioEngine = AudioEngineManager.shared
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Master Switch Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Image(systemName: "wand.and.stars")
                            .font(.title2)
                            .foregroundColor(.purple)
                        Text("Audio Quality Enhancer")
                            .font(.title2)
                            .fontWeight(.bold)
                    }
                    Text("Enhance bass response, vocal clarity, loudness, and 3D soundstage for any speaker.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Toggle("", isOn: $audioEngine.enhancerEnabled)
                    .toggleStyle(SwitchToggleStyle(tint: .purple))
                    .scaleEffect(1.1)
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor).opacity(0.6))
            .cornerRadius(12)
            
            // Enhancer Controls Cards Grid
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                // Card 1: Bass Boost
                EnhancerCard(
                    title: "Bass Booster",
                    subtitle: "Deep sub-bass punch & warmth",
                    icon: "speaker.wave.3.fill",
                    color: .orange,
                    value: $audioEngine.bassBoost,
                    isEnabled: audioEngine.enhancerEnabled
                )
                
                // Card 2: Vocal Polish / Treble Clarity
                EnhancerCard(
                    title: "Vocal Polish & Clarity",
                    subtitle: "Sharpen voices & high frequencies",
                    icon: "sparkles",
                    color: .cyan,
                    value: $audioEngine.vocalClarity,
                    isEnabled: audioEngine.enhancerEnabled
                )
                
                // Card 3: 3D Spatial Soundstage
                EnhancerCard(
                    title: "3D Spatial Soundstage",
                    subtitle: "Expanded room audio width",
                    icon: "wave.3.right.circle.fill",
                    color: .purple,
                    value: $audioEngine.spatial3D,
                    isEnabled: audioEngine.enhancerEnabled
                )
                
                // Card 4: Loudness & Presence
                EnhancerCard(
                    title: "Loudness & Presence",
                    subtitle: "Normalize quiet passages & details",
                    icon: "bolt.batteryblock.fill",
                    color: .green,
                    value: $audioEngine.loudnessBoost,
                    isEnabled: audioEngine.enhancerEnabled
                )
            }
            
            // Preset Enhancement Modes
            VStack(alignment: .leading, spacing: 10) {
                Text("Quick Quality Profiles")
                    .font(.headline)
                
                HStack(spacing: 12) {
                    QuickEnhanceButton(title: "Balanced Enhance", icon: "checkmark.seal.fill") {
                        audioEngine.bassBoost = 0.35
                        audioEngine.vocalClarity = 0.40
                        audioEngine.spatial3D = 0.25
                        audioEngine.loudnessBoost = 0.30
                    }
                    
                    QuickEnhanceButton(title: "Party Bass", icon: "flame.fill") {
                        audioEngine.bassBoost = 0.85
                        audioEngine.vocalClarity = 0.30
                        audioEngine.spatial3D = 0.50
                        audioEngine.loudnessBoost = 0.50
                    }
                    
                    QuickEnhanceButton(title: "Podcast / Speech", icon: "mic.fill") {
                        audioEngine.bassBoost = 0.10
                        audioEngine.vocalClarity = 0.80
                        audioEngine.spatial3D = 0.10
                        audioEngine.loudnessBoost = 0.40
                    }
                    
                    QuickEnhanceButton(title: "Cinema Mode", icon: "popcorn.fill") {
                        audioEngine.bassBoost = 0.65
                        audioEngine.vocalClarity = 0.50
                        audioEngine.spatial3D = 0.70
                        audioEngine.loudnessBoost = 0.60
                    }
                }
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor).opacity(0.6))
            .cornerRadius(12)
            
            Spacer()
        }
        .padding()
    }
}

// MARK: - Enhancer Card Component
struct EnhancerCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    @Binding var value: Float
    let isEnabled: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Text("\(Int(value * 100))%")
                    .font(.system(.subheadline, design: .monospaced))
                    .fontWeight(.bold)
                    .foregroundColor(color)
            }
            
            Slider(
                value: Binding(
                    get: { Double(value) },
                    set: { value = Float($0) }
                ),
                in: 0.0...1.0
            )
            .tint(color)
            .disabled(!isEnabled)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor).opacity(isEnabled ? 0.7 : 0.3))
        .cornerRadius(12)
        .opacity(isEnabled ? 1.0 : 0.5)
    }
}

struct QuickEnhanceButton: View {
    let title: String
    let icon: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color.purple.opacity(0.15))
            .foregroundColor(.purple)
            .cornerRadius(10)
        }
        .buttonStyle(.plain)
    }
}
