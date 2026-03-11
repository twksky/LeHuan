//
//  LHDYPicCollectionViewCell.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/20.
//

import UIKit
import SDWebImage

class LHDYPicCollectionViewCell: UICollectionViewCell {

    @IBOutlet weak var img: UIImageView!
    
    var fmodel:MomentListAttachResponse? = MomentListAttachResponse(){
        didSet{
//            self.img .sd_setImage(with:URL(string:fmodel?.attachUrl ?? ""))
            self.img.image = fmodel?.image
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
}
