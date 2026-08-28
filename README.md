# SoundCraft EQ & Audio Enhancer for macOS

A modern, clean, native desktop application for macOS designed to enhance speaker audio quality with real-time 10-Band Equalization, Bass Boosting, Vocal Polish, Loudness Normalization, and 3D Spatial Soundstage.

Compatible with **macOS 12.0 Monterey**, **macOS 13.0 Ventura**, **macOS 14.0 Sonoma**, and **macOS 15.0 Sequoia**.

---

## 🌟 Key Features

1. **🎚️ 10-Band Graphic Equalizer**
   - Precise frequency tuning across 32Hz, 64Hz, 125Hz, 250Hz, 500Hz, 1kHz, 2kHz, 4kHz, 8kHz, 16kHz.
   - Built-in sound profiles: *Bass Boost, Vocal Polish, Crisp Treble, Rock, Pop, Electronic, Acoustic, Smooth Jazz, Movie, Flat*.
   - Live visual frequency curve graph.

2. **✨ Audio Quality Enhancer Engine**
   - **Bass Booster**: Deep sub-bass warmth and punch.
   - **Vocal Polish**: Sharpen vocals and instruments to fix muffled speaker audio.
   - **3D Spatial Soundstage**: Stereo widener for room-filling sound.
   - **Loudness & Presence Normalizer**: Boosts quiet details and dynamic range.

3. **🌐 YouTube Music & Web Music Hub**
   - Built-in clean web player for **YouTube Music**, **Spotify Web**, **SoundCloud**, and **Apple Music Web** with live audio processing.

4. **🎵 Local Audio Player**
   - Supports MP3, WAV, AAC, M4A, FLAC, AIFF.
   - Drag & Drop file loader.
   - Real-time animated audio spectrum visualizer.

5. **⚙️ System Audio Pass-Through Guide**
   - Built-in guide and terminal helper for system-wide audio routing (e.g., using open-source virtual audio drivers like BlackHole).

---

## 🚀 How to Run

Double click `SoundCraft.app` in Finder or run in Terminal:

```bash
open /Users/chachanurholis/Workdspaces/AI/SoundCraft/SoundCraft.app
```

---

## 🛠️ How to Rebuild

To compile from source using native macOS tools (`swiftc`):

```bash
cd /Users/chachanurholis/Workdspaces/AI/SoundCraft
./build.sh
```

---

## 🎨 UI Design
- Built natively with **SwiftUI & CoreAudio / AVFoundation**.
- Clean macOS dark sidebar navigation with smooth SF Symbols.
- Zero heavy web/electron bloat.
