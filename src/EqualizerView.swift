import SwiftUI

public struct EqualizerView: View {
    @ObservedObject var audioEngine = AudioEngineManager.shared
    
    public var body: some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(alignment: .leading, spacing: 16) {
                // Header & Presets
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "slider.vertical.3")
                            .font(.title2)
                            .foregroundColor(.blue)
                        Text("10-Band Equalizer")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Spacer()
                        
                        Button(action: {
                            audioEngine.selectPreset(EQPreset.defaultPresets[0])
                        }) {
                            Label("Reset EQ", systemImage: "arrow.counterclockwise")
                                .font(.caption)
                        }
                        .buttonStyle(.bordered)
                    }
                    
                    // Presets Horizontal Scroll View
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(EQPreset.defaultPresets) { preset in
                                Button(action: {
                                    audioEngine.selectPreset(preset)
                                }) {
                                    HStack(spacing: 6) {
                                        Image(systemName: preset.icon)
                                            .font(.caption)
                                        Text(preset.name)
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(
                                        audioEngine.currentPresetId == preset.id ?
                                        Color.blue : Color.secondary.opacity(0.15)
                                    )
                                    .foregroundColor(
                                        audioEngine.currentPresetId == preset.id ? .white : .primary
                                    )
                                    .cornerRadius(16)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
                .padding()
                .background(Color(NSColor.controlBackgroundColor).opacity(0.6))
                .cornerRadius(12)
                
                // Visualizer Curve Display
                VStack(alignment: .leading, spacing: 6) {
                    Text("Frequency Response Curve")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    EQCurveView(gains: audioEngine.bandGains)
                        .frame(height: 70)
                        .background(Color.black.opacity(0.2))
                        .cornerRadius(8)
                }

                // 10-Band Sliders Grid
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Gains Range: -12 dB to +12 dB")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(0..<10, id: \.self) { index in
                                VStack(spacing: 8) {
                                    Text(gainString(audioEngine.bandGains[index]))
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .foregroundColor(colorForGain(audioEngine.bandGains[index]))
                                        .frame(height: 16)
                                    
                                    // Compact Rotated Vertical Slider
                                    ZStack {
                                        Slider(
                                            value: Binding(
                                                get: { Double(audioEngine.bandGains[index]) },
                                                set: { audioEngine.setBandGain(index: index, gain: Float($0)) }
                                            ),
                                            in: -12.0...12.0,
                                            step: 0.5
                                        )
                                        .rotationEffect(.degrees(-90))
                                        .frame(width: 120, height: 20)
                                    }
                                    .frame(width: 40, height: 130)
                                    
                                    Text(EQPreset.standardLabels[index])
                                        .font(.caption2)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.secondary)
                                }
                                .frame(width: 48)
                            }
                        }
                        .padding(.vertical, 4)
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding()
                .background(Color(NSColor.controlBackgroundColor).opacity(0.6))
                .cornerRadius(12)
            }
            .padding()
        }
    }
    
    private func gainString(_ gain: Float) -> String {
        if gain > 0 {
            return String(format: "+%.1f", gain)
        } else if gain == 0 {
            return "0.0"
        } else {
            return String(format: "%.1f", gain)
        }
    }
    
    private func colorForGain(_ gain: Float) -> Color {
        if gain > 0 { return .green }
        if gain < 0 { return .orange }
        return .secondary
    }
}

// MARK: - EQ Curve Graph View
struct EQCurveView: View {
    let gains: [Float]
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            let midY = height / 2.0
            
            ZStack {
                // Zero dB line
                Path { path in
                    path.move(to: CGPoint(x: 0, y: midY))
                    path.addLine(to: CGPoint(x: width, y: midY))
                }
                .stroke(Color.gray.opacity(0.3), style: StrokeStyle(lineWidth: 1, dash: [4]))
                
                // Response Curve
                Path { path in
                    let step = width / CGFloat(max(1, gains.count - 1))
                    
                    for (i, gain) in gains.enumerated() {
                        let x = CGFloat(i) * step
                        let normalizedGain = CGFloat(-gain / 12.0)
                        let y = midY + (normalizedGain * (height / 2.5))
                        
                        if i == 0 {
                            path.move(to: CGPoint(x: x, y: y))
                        } else {
                            let prevX = CGFloat(i - 1) * step
                            let prevGain = CGFloat(-gains[i - 1] / 12.0)
                            let prevY = midY + (prevGain * (height / 2.5))
                            
                            let control1 = CGPoint(x: prevX + step * 0.5, y: prevY)
                            let control2 = CGPoint(x: x - step * 0.5, y: y)
                            path.addCurve(to: CGPoint(x: x, y: y), control1: control1, control2: control2)
                        }
                    }
                }
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [.blue, .cyan, .purple]),
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    lineWidth: 3
                )
            }
        }
    }
}
