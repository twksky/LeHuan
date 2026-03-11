//
//  AudioRecord.swift
//  WaveDemo
//
//  Created by mac on 2017/8/11.
//  Copyright © 2017年 yolande. All rights reserved.
//

import UIKit
import AVFoundation
import Accelerate

protocol AudioRecordPortocol: NSObjectProtocol {
  func record(_ record: AudioRecord, voluem: Float)
}

class AudioRecord {
  
  public static let shared = AudioRecord()
  public weak var delegate: AudioRecordPortocol?
  private static let bufSize: Int = 4096
  private var engine: AVAudioEngine?
  
  private var averagePowerForChannel0: Float = 0.0
  private var averagePowerForChannel1: Float = 0.0
  
  private var minLevel: Float = 0.0
  private var maxLevel: Float = 0.0
  
  deinit { }
  
  public func record() {
    let session = AVAudioSession.sharedInstance()
    do {
//      try session.setCategory(AVAudioSessionCategoryPlayAndRecord)
        do {
            try session.setCategory(.playAndRecord, mode: .default, options: [])
        } catch {
            print("Failed to set audio session category: \(error.localizedDescription)")
        }
      try session.setPreferredSampleRate(44100)
      try session.setPreferredIOBufferDuration(0.1)
      try session.setActive(true)
      engine = AVAudioEngine()
    } catch {
      print("seesion设置")
      return
    }
    
    guard let input = engine?.inputNode else {
      print("input获取")
      return
    }
    
    let format = input.inputFormat(forBus: 0)
    input.installTap(onBus: 0, bufferSize:AVAudioFrameCount(AudioRecord.bufSize) , format: format) { [weak self] (buffer, when) in
      
      guard let this = self else {
        return
      }
      
      if let buf = buffer.floatChannelData?[0] {
        let frameLength = Int32(buffer.frameLength) / 2

        let levelLowpassTrig: Float = 0.5
        var avgValue: Float32 = 0
        vDSP_meamgv(buf, 1, &avgValue, vDSP_Length(frameLength))
        this.averagePowerForChannel0 = (levelLowpassTrig * ((avgValue==0) ? -100 : 20.0 * log10f(avgValue))) + ((1-levelLowpassTrig) * this.averagePowerForChannel0)

        let volume = min((this.averagePowerForChannel0 + Float(55))/55.0, 1.0)

        this.minLevel = min(this.minLevel, volume)
        this.maxLevel = max(this.maxLevel, volume)
        // 切回去, 更新UI
        DispatchQueue.main.async {
          this.delegate?.record(this, voluem: volume)
        }
      }
    }
    
    engine?.prepare()
    do {
      try engine?.start()
    } catch {
      print("engine启动")
    }
  }
  
  public func stop() {
    print("min: \(self.minLevel)")
    print("max: \(self.maxLevel)")
      engine?.inputNode.removeTap(onBus: 0)
    engine = nil
  }
  
}
