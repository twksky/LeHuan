//
//  LHMineNoBotherCell.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/24.
//

import UIKit

class LHMineNoBotherCell: UITableViewCell {

    @IBOutlet weak var ftext: UILabel!
    
    @IBOutlet weak var fsw: UISwitch!
    
    var model:LHModel?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.lh_none_line()
    }
    
    @IBAction func fswFunc(_ sender: Any) {
        
        UserDefaults.standard.set(self.fsw.isOn, forKey: self.ftext.text!)
        
        LHHttp.POSTLOG(classString: String(describing: type(of: self)), methodString: "\(String(describing: self.ftext.text))") { code, msg in
            print("++\(msg)")
        } failure: { code, msg in
            print("--\(msg)")
        }

    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
