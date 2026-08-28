import SwiftUI

public struct AudioVisualizerView: View {
    let levels: [CGFloat]
    var barColor: Color = .accentColor
    
    public init(levels: [CGFloat], barColor: Color = .accentColor) {
        self.levels = levels
        self.barColor = barColor
    }
    
    public var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<levels.count, id: \.self) { index in
                GeometryReader { geometry in
                    VStack {
                        Spacer()
                        RoundedRectangle(cornerRadius: 3)
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [barColor.opacity(0.6), barColor, .purple]),
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            )
                            .frame(height: max(4, geometry.size.height * levels[index]))
                            .animation(.easeOut(duration: 0.1), value: levels[index])
                    }
                }
            }
        }
        .padding(.horizontal, 8)
    }
}
