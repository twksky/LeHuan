//
//  LHUniBtn.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/20.
//

import UIKit
import Cupcake

class LHUniBtn: UIButton {
    
    override func awakeFromNib() {
        super.awakeFromNib()
        lhConfigMain()
    }
    override init(frame: CGRect) {
        super.init(frame: frame)
        lhConfigMain()
    }
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        lhConfigMain()
    }
    override func layoutSubviews() {
        super.layoutSubviews()
        corner = self.h / 2.0
    }
    
    //页面主按钮配置
    @objc func lhConfigMain(){
        setBackgroundImage(lhbtnbgAct(color1: Color("#F0306B"),color2: Color("#E35D31")),for: .normal)
        setBackgroundImage(lhbtnbgAct(color1: Color("#F0306B"),color2: Color("#E35D31")),for: .highlighted)
        setBackgroundImage(lhbtnbgAct(color1: Color("#D9D9D9"),color2: Color("#D9D9D9")),for: .disabled)
        color("white")
        highColor("white")
        setTitleColor(Color("white"),for: .disabled)
    }
    
    @objc func configForCancel(){
        setBackgroundImage(lhbtnbgAct(color1: Color("clear"),color2: Color("clear")),for: .normal)
        setBackgroundImage(lhbtnbgAct(color1: Color("clear"),color2: Color("clear")),for: .highlighted)
        setBackgroundImage(lhbtnbgAct(color1: Color("clear"),color2: Color("clear")),for: .disabled)
        color("black")
        highColor("black")
        setTitleColor(Color("black"),for: .disabled)
    }

    //room
    @objc func lhRoomAct(){
        self.borderWidth = 0;
        setBackgroundImage(lhbtnbgAct(color1: Color("#FFDF26"),color2: Color("#FAAA36")),for: .normal)
        setBackgroundImage(lhbtnbgAct(color1: Color("#FFDF26"),color2: Color("#FAAA36")),for: .highlighted)
        setBackgroundImage(lhbtnbgAct(color1: Color("#FFDF26"),color2: Color("#FAAA36")),for: .disabled)
        color("white")
        highColor("white")
        setTitleColor(Color("#FFFFFF"),for: .disabled)
    }
    @objc func lhRoomHuiseAct(){
        self.borderWidth = 0;
        setBackgroundImage(lhbtnbgAct(color1: Color("#D5D5D5"),color2: Color("#B5B5B5")),for: .normal)
        setBackgroundImage(lhbtnbgAct(color1: Color("#D5D5D5"),color2: Color("#B5B5B5")),for: .highlighted)
        setBackgroundImage(lhbtnbgAct(color1: Color("#D5D5D5"),color2: Color("#B5B5B5")),for: .disabled)
        color("white")
        highColor("white")
        setTitleColor(Color("#FFFFFF"),for: .disabled)
    }
    
    /*
    // Only override draw() if you perform custom drawing.
    // An empty implementation adversely affects performance during animation.
    override func draw(_ rect: CGRect) {
        // Drawing code
    }
    */
    //私有方法
    private func lhbtnbgAct(color1:UIColor!,color2:UIColor!) -> UIImage{
        let v = UIView.init(frame: CGRect.init(x: 0,y: 0,width: fScreenWidth - 64,height: self.h))
        
        // 背景渐变
        let bgC = CAGradientLayer.init()
        bgC.frame = CGRect.init(x: 0,y: 0,width: fScreenWidth - 64,height: self.h)
        //设置渐变颜色方向
        bgC.startPoint = CGPoint.init(x: 0,y: 0.5)
        bgC.endPoint = CGPoint.init(x: 1,y: 0.5)
        //设定颜色组
        bgC.colors = [color1.cgColor,color2.cgColor]
        bgC.locations = [NSNumber.init(value: 0.0),NSNumber.init(value: 1.0)];
        v.layer.insertSublayer(bgC,at: 0)
        UIGraphicsBeginImageContext(v.bounds.size)
        v.layer.render(in: UIGraphicsGetCurrentContext()!)
        let imgae = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return imgae!
    }

}
