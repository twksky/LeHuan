//
//  LHTieziTableViewCell.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/23.
//

import UIKit

class LHTieziTableViewCell: UITableViewCell {
    
    @IBOutlet weak var lh_name: UILabel!
    
    @IBOutlet weak var lh_des: UILabel!
    
    @IBOutlet weak var lh_pic: UIImageView!
    
    var fmodel: LHModel = LHModel(){
        didSet{
            lh_name.text = fmodel.name
            lh_des.text = fmodel.ftext
            lh_pic.image = fmodel.image
        }
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
