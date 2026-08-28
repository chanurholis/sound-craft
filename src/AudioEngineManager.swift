import Foundation
import AVFoundation
import CoreAudio
import Combine

public final class AudioEngineManager: ObservableObject {
    public static let shared = AudioEngineManager()
    
    // Engine & Nodes
    private let engine = AVAudioEngine()
    private let playerNode = AVAudioPlayerNode()
    private let inputConverterMixer = AVAudioMixerNode()
    private let eqUnit = AVAudioUnitEQ(numberOfBands: 10)
    private let enhancerEQUnit = AVAudioUnitEQ(numberOfBands: 3) // Bass Boost & Clarity filters
    private let reverbUnit = AVAudioUnitReverb() // 3D Spatial Soundstage
    
    // Audio File State
    @Published public var currentTrack: AudioTrack?
    @Published public var isPlaying: Bool = false
    @Published public var currentTime: TimeInterval = 0
    @Published public var duration: TimeInterval = 0
    @Published public var volume: Float = 1.0 {
        didSet {
            playerNode.volume = volume
        }
    }
    
    // Equalizer Band Gains (10 bands)
    @Published public var bandGains: [Float] = Array(repeating: 0.0, count: 10) {
        didSet {
            applyBandGains()
        }
    }
    @Published public var currentPresetId: String = "flat"
    
    // Audio Enhancer Controls
    @Published public var bassBoost: Float = 0.0 { // 0.0 to 1.0
        didSet { updateEnhancements() }
    }
    @Published public var vocalClarity: Float = 0.0 { // 0.0 to 1.0
        didSet { updateEnhancements() }
    }
    @Published public var spatial3D: Float = 0.0 { // 0.0 to 1.0
        didSet { updateEnhancements() }
    }
    @Published public var loudnessBoost: Float = 0.0 { // 0.0 to 1.0
        didSet { updateEnhancements() }
    }
    @Published public var enhancerEnabled: Bool = true {
        didSet { updateEnhancements() }
    }
    
    // Visualizer Energy Levels (10 frequency bands for spectrum analyzer)
    @Published public var spectrumLevels: [CGFloat] = Array(repeating: 0.05, count: 16)
    
    private var audioFile: AVAudioFile?
    private var sampleRate: Double = 44100.0
    private var totalFrames: AVAudioFrameCount = 0
    private var seekFrame: AVAudioFramePosition = 0
    private var displayLinkTimer: Timer?
    private var isSeeking = false
    
    private var hardwareOutput: HardwareSpeakerOutput?
    
    // Live System Audio Input Capture
    @Published public var isLiveCaptureActive: Bool = false
    
    public init() {
        setupAudioEngine()
    }
    
    deinit {
        stop()
    }
    
    // MARK: - Engine Setup
    private func setupAudioEngine() {
        // Attach nodes
        engine.attach(playerNode)
        engine.attach(inputConverterMixer)
        engine.attach(eqUnit)
        engine.attach(enhancersUnit: enhancerEQUnit)
        engine.attach(reverbUnit)
        
        // Setup 10-Band EQ
        let freqs: [Float] = EQPreset.standardBands
        for i in 0..<10 {
            let band = eqUnit.bands[i]
            band.frequency = freqs[i]
            band.bandwidth = 1.0
            band.filterType = .parametric
            band.gain = 0.0
            band.bypass = false
        }
        
        // Setup Enhancer Filters (Band 0 = Bass Shelf, Band 1 = Clarity Shelf, Band 2 = High Pass Protection)
        let bassBand = enhancerEQUnit.bands[0]
        bassBand.filterType = .lowShelf
        bassBand.frequency = 80.0
        bassBand.gain = 0.0
        bassBand.bypass = false
        
        let clarityBand = enhancerEQUnit.bands[1]
        clarityBand.filterType = .highShelf
        clarityBand.frequency = 4500.0
        clarityBand.gain = 0.0
        clarityBand.bypass = false
        
        let subBand = enhancerEQUnit.bands[2]
        subBand.filterType = .parametric
        subBand.frequency = 2500.0
        subBand.gain = 0.0
        subBand.bypass = false
        
        // Setup 3D Spatial Reverb
        reverbUnit.loadFactoryPreset(.smallRoom)
        reverbUnit.wetDryMix = 0.0
        
        // Connect Nodes: player -> 10band EQ -> Enhancers -> 3D Reverb -> mainMixer
        let format = engine.mainMixerNode.outputFormat(forBus: 0)
        engine.connect(playerNode, to: eqUnit, format: format)
        engine.connect(eqUnit, to: enhancerEQUnit, format: format)
        engine.connect(enhancerEQUnit, to: reverbUnit, format: format)
        engine.connect(reverbUnit, to: engine.mainMixerNode, format: format)
        
        // Install Audio Tap for Spectrum Analysis
        installAudioTap()
        
        do {
            try engine.start()
        } catch {
            print("Audio Engine failed to start: \(error)")
        }
    }
    
