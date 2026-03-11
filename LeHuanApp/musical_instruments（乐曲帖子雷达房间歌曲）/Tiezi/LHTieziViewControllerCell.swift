//
//  LHTieziViewControllerCell.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/24.
//

import UIKit

class LHTieziViewControllerCell: UICollectionViewCell {
    public static let Iden = "LHTieziViewControllerCell"
    
    public var image: UIImage? {
        set { _imageView.image = newValue }
        get { _imageView.image }
    }
    var textViewText:String = ""
    
    public var bgView: UIView { _bgView }
    
    private let _bgView: UIView = {
        let view = UIView()
        let layer = view.layer
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.4
        layer.shadowOffset = CGSize(width: 0, height: 1)
        return view
    }()
    
    private let _imageView: UIImageView = {
        let view = UIImageView()
        view.contentMode = .scaleAspectFill
        let layer = view.layer
        layer.cornerRadius = 15.0
        layer.masksToBounds = true
        return view
    }()
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        _bgView.frame = CGRect(x: 0.0, y: 0.0, width: (fScreenWidth - CGFloat((lh_tiezi_Count+1))*lh_tiezi_gap)/CGFloat(lh_tiezi_Count), height: 410)
        contentView.addSubview(_bgView)
        _imageView.frame = _bgView.bounds
        _bgView.addSubview(_imageView)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
