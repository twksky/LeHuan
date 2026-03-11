//
//  LHQuziViewController.swift
//  LeHuanApp
//
//  Created by twksky on 2025/1/17.
//

import UIKit
import Cupcake

class LHQuziViewController: LHBaseViewController {
    
    var musid = 0;

    @IBOutlet weak var puziIMG: UIImageView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        self.fmakeClearTfunc("识别结果".localized())
        
        self.puziIMG.img(Str("staff\(self.musid+1)"));
    }

    @IBAction func goRomAct(_ sender: Any) {
        LHHttp.POSTLOG(classString: String(describing: type(of: self)), methodString: #function) { code, msg in
            print("++\(msg)")
        } failure: { code, msg in
            print("--\(msg)")
        }
        let vc:LHMusicRoomViewController = LHMusicRoomViewController()
        vc.lh_musicID = musid
        Global_lh_Current_VC.navigationController?.pushViewController(vc, animated: true)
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
