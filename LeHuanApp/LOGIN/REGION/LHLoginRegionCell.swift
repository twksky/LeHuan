//
//  LHLoginRegionCell.swift
//  LeHuanApp
//
//  Created by twksky on 2025/1/6.
//

import UIKit
import Cupcake

class LHLoginRegionCell: UITableViewCell {
    
    private var cityLabel: UILabel?
    var cityName: String?{
        willSet{
            cityLabel?.text = newValue
        }
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        backgroundColor = Color("#FFFFFF")
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = UITableViewCell.SelectionStyle.none
        creatUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        creatUI()
    }

    func creatUI() {
        cityLabel = UILabel()
        cityLabel?.textColor = Color("#333333")
        cityLabel?.font = Font(14)
        cityLabel?.backgroundColor = Color("#FFFFFF")
        //    self.contentView.backgroundColor = Color(@"#232226");
        if let cityLabel = cityLabel {
            contentView.addSubview(cityLabel)
        }
        cityLabel?.makeCons({ make in
            make.top.bottom.right.equal(contentView)
            make.left.equal(contentView).offset(12)
        })
        backgroundColor = Color("#FFFFFF")
        self.lh_none_line()
    }
    
}
