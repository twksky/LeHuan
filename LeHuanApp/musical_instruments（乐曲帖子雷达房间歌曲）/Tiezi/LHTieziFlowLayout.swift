//
//  LHTieziFlowLayout.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/23.
//

import UIKit
import AlignedCollectionViewFlowLayout

class LHTieziFlowLayout: AlignedCollectionViewFlowLayout {
    
    public override init(horizontalAlignment: HorizontalAlignment = .left, verticalAlignment: VerticalAlignment = .center) {
        super.init()
        self.horizontalAlignment = horizontalAlignment
        self.verticalAlignment = verticalAlignment
        itemSize = CGSize(width: (fScreenWidth - CGFloat((lh_tiezi_Count+1))*lh_tiezi_gap)/CGFloat(lh_tiezi_Count), height: 410)
        self.sectionInset = UIEdgeInsets.init(top: lh_tiezi_gap, left: lh_tiezi_gap, bottom: lh_tiezi_gap, right: lh_tiezi_gap)
        self.scrollDirection = .vertical
        self.minimumLineSpacing = lh_tiezi_gap
        self.minimumInteritemSpacing = lh_tiezi_gap
    }
    
    required public init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        self.horizontalAlignment = .left
        self.verticalAlignment = .center
        itemSize = CGSize(width: (fScreenWidth - CGFloat((lh_tiezi_Count+1))*lh_tiezi_gap)/CGFloat(lh_tiezi_Count), height: 410)
        self.sectionInset = UIEdgeInsets.init(top: lh_tiezi_gap, left: lh_tiezi_gap, bottom: lh_tiezi_gap, right: lh_tiezi_gap)
        self.scrollDirection = .vertical
        self.minimumLineSpacing = lh_tiezi_gap
        self.minimumInteritemSpacing = lh_tiezi_gap
    }
    
}
