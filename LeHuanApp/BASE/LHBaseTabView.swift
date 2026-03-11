//
//  LHBaseTabView.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/20.
//

import UIKit

class LHBaseTabView: UIView,NibLoadable {

    /*
    // Only override draw() if you perform custom drawing.
    // An empty implementation adversely affects performance during animation.
    override func draw(_ rect: CGRect) {
        // Drawing code
    }
    */
    @IBOutlet weak var icon: UIImageView!
    
    @IBOutlet weak var label: UIButton!
    
}
