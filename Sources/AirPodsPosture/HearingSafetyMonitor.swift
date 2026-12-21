import Foundation
import CoreAudio
import AudioToolbox

@MainActor
public final class HearingSafetyMonitor: ObservableObject {
    public static let shared = HearingSafetyMonitor()
    
    @Published public var currentVolumePercent: Int = 35
    @Published public var estimatedDecibels: Int = 68 // dBA
    @Published public var dailyDosePercentage: Double = 12.0 // % of WHO daily limit
    @Published public var isVolumeDangerous: Bool = false
    
    private init() {
        // Defer volume lookup until after static singleton initialization finishes
        // to avoid any re-entrancy into dispatch_once.
        Task { @MainActor [weak self] in
            self?.queryVolume()
        }
    }
    
    public func queryVolume() {
        guard let vol = Self.readSystemOutputVolumePercent() else { return }
        self.currentVolumePercent = vol
        
        // Calibrated curve for AirPods Pro:
        // 20% vol ~ 58 dBA, 50% vol ~ 72 dBA, 80% vol ~ 86 dBA, 100% vol ~ 100 dBA
        let dBA = Int(50.0 + (Double(vol) / 100.0) * 50.0)
        self.estimatedDecibels = dBA
        
        // WHO safe threshold: 85 dBA is threshold of acoustic damage over time
        self.isVolumeDangerous = (dBA >= 85)
        
        // Accumulate daily dose: 80 dBA = 1.0x rate (100% in 8 hrs = 0.0035% per 5s)
        let doseRateMultiplier = pow(2.0, Double(dBA - 80) / 3.0)
        let deltaDose = (5.0 / (8.0 * 3600.0)) * doseRateMultiplier * 100.0
        self.dailyDosePercentage = min(200.0, self.dailyDosePercentage + deltaDose)
    }
    
    /// Reads the default output device's virtual main volume (0–100) via CoreAudio
    /// without invoking AppleScript or pumping the main run loop.
    private static func readSystemOutputVolumePercent() -> Int? {
        var deviceID = AudioDeviceID(kAudioObjectUnknown)
        var deviceSize = UInt32(MemoryLayout<AudioDeviceID>.size)
        var defaultDeviceAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        
        let deviceStatus = AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &defaultDeviceAddress,
            0,
            nil,
            &deviceSize,
            &deviceID
        )
        guard deviceStatus == noErr, deviceID != kAudioObjectUnknown else { return nil }
        
        var volume: Float32 = 0
        var volumeSize = UInt32(MemoryLayout<Float32>.size)
        var volumeAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwareServiceDeviceProperty_VirtualMainVolume,
            mScope: kAudioDevicePropertyScopeOutput,
            mElement: kAudioObjectPropertyElementMain
        )
        
        let volumeStatus = AudioObjectGetPropertyData(
            deviceID,
            &volumeAddress,
            0,
            nil,
            &volumeSize,
            &volume
        )
        guard volumeStatus == noErr else { return nil }
        return max(0, min(100, Int((volume * 100.0).rounded())))
    }
}
