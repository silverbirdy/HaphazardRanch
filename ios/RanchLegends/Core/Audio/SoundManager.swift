import AVFoundation
import SwiftUI

@MainActor
final class SoundManager: ObservableObject {
    static let shared = SoundManager()

    @AppStorage("com.ranchlegends.soundEnabled") var isEnabled = true

    private var audioPlayer: AVAudioPlayer?

    enum SoundEffect: String {
        case hatch
        case rare
        case goldCoin
        case buttonTap
        case auctionBid
        case levelUp

        /// SystemSoundID fallback when audio file is not available
        var systemSoundFallback: SystemSoundID {
            switch self {
            case .buttonTap:   return 1104  // key press click
            case .hatch:       return 1025  // new mail
            case .rare:        return 1016  // tweet sent
            case .goldCoin:    return 1117  // payment success
            case .auctionBid:  return 1113  // sms received
            case .levelUp:     return 1001  // received message
            }
        }
    }

    private init() {}

    func play(_ effect: SoundEffect) {
        guard isEnabled else { return }

        // Try loading audio file from bundle
        if let url = Bundle.main.url(forResource: effect.rawValue, withExtension: "mp3") ??
                      Bundle.main.url(forResource: effect.rawValue, withExtension: "wav") ??
                      Bundle.main.url(forResource: effect.rawValue, withExtension: "caf") {
            do {
                audioPlayer = try AVAudioPlayer(contentsOf: url)
                audioPlayer?.play()
                return
            } catch {
                // Fall through to system sound
            }
        }

        // Fallback: system sound
        AudioServicesPlaySystemSound(effect.systemSoundFallback)
    }
}
