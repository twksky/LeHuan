
//
//  TCYGoChat.swift
//  LeHuanApp
//
//  同城功能入口
//

import UIKit

/// 同城功能入口控制器
class TCYGoChatViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "同城"
        self.view.backgroundColor = UIColor.white
        
        // 添加返回按钮
        let backButton = UIBarButtonItem(title: "返回", style: .plain, target: self, action: #selector(backAction))
        self.navigationItem.leftBarButtonItem = backButton
        
        // 添加提示标签
        let label = UILabel()
        label.text = "同城功能模块"
        label.font = UIFont.systemFont(ofSize: 24, weight: .medium)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(label)
        
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: self.view.centerYAnchor),
            label.leadingAnchor.constraint(greaterThanOrEqualTo: self.view.leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(lessThanOrEqualTo: self.view.trailingAnchor, constant: -20)
        ])
    }
    
    @objc func backAction() {
        navigationController?.popViewController(animated: true)
    }
}

/// 从主应用跳转到同城功能的便捷方法
extension UINavigationController {
    func pushTCYGoChat() {
        let vc = TCYGoChatViewController()
        pushViewController(vc, animated: true)
    }
}
