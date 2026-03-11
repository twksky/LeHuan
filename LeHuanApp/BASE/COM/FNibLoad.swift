//
//  FNibLoad.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/19.
//

import Foundation
import UIKit

protocol NibLoadable {
}
extension NibLoadable where Self : UIView {
    static func loadFromNib(_ nibname: String? = nil) -> Self {
//        print(nibname)
        let loadName = nibname == nil ? "\(self)" : nibname!
        return Bundle.main.loadNibNamed(loadName, owner: nil, options: nil)?.first as! Self
    }
}

