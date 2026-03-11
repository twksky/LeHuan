//
//  LHDiQiuViewController.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/21.
//

import UIKit
import DBSphereTagCloudSwift
import Cupcake

class LHDiQiuViewController: LHBaseViewController {

//    @IBOutlet weak var lh_btn: FUniBtn!
//    @IBOutlet weak var lh_svga: LHAnimationSVGAView!
//    @IBOutlet weak var lh_loading: UILabel!
    
    @IBOutlet weak var lh_loading: UILabel!
    
    @IBOutlet weak var lh_btn: LHUniBtn!

    
    var lh_qiuView:DBSphereView?

    var viewarr:Array<UIView> = []
    var touchBool:Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()

        fmakeClearTfunc("各种各样".localized())
        self.lh_loading.text = self.lh_loading.text?.localized()
        self.lhact()
        // Do any additional setup after loading the view.
    }
    
    func lhact(){
        
        self.lh_loading.isHidden = false;
        self.view.addSubview(self.lh_loading)

        self.lh_ani_qiu_act(dataArr:["1","2","3","4","5","6","7","8","9","10"])
        
        self.lh_loading.isHidden = true;
        self.touchBool = false
        
    }
    
    func lh_ani_qiu_act(dataArr:[String]){

        self.lh_qiuView?.removeFromSuperview()
        self.lh_qiuView = DBSphereView(frame: CGRect(x: 40, y: SafeAreaTopHeight()+44, width: fScreenWidth-80, height: fScreenWidth-80))
        let sphereBackView = UIImageView.init(image: Img("bg_sphere"))
        sphereBackView.frame = CGRect(x: 0, y: 0, width: self.lh_qiuView!.w, height: self.lh_qiuView!.h)
        self.lh_qiuView?.addSubview(sphereBackView)
        self.view.addSubview(self.lh_qiuView!);
        
        self.viewarr.removeAll()
        
        dataArr.enumerated().forEach { index, _ in
            let btn = UIButton(type: .custom)
            btn.tag = index + 1
            btn.setBackgroundImage(UIImage(named: "lh_mu_\(btn.tag)"), for: .normal)
            btn.frame = CGRect(x: 0, y: 0, width: 102, height: 102)
            btn.corner = 51
            btn.backgroundColor = .clear
            btn.addTarget(self, action: #selector(fuserfunc), for: .touchUpInside)
            viewarr.append(btn)
        }
        
        for btn in self.viewarr {
            self.lh_qiuView!.addSubview(btn)
        }
        self.lh_qiuView!.setCloudTags(self.viewarr);

        
    }
    
    @objc func fuserfunc(btn: UIButton) {
        
        if touchBool {
            return
        }
        touchBool = true
        
        self.lh_qiuView!.timerStop()
        UIView.animate(withDuration: 0.15, animations: {
            btn.transform = CGAffineTransform(scaleX: 2, y: 2)
        }, completion: { _ in
            UIView.animate(withDuration: 0.15, animations: {
                btn.transform = CGAffineTransform(scaleX: 1, y: 1);
            }, completion: { _ in
                self.touchBool = false
                self.lh_qiuView!.timerStart()
            })
        })
        
        print("roomAct")
        
        let vc:LHMusicRoomViewController = LHMusicRoomViewController()
        vc.lh_musicID = btn.tag
        Global_lh_Current_VC.navigationController?.pushViewController(vc, animated: true)
        
        LHHttp.POSTLOG(classString: String(describing: type(of: self)), methodString: #function) { code, msg in
            print("++\(msg)")
        } failure: { code, msg in
            print("--\(msg)")
        }

        
    }

    @IBAction func ffreshfunc(_ sender: Any) {
        if touchBool {
            return
        }
        touchBool = true
        
        self.lhact()
        
        LHHttp.POSTLOG(classString: String(describing: type(of: self)), methodString: #function) { code, msg in
            print("++\(msg)")
        } failure: { code, msg in
            print("--\(msg)")
        }
        
    }
    
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