    // MARK: - Audio Tap & Spectrum Analysis
    private func installAudioTap() {
        let mixNode = engine.mainMixerNode
        let format = mixNode.outputFormat(forBus: 0)
        
        mixNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, time in
            guard let self = self, (self.isPlaying || self.isLiveCaptureActive) else { return }
            self.analyzeAudioBuffer(buffer: buffer)
        }
    }
    
    private func analyzeAudioBuffer(buffer: AVAudioPCMBuffer) {
        guard let floatData = buffer.floatChannelData?[0] else { return }
        let frameCount = Int(buffer.frameLength)
        if frameCount == 0 { return }
        
        let numBands = 16
        var bandEnergies = [CGFloat](repeating: 0.0, count: numBands)
        let chunkSize = max(1, frameCount / numBands)
        
        for i in 0..<numBands {
            var sum: Float = 0.0
            let start = i * chunkSize
            let end = min(start + chunkSize, frameCount)
            for j in start..<end {
                let sample = floatData[j]
                sum += abs(sample)
            }
            let avg = sum / Float(end - start)
            let normalized = CGFloat(min(1.0, max(0.05, pow(avg * 4.0, 0.7))))
            bandEnergies[i] = normalized
        }
        
        DispatchQueue.main.async {
            for i in 0..<numBands {
                self.spectrumLevels[i] = self.spectrumLevels[i] * 0.4 + bandEnergies[i] * 0.6
            }
        }
    }
    
    // MARK: - Equalizer Control
    public func selectPreset(_ preset: EQPreset) {
        currentPresetId = preset.id
        bandGains = preset.gains
    }
    
    public func setBandGain(index: Int, gain: Float) {
        guard index >= 0 && index < 10 else { return }
        bandGains[index] = max(-12.0, min(12.0, gain))
        currentPresetId = "custom"
    }
    
    private func applyBandGains() {
        for i in 0..<10 {
            if i < eqUnit.bands.count {
                eqUnit.bands[i].gain = bandGains[i]
            }
        }
    }
    
    // MARK: - Enhancer Controls
    public func updateEnhancements() {
        guard enhancerEnabled else {
            enhancerEQUnit.bands[0].gain = 0
            enhancerEQUnit.bands[1].gain = 0
            reverbUnit.wetDryMix = 0
            return
        }
        
        enhancerEQUnit.bands[0].gain = bassBoost * 10.0
        enhancerEQUnit.bands[1].gain = vocalClarity * 8.0
        enhancerEQUnit.bands[2].gain = loudnessBoost * 5.0
        reverbUnit.wetDryMix = spatial3D * 25.0
    }
    
    // MARK: - Live System Capture Controls
    private func findDeviceID(matching search: String) -> AudioObjectID? {
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDevices,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        var propertySize: UInt32 = 0
        AudioObjectGetPropertyDataSize(AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &propertySize)
        let deviceCount = Int(propertySize) / MemoryLayout<AudioObjectID>.size
        var deviceIDs = [AudioObjectID](repeating: 0, count: deviceCount)
        AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &propertySize, &deviceIDs)
        
        for id in deviceIDs {
            var nameAddr = AudioObjectPropertyAddress(
                mSelector: kAudioObjectPropertyName,
                mScope: kAudioObjectPropertyScopeGlobal,
                mElement: kAudioObjectPropertyElementMain
            )
            var name: CFString = "" as CFString
            var nameSize = UInt32(MemoryLayout<CFString>.size)
            if AudioObjectGetPropertyData(id, &nameAddr, 0, nil, &nameSize, &name) == noErr {
                let str = name as String
                if str.lowercased().contains(search.lowercased()) {
                    return id
                }
            }
        }
        return nil
    }

    private func setInputDeviceToBlackHole() {
        guard let inputAU = engine.inputNode.audioUnit else { return }
        if let blackholeID = findDeviceID(matching: "BlackHole") {
            var devID = blackholeID
            AudioUnitSetProperty(
                inputAU,
                kAudioOutputUnitProperty_CurrentDevice,
                kAudioUnitScope_Global,
                0,
                &devID,
                UInt32(MemoryLayout<AudioObjectID>.size)
            )
        }
    }

    public func startLiveSystemCapture() {
        stop()
        setInputDeviceToBlackHole()
        
        let inputNode = engine.inputNode
        let inputFormat = inputNode.inputFormat(forBus: 0)
        let mainFormat = engine.mainMixerNode.outputFormat(forBus: 0)
        
        engine.disconnectNodeInput(eqUnit)
        engine.disconnectNodeInput(inputConverterMixer)
        
        engine.connect(inputNode, to: inputConverterMixer, format: inputFormat)
        engine.connect(inputConverterMixer, to: eqUnit, format: mainFormat)
        
        // Start Hardware Output for Physical Speakers
        hardwareOutput?.stop()
        let hwOutput = HardwareSpeakerOutput()
        self.hardwareOutput = hwOutput
        
        // Tap mainMixerNode output and pass to hardware speaker
        engine.mainMixerNode.removeTap(onBus: 0)
        engine.mainMixerNode.installTap(onBus: 0, bufferSize: 1024, format: mainFormat) { [weak self] buffer, time in
            guard let self = self else { return }
            if self.isLiveCaptureActive {
                hwOutput.writePCMBuffer(buffer)
                self.analyzeAudioBuffer(buffer: buffer)
            }
        }
        
        engine.mainMixerNode.outputVolume = 0.0
        
        do {
            if engine.isRunning {
                engine.stop()
            }
            try engine.start()
            DispatchQueue.main.async {
                self.isLiveCaptureActive = true
                self.isPlaying = true
                self.currentTrack = AudioTrack(url: URL(fileURLWithPath: "/"), title: "Live System Audio (Brave / Mac)", artist: "BlackHole 2ch Input", duration: 0)
            }
        } catch {
            print("Failed to start Live Capture: \(error)")
        }
    }
    
    public func stopLiveSystemCapture() {
        engine.mainMixerNode.removeTap(onBus: 0)
        engine.mainMixerNode.outputVolume = 1.0
        
        hardwareOutput?.stop()
        hardwareOutput = nil
        
        installAudioTap()
        
        engine.disconnectNodeInput(eqUnit)
        engine.disconnectNodeInput(inputConverterMixer)
        let format = engine.mainMixerNode.outputFormat(forBus: 0)
        engine.connect(playerNode, to: eqUnit, format: format)
        DispatchQueue.main.async {
            self.isLiveCaptureActive = false
            self.isPlaying = false
            self.currentTrack = nil
            self.spectrumLevels = Array(repeating: 0.05, count: 16)
        }
    }
    
    public func toggleLiveSystemCapture() {
        if isLiveCaptureActive {
            stopLiveSystemCapture()
        } else {
            startLiveSystemCapture()
        }
    }
    
    // MARK: - Playback Control
    public func loadFile(url: URL) {
        do {
            let file = try AVAudioFile(forReading: url)
            self.audioFile = file
            self.sampleRate = file.fileFormat.sampleRate
            self.totalFrames = AVAudioFrameCount(file.length)
            self.duration = Double(totalFrames) / sampleRate
            self.seekFrame = 0
            self.currentTime = 0
            
            let asset = AVAsset(url: url)
            var trackTitle = url.deletingPathExtension().lastPathComponent
            var trackArtist = "Local Audio File"
            
            let metadata = asset.metadata
            for item in metadata {
                if item.commonKey?.rawValue == "title", let stringVal = item.stringValue {
                    trackTitle = stringVal
                }
                if item.commonKey?.rawValue == "artist", let stringVal = item.stringValue {
                    trackArtist = stringVal
                }
            }
            
            self.currentTrack = AudioTrack(url: url, title: trackTitle, artist: trackArtist, duration: duration)
            play()
        } catch {
            print("Failed to load audio file: \(error)")
        }
    }
    
    public func play() {
        guard let file = audioFile else { return }
        if !engine.isRunning {
            try? engine.start()
        }
        
        playerNode.stop()
        let remainingFrames = totalFrames > seekFrame ? totalFrames - AVAudioFrameCount(seekFrame) : 0
        if remainingFrames > 0 {
            playerNode.scheduleSegment(file, startingFrame: seekFrame, frameCount: remainingFrames, at: nil) { [weak self] in
                DispatchQueue.main.async {
                    if self?.isPlaying == true && self?.currentTime ?? 0 >= (self?.duration ?? 0) - 0.5 {
                        self?.stop()
                    }
                }
            }
            playerNode.play()
            isPlaying = true
            startTimer()
        }
    }
    
    public func pause() {
        playerNode.pause()
        isPlaying = false
        stopTimer()
    }
    
    public func togglePlayPause() {
        if isPlaying {
            pause()
        } else {
            play()
        }
    }
    
    public func stop() {
        playerNode.stop()
        isPlaying = false
        seekFrame = 0
        currentTime = 0
        stopTimer()
        spectrumLevels = Array(repeating: 0.05, count: 16)
    }
    
    public func seek(to time: TimeInterval) {
        guard duration > 0 else { return }
        let clampedTime = max(0, min(duration, time))
        currentTime = clampedTime
        seekFrame = AVAudioFramePosition(clampedTime * sampleRate)
        
        if isPlaying {
            play()
        }
    }
    
    private func startTimer() {
        stopTimer()
        displayLinkTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self, self.isPlaying else { return }
            let frameOffset = self.playerNode.lastRenderTime?.sampleTime ?? 0
            if frameOffset >= 0 {
                self.currentTime = Double(self.seekFrame + frameOffset) / self.sampleRate
                if self.currentTime >= self.duration {
                    self.stop()
                }
            }
        }
    }
    
    private func stopTimer() {
        displayLinkTimer?.invalidate()
        displayLinkTimer = nil
    }
}

