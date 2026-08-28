import SwiftUI
import WebKit

public struct WebStreamView: View {
    @State private var currentURLString: String = "https://music.youtube.com"
    @State private var activeTab: WebServiceTab = .youtubeMusic
    
    enum WebServiceTab: String, CaseIterable, Identifiable {
        case youtubeMusic = "YouTube Music"
        case spotify = "Spotify Web"
        case soundcloud = "SoundCloud"
        case appleMusic = "Apple Music"
        
        var id: String { rawValue }
        var icon: String {
            switch self {
            case .youtubeMusic: return "play.tv.fill"
            case .spotify: return "music.note.house.fill"
            case .soundcloud: return "waveform.path.ecg"
            case .appleMusic: return "apple.logo"
            }
        }
        var url: String {
            switch self {
            case .youtubeMusic: return "https://music.youtube.com"
            case .spotify: return "https://open.spotify.com"
            case .soundcloud: return "https://soundcloud.com"
            case .appleMusic: return "https://music.apple.com"
            }
        }
    }
    
    public var body: some View {
        VStack(spacing: 12) {
            // Header Switcher
            HStack(spacing: 12) {
                ForEach(WebServiceTab.allCases, id: \.self) { tab in
                    Button(action: {
                        activeTab = tab
                        currentURLString = tab.url
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: tab.icon)
                            Text(tab.rawValue)
                                .fontWeight(.medium)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(activeTab == tab ? Color.red : Color.secondary.opacity(0.15))
                        .foregroundColor(activeTab == tab ? .white : .primary)
                        .cornerRadius(10)
                    }
                    .buttonStyle(.plain)
                }
                
                Spacer()
                
                HStack(spacing: 6) {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 8, height: 8)
                    Text("Live Web Enhancer")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal)
            .padding(.top, 10)
            
            // WebView container
            WebViewContainer(urlString: $currentURLString)
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                .padding([.horizontal, .bottom])
        }
    }
}

// MARK: - WKWebView macOS Wrapper
struct WebViewContainer: NSViewRepresentable {
    @Binding var urlString: String
    
    func makeNSView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsAirPlayForMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        
        if let url = URL(string: urlString) {
            webView.load(URLRequest(url: url))
        }
        return webView
    }
    
    func updateNSView(_ nsView: WKWebView, context: Context) {
        if let currentURL = nsView.url?.absoluteString, currentURL != urlString,
           let newURL = URL(string: urlString) {
            nsView.load(URLRequest(url: newURL))
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, WKNavigationDelegate {
        var parent: WebViewContainer
        
        init(_ parent: WebViewContainer) {
            self.parent = parent
        }
    }
}
