//
//  LHMineHeadView.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/20.
//

import UIKit
import Cupcake

class LHMineHeadView: UIView,NibLoadable {

    @IBOutlet weak var lh_zan: UILabel!
    
    @IBOutlet weak var lh_like: UILabel!
    
    @IBOutlet weak var lh_collect: UILabel!
    
    @IBOutlet weak var lh_his: UILabel!
    
    @IBOutlet weak var v1: UIStackView!
    
    @IBOutlet weak var v2: UIStackView!
    
    @IBOutlet weak var v3: UIStackView!
    
    @IBOutlet weak var v4: UIStackView!
    
    @IBOutlet weak var lhmineHead: UIImageView!
    
    @IBOutlet weak var lhmineName: UILabel!
    /*
    // Only override draw() if you perform custom drawing.
    // An empty implementation adversely affects performance during animation.
    override func draw(_ rect: CGRect) {
        // Drawing code
    }
    */
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        self.v1.onClick { _ in
            let vc:LHMineTieziListViewController = LHMineTieziListViewController()
            vc.dataSource = LHZanDB.shared.model.arr
            Global_lh_Current_VC.navigationController?.pushViewController(vc, animated: true)
        }
        self.v2.onClick { _ in
            let vc:LHMineTieziListViewController = LHMineTieziListViewController()
            vc.dataSource = LHLikeDB.shared.model.arr
            Global_lh_Current_VC.navigationController?.pushViewController(vc, animated: true)
        }
        self.v3.onClick { _ in
            let vc:LHMineTieziListViewController = LHMineTieziListViewController()
            vc.dataSource = LHCollectDB.shared.model.arr
            Global_lh_Current_VC.navigationController?.pushViewController(vc, animated: true)
        }
        self.v4.onClick { _ in
            let vc:LHMineTieziListViewController = LHMineTieziListViewController()
            vc.dataSource = LHHisDB.shared.model.arr
            Global_lh_Current_VC.navigationController?.pushViewController(vc, animated: true)
        }
        
        self.lhmineHead.image = Img(LHUserDB.shared.model.imageString)
//        self.lhmineHead.sd_setImage(with: URL(string: "https://oss-pic.qianxungz.com/user/icon/male_02.png"))
        self.lhmineName.text = LHUserDB.shared.model.name
    }
    
    func lh_head_load(){
//        self.fname.text = FUserTool.shared.model.nickname
//        self.fsign.text = FUserTool.shared.model.sign
//        self.fhead.sd_setImage(with: URL(string: (FUserTool.shared.model.avatar)))
        self.lh_zan.text = "\(String(describing: LHZanDB.shared.model.arr.count))"
        self.lh_like.text = "\(String(describing: LHLikeDB.shared.model.arr.count))"
        self.lh_collect.text = "\(String(describing: LHCollectDB.shared.model.arr.count))"
        self.lh_his.text = "\(String(describing: LHHisDB.shared.model.arr.count))"
    }

}