// MARK: - CoreAudio Hardware Speaker Output Engine
public final class HardwareSpeakerOutput {
    private var speakerAU: AudioUnit?
    private var buffer: [Float] = Array(repeating: 0, count: 65536)
    private var writeHead: Int = 0
    private var readHead: Int = 0
    private let lock = NSLock()
    
    public init() {
        setupOutputAU()
    }
    
    deinit {
        stop()
    }
    
    private func findDeviceID(matching search: String) -> AudioObjectID? {
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDevices,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        var propertySize: UInt32 = 0
        AudioObjectGetPropertyDataSize(AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &propertySize)
        let deviceCount = Int(propertySize) / MemoryLayout<AudioObjectID>.size
        var deviceIDs = [AudioObjectID](repeating: 0, count: deviceCount)
        AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &propertySize, &deviceIDs)
        
        for id in deviceIDs {
            var nameAddr = AudioObjectPropertyAddress(
                mSelector: kAudioObjectPropertyName,
                mScope: kAudioObjectPropertyScopeGlobal,
                mElement: kAudioObjectPropertyElementMain
            )
            var name: CFString = "" as CFString
            var nameSize = UInt32(MemoryLayout<CFString>.size)
            if AudioObjectGetPropertyData(id, &nameAddr, 0, nil, &nameSize, &name) == noErr {
                let str = name as String
                if str.lowercased().contains(search.lowercased()) {
                    return id
                }
            }
        }
        return nil
    }
    
    private func setupOutputAU() {
        var desc = AudioComponentDescription(
            componentType: kAudioUnitType_Output,
            componentSubType: kAudioUnitSubType_HALOutput,
            componentManufacturer: kAudioUnitManufacturer_Apple,
            componentFlags: 0,
            componentFlagsMask: 0
        )
        guard let comp = AudioComponentFindNext(nil, &desc) else { return }
        AudioComponentInstanceNew(comp, &speakerAU)
        guard let au = speakerAU else { return }
        
        if let speakerID = findDeviceID(matching: "Built-in Output") ?? findDeviceID(matching: "Speaker") {
            var devID = speakerID
            AudioUnitSetProperty(
                au,
                kAudioOutputUnitProperty_CurrentDevice,
                kAudioUnitScope_Global,
                0,
                &devID,
                UInt32(MemoryLayout<AudioObjectID>.size)
            )
        }
        
        var callbackStruct = AURenderCallbackStruct(
            inputProc: { (inRefCon, ioActionFlags, inTimeStamp, inBusNumber, inNumberFrames, ioData) -> OSStatus in
                let target = Unmanaged<HardwareSpeakerOutput>.fromOpaque(inRefCon).takeUnretainedValue()
                return target.render(frameCount: Int(inNumberFrames), ioData: ioData)
            },
            inputProcRefCon: Unmanaged.passUnretained(self).toOpaque()
        )
        
        AudioUnitSetProperty(
            au,
            kAudioUnitProperty_SetRenderCallback,
            kAudioUnitScope_Global,
            0,
            &callbackStruct,
            UInt32(MemoryLayout<AURenderCallbackStruct>.size)
        )
        
        var streamFormat = AudioStreamBasicDescription(
            mSampleRate: 44100.0,
            mFormatID: kAudioFormatLinearPCM,
            mFormatFlags: kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked,
            mBytesPerPacket: 8,
            mFramesPerPacket: 1,
            mBytesPerFrame: 8,
            mChannelsPerFrame: 2,
            mBitsPerChannel: 32,
            mReserved: 0
        )
        
        AudioUnitSetProperty(
            au,
            kAudioUnitProperty_StreamFormat,
            kAudioUnitScope_Input,
            0,
            &streamFormat,
            UInt32(MemoryLayout<AudioStreamBasicDescription>.size)
        )
        
        AudioUnitInitialize(au)
        AudioOutputUnitStart(au)
    }
    
    public func writePCMBuffer(_ pcmBuffer: AVAudioPCMBuffer) {
        guard let floatData = pcmBuffer.floatChannelData else { return }
        let channelCount = Int(pcmBuffer.format.channelCount)
        let frameCount = Int(pcmBuffer.frameLength)
        
        lock.lock()
        defer { lock.unlock() }
        
        let capacity = buffer.count
        for i in 0..<frameCount {
            let left = floatData[0][i]
            let right = channelCount > 1 ? floatData[1][i] : left
            
            buffer[writeHead] = left
            writeHead = (writeHead + 1) % capacity
            buffer[writeHead] = right
            writeHead = (writeHead + 1) % capacity
        }
    }
    
    private func render(frameCount: Int, ioData: UnsafeMutablePointer<AudioBufferList>?) -> OSStatus {
        guard let ioData = ioData else { return noErr }
        let abl = UnsafeMutableAudioBufferListPointer(ioData)
        guard abl.count > 0, let rawBuf = abl[0].mData else { return noErr }
        let floatPtr = rawBuf.bindMemory(to: Float.self, capacity: frameCount * 2)
        
        lock.lock()
        defer { lock.unlock() }
        
        let capacity = buffer.count
        for i in 0..<(frameCount * 2) {
            if readHead != writeHead {
                floatPtr[i] = buffer[readHead]
                readHead = (readHead + 1) % capacity
            } else {
                floatPtr[i] = 0.0
            }
        }
        return noErr
    }
    
    public func stop() {
        if let au = speakerAU {
            AudioOutputUnitStop(au)
            AudioComponentInstanceDispose(au)
            speakerAU = nil
        }
    }
}

fileprivate extension AVAudioEngine {
    func attach(enhancersUnit: AVAudioUnitEQ) {
        self.attach(enhancersUnit)
    }
}
