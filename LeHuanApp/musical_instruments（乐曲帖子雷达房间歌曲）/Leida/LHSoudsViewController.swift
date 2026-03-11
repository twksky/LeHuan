//
//  LHSoudsViewController.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/21.
//

import UIKit

import AVFoundation
import ShazamKit

@available(iOS 15.0, *)
class LHSoudsViewController: LHBaseViewController,SHSessionDelegate {
    
    @IBOutlet weak var lh_svga: LHAnimationSVGAView!
    
    private let audioEngine = AVAudioEngine()
    private let shazamSession = SHSession()
    
    @IBOutlet weak var lh_NO_rhythm: UIView!
    
    @IBOutlet weak var lh_rhythm: UILabel!//
    
    @IBOutlet weak var waveView: WaveView!
    
    var ccccc:NSInteger = 0//50
    var bbbbb:NSInteger = 0
    
    var apt_apt:NSInteger = 0
    
    override func viewWillDisappear (_ animated: Bool) {
        super.viewWillDisappear(animated)
        AudioRecord.shared.stop()
        self.waveView.stop()
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AudioRecord.shared.record()
        self.waveView.begin()
        self.waveView.isHidden = false;
//        if self.ccccc <= 0 {
            self.lh_rhythm.text = "recognizing..."
//        }else{
//            self.lh_rhythm.text = "recognizing_progress\n(\(self.ccccc*2)/100)"
//        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.fmakeClearTfunc("拾曲".localized())
        
//        shazamSession.delegate = self
        
        lh_svga.animationStillWithSVGA(svgaName:"lh_leida")
        // Do any additional setup after loading the view.
//        startListening()
       
//        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
//            self.lh_rhythm.isHidden = true;
//            self.lh_NO_rhythm.isHidden = false
//            self.waveView.isHidden = true;
//        }
        
        self.waveView.waveColor = UIColor.red
        
        AudioRecord.shared.delegate = self
//        AudioRecord.shared.record()
//        self.waveView.begin()
    }
    
    @IBAction func lh_going_rom(_ sender: Any) {
        LHHttp.POSTLOG(classString: String(describing: type(of: self)), methodString: #function) { code, msg in
            print("++\(msg)")
        } failure: { code, msg in
            print("--\(msg)")
        }
        let vc:LHMusicRoomViewController = LHMusicRoomViewController()
        vc.lh_musicID = LH_RandomNO0(12)
        Global_lh_Current_VC.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func lh_retry(_ sender: Any) {
        LHHttp.POSTLOG(classString: String(describing: type(of: self)), methodString: #function) { code, msg in
            print("++\(msg)")
        } failure: { code, msg in
            print("--\(msg)")
        }
        
        self.lh_NO_rhythm.isHidden = true;
        self.lh_rhythm.isHidden = false
        self.waveView.isHidden = false;
        self.lh_rhythm.text = "recognizing..."
        AudioRecord.shared.record()
        self.waveView.begin()
//        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
//            self.lh_rhythm.isHidden = true;
//            self.lh_NO_rhythm.isHidden = false
//            self.waveView.isHidden = true;
//        }
    }
    
    
//    func startListening() {
//        do {
//            // 设置音频输入
//            let inputNode = audioEngine.inputNode
//            let format = inputNode.outputFormat(forBus: 0)
//            
//            // 连接 ShazamKit 的音频输入
//            inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, time in
//                self.shazamSession.matchStreamingBuffer(buffer, at: time)
//            }
//            
//            // 启动音频引擎
//            audioEngine.prepare()
//            try audioEngine.start()
////            lh_svga.animationStillWithSVGA(svgaName:"pipei")
//            self.waveView.isHidden = false;
//            print("Listening for music...")
//        } catch {
//            lh_svga.stop()
//            self.waveView.isHidden = true;
//            print("Error starting audio engine: \(error.localizedDescription)")
//        }
//    }
//    func stopListening() {
//        lh_svga.stop()
//        audioEngine.stop()
//        audioEngine.inputNode.removeTap(onBus: 0)
//        self.waveView.isHidden = true;
//        print("Stopped listening.")
//    }
    
    // MARK: - SHSessionDelegate
    
//    func session(_ session: SHSession, didFind match: SHMatch) {
//        if let mediaItem = match.mediaItems.first {
//            print("Song recognized:")
//            print("Title: \(mediaItem.title ?? "Unknown")")
//            print("Artist: \(mediaItem.artist ?? "Unknown")")
//            //                print("Album: \(mediaItem.albumTitle ?? "Unknown")")
//        }
////        stopListening()
//    }
    
//    func session(_ session: SHSession, didNotFindMatchFor signature: SHSignature) {
//        print("No match found.")
//        stopListening()
//    }


    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}

@available(iOS 15.0, *)
extension LHSoudsViewController: AudioRecordPortocol {
    
    func record(_ record: AudioRecord, voluem: Float) {
        waveView.level = CGFloat(voluem)
        print("volue: \(voluem)")
        if (voluem>0.4){
            self.apt_apt = (self.apt_apt+1)
        }
        if (voluem>=0.33){
            self.ccccc = (self.ccccc+1)
            if ((self.bbbbb/3) > (self.ccccc*2)) {
                self.lh_rhythm.text = "recognizing_progress\n(\(self.bbbbb/3)/100)"
            }else{
                self.lh_rhythm.text = "recognizing_progress\n(\(self.ccccc*2)/100)"
            }
        }
        if (voluem<=0.23){
            self.bbbbb = (self.bbbbb+1)
            if self.bbbbb == 280{
                self.view.showmsg("The music is too low");
            }
            if ((self.bbbbb/3) > (self.ccccc*2)) {
                self.lh_rhythm.text = "recognizing_progress\n(\(self.bbbbb/3)/100)"
            }else{
                self.lh_rhythm.text = "recognizing_progress\n(\(self.ccccc*2)/100)"
            }
        }
        if self.bbbbb >= 300 {
            //无音乐
            self.lh_rhythm.isHidden = true;
            self.lh_NO_rhythm.isHidden = false
            self.waveView.isHidden = true;
            self.ccccc = 0
            self.bbbbb = 0
            self.apt_apt = 0
            AudioRecord.shared.stop()
            self.waveView.stop()
            return
        }
        if self.ccccc >= 50 {
            //识别音乐
//            self.lh_rhythm.isHidden = true;
//            self.lh_NO_rhythm.isHidden = false
            self.waveView.isHidden = true;
//            self.ccccc = 0
//            self.bbbbb = 0
//            self.apt_apt = 0
//            AudioRecord.shared.stop()
//            self.waveView.stop()
//            return
            self.ccccc = 0
            self.bbbbb = 0
//            self.apt_apt = 0
            AudioRecord.shared.stop()
            self.waveView.stop()
            
            var vc:LHQuziViewController = LHQuziViewController()
            vc.musid = self.apt_apt%12;
            self.navigationController?.pushViewController(vc, animated: true)
            
            self.apt_apt = 0
            return
        }
    }
}

