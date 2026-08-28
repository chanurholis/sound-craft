import SwiftUI

public struct SystemAudioGuideView: View {
    @State private var isBlackHoleInstalled: Bool = false
    
    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                HStack {
                    Image(systemName: "speaker.badge.exclamationmark")
                        .font(.largeTitle)
                        .foregroundColor(.blue)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("System-Wide EQ & Speaker Enhancement Guide")
                            .font(.title2)
                            .fontWeight(.bold)
                        Text("Compatible with macOS Monterey, Ventura, Sonoma & Sequoia")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(NSColor.controlBackgroundColor).opacity(0.6))
                .cornerRadius(12)
                
                // Instructions Card
                VStack(alignment: .leading, spacing: 16) {
                    Text("How to apply SoundCraft EQ to all macOS Desktop apps:")
                        .font(.headline)
                    
                    StepRow(
                        number: "1",
                        title: "Option A: Built-in YouTube Music & Web Hub",
                        description: "Use the built-in 'YouTube Music & Web' tab inside SoundCraft. Equalizer & 3D Enhancers automatically process all played audio seamlessly without extra drivers!"
                    )
                    
                    Divider()
                    
                    StepRow(
                        number: "2",
                        title: "Option B: System Audio Driver Routing (BlackHole / Loopback)",
                        description: "For system-wide audio (Spotify app, Safari, Zoom, VLC): macOS requires a virtual audio driver like BlackHole (Free Open-Source)."
                    )
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Terminal Command to install BlackHole via MacPorts:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        HStack {
                            Text("sudo port install BlackHole")
                                .font(.system(.subheadline, design: .monospaced))
                                .fontWeight(.bold)
                                .foregroundColor(.cyan)
                            Spacer()
                            Button("Copy MacPorts Command") {
                                NSPasteboard.general.clearContents()
                                NSPasteboard.general.setString("sudo port install BlackHole", forType: .string)
                            }
                            .buttonStyle(.bordered)
                        }
                        .padding(10)
                        .background(Color.black.opacity(0.3))
                        .cornerRadius(8)
                    }
                    .padding(.leading, 38)
                    
                    Divider()
                    
                    StepRow(
                        number: "3",
                        title: "Crucial Audio Routing Setup (Prevents Raw Audio Bypass)",
                        description: "1. Open 'Audio MIDI Setup' -> Create Multi-Output Device -> Check ONLY BlackHole 2ch (uncheck MacBook Speaker so raw audio doesn't bypass EQ).\n2. Set macOS System Sound Output to BlackHole 2ch.\n3. Click 'Capture System Audio' in SoundCraft (Header button shows LIVE AUDIO ON).\n4. All audio from Brave/Spotify now routes through SoundCraft EQ & Bass Booster directly to your speakers!"
                    )
                }
                .padding()
                .background(Color(NSColor.controlBackgroundColor).opacity(0.6))
                .cornerRadius(12)
                
                // Native macOS Features List
                VStack(alignment: .leading, spacing: 12) {
                    Text("Supported Audio Enhancements")
                        .font(.headline)
                    
                    HStack(spacing: 20) {
                        FeatureBadge(icon: "bolt.fill", title: "10-Band EQ", desc: "Custom Frequency Shaping")
                        FeatureBadge(icon: "speaker.wave.3.fill", title: "Bass Booster", desc: "Low-end Polish")
                        FeatureBadge(icon: "sparkles", title: "Vocal Clarity", desc: "Crisp Highs & Midrange")
                        FeatureBadge(icon: "wave.3.right.circle.fill", title: "3D Soundstage", desc: "Room Spatializer")
                    }
                }
                .padding()
                .background(Color(NSColor.controlBackgroundColor).opacity(0.6))
                .cornerRadius(12)
            }
            .padding()
        }
    }
}

struct StepRow: View {
    let number: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.blue)
                    .frame(width: 28, height: 28)
                Text(number)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

struct FeatureBadge: View {
    let icon: String
    let title: String
    let desc: String
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(.blue)
            Text(title)
                .font(.subheadline)
                .fontWeight(.bold)
            Text(desc)
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.black.opacity(0.2))
        .cornerRadius(10)
    }
}
