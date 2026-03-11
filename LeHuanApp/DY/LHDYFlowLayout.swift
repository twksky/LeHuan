//
//  LHDYFlowLayout.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/20.
//

import UIKit
import AlignedCollectionViewFlowLayout

class LHDYFlowLayout: AlignedCollectionViewFlowLayout {
    
    let fdygap:CGFloat = 12
    
    let fdyw:CGFloat = (12+80)

    public override init(horizontalAlignment: HorizontalAlignment = .left, verticalAlignment: VerticalAlignment = .center) {
        super.init()
        self.horizontalAlignment = horizontalAlignment
        self.verticalAlignment = verticalAlignment
        itemSize = CGSize(width: (fScreenWidth - (2*fdygap+fdyw+fdyw))/3, height: (fScreenWidth - (2*fdygap+fdyw))/3)
        self.sectionInset = UIEdgeInsets.init(top: 0, left: 0, bottom: 0, right: 0)
        self.scrollDirection = .vertical
        self.minimumLineSpacing = 0
        self.minimumInteritemSpacing = 0
    }
    
    required public init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        self.horizontalAlignment = .left
        self.verticalAlignment = .center
        itemSize = CGSize(width: (fScreenWidth - (2*fdygap+fdyw))/3, height: (fScreenWidth - (2*fdygap+fdyw))/3)
        self.sectionInset = UIEdgeInsets.init(top: 0, left: 0, bottom: 0, right: 0)
        self.scrollDirection = .vertical
        self.minimumLineSpacing = 0
        self.minimumInteritemSpacing = 0
    }
    
}
