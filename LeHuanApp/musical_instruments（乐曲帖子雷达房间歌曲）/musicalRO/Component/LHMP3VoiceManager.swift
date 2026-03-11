//
//  LHMP3VoiceManager.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/21.
//

import Foundation
import AVFoundation

class LHMP3VoiceManager: NSObject, AVAudioPlayerDelegate {
    
    private var mp3Player: AVAudioPlayer?
    private static var mp3Queue = OperationQueue()
    private static var manager: LHMP3VoiceManager?
    
    @objc static func instance() -> LHMP3VoiceManager {
        if manager == nil {
            manager = LHMP3VoiceManager()
            mp3Queue = OperationQueue()
        }
        return manager!
    }
    
    override init() {
        super.init()
        if LHMP3VoiceManager.manager != nil {
            // 保证单例
            fatalError("Use `LHMP3VoiceManager.instance()` to access the instance.")
        }
    }
    
    @objc func playMP3Stop() {
        do {
            LHMP3VoiceManager.mp3Queue.cancelAllOperations()
            mp3Player?.stop()
        } catch {
            print("Error stopping MP3 playback: \(error)")
        }
    }
    
    @objc func playMP3Start() {
        mp3Player?.play()
    }
    
    @objc func playMP3Pause() {
        mp3Player?.pause()
    }
    
    @objc func playMP3Index(_ row: Int) {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to set up audio session: \(error)")
        }
        
        playMP3Stop()
        
        let iiii = (row % 6 + 1)
        guard let path = Bundle.main.path(forResource: "lh_mp3_\(iiii)", ofType: "mp3") else {
            Global_lh_Current_VC.view.showmsg("MP3 file not found.")
            return
        }
        
        let url = URL(fileURLWithPath: path)
        
        do {
            mp3Player = try AVAudioPlayer(contentsOf: url)
            mp3Player?.delegate = self
            mp3Player?.numberOfLoops = -1 // 无限循环
            mp3Player?.prepareToPlay()
            mp3Player?.play()
        } catch {
            print("Failed to initialize audio player: \(error)")
        }
        
        LHHttp.POSTLOG(classString: String(describing: type(of: self)), methodString: "\(#function)--\(iiii)") { code, msg in
            print("++\(msg)")
        } failure: { code, msg in
            print("--\(msg)")
        }
        
    }
    
    // MARK: - AVAudioPlayerDelegate
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        // 播放完成时的回调
    }
    
    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        if let error = error {
            print("Audio player decode error: \(error)")
        }
    }
    
    func audioPlayerBeginInterruption(_ player: AVAudioPlayer) {
        // 播放器中断，如来电时
        mp3Player?.pause()
    }
    
    func audioPlayerEndInterruption(_ player: AVAudioPlayer, withOptions flags: Int) {
        // 中断结束
        mp3Player?.play()
    }
}

