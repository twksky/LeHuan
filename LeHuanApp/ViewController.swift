//
//  ViewController.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/19.
//

import UIKit
import Cupcake

import YYModel

class ViewController: LHBaseViewController {

    @IBOutlet weak var user: UIView!
    
    @IBOutlet weak var privateLabel: UIView!
    
    @IBOutlet weak var agreeCheckbox: UIButton!
    
    @IBOutlet weak var lhuserLabel: UILabel!
    
    @IBOutlet weak var lhBtn: LHUniBtn!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.view.backgroundColor = UIColor.cyan
        
        let attStr = AttStr(Str("%@ & %@ ","用户协议".localized(),"隐私协议".localized())).select("User Agreement").color("#FFFFFF").select("Privacy Agreement").color("#FFFFFF")
        self.lhuserLabel.attributedText = attStr
        self.lhuserLabel.sizeToFit()
        
        // 同意协议勾选：点击切换 ☐ / ☑️
        self.agreeCheckbox.addTarget(self, action: #selector(agreeCheckboxTapped), for: .touchUpInside)
        self.agreeCheckbox.isSelected = false
        self.agreeCheckbox.setTitle("☐", for: .normal)
        self.agreeCheckbox.setTitle("☑️", for: .selected)
        
        self.user.onClick { _ in
            let web:LHWebViewController = LHWebViewController();
            let model:LHModel = LHModel(lhWebName: "用户协议".localized(), furl: "https://tcsl.gxdaoqi.com/agreement/2?appId=3003");
            web.lh_Model = model;
            self.navigationController?.pushViewController(web, animated: true)
        }
        self.privateLabel.onClick { _ in
            let web:LHWebViewController = LHWebViewController();
            let model:LHModel = LHModel(lhWebName: "隐私协议".localized(), furl: "https://tcsl.gxdaoqi.com/agreement/1?appId=3003");
            web.lh_Model = model;
            self.navigationController?.pushViewController(web, animated: true)
        }
        
        self.lh_socket_run()
        
        if (LHCache.lh_config_review()){
            print("申")
            self.lhBtn.str("Enter with Tourist")
            self.lhBtn.isHidden = false
        }else{
            print("非申")
            self.lhBtn.isHidden = true
//            self.lh_goooooooooo()
            FLoginTool.shared.swift_flogin()
        }
    }
    
    func lh_socket_run(){
        LHSocketTool.lrun { result in
            
            LHSocketProxy.lreadData()
            
        } failure: { result in
            
        }

    }

    @objc private func agreeCheckboxTapped() {
        agreeCheckbox.isSelected.toggle()
    }
    
    @IBAction func lhAction(_ sender: Any) {
        guard agreeCheckbox.isSelected else {
            let message = "请先阅读并勾选用户协议和隐私协议后再进入".localized()
            let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "取消".localized(), style: .cancel))
            alert.addAction(UIAlertAction(title: "同意协议".localized(), style: .default) { [weak self] _ in
                self?.agreeCheckbox.isSelected = true
            })
            present(alert, animated: true)
            return
        }
        FLoginTool.shared.swift_flogin()
    }
    
    deinit {
        print("控制器-Main-deinit- \(String(describing: type(of: self)))")
    }
}

