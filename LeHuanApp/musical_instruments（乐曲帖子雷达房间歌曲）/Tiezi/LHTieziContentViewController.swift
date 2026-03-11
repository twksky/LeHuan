//
//  LHTieziContentViewController.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/24.
//

import UIKit

class LHTieziContentViewController: LHBaseViewController {
    
    var model:LHModel = LHModel()
    
//    lazy var dataSource:[LHModel] = LHTieDB.shared.model.arr
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.fmakeTfunc(model.name)
        
//        LHHisDB.shared.model.arr.append(self.model)
        LHHisDB.shared.model.arr.insert(self.model, at: 0)
        LHHisDB.shared.model = LHHisDB.shared.model;
        
        // 创建一个滚动视图
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        // 约束滚动视图
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor,constant: SafeAreaTop()+56),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        // 创建一个堆栈视图作为内容容器
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.distribution = .equalSpacing
        stackView.spacing = 20
        stackView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stackView)
        
        // 约束堆栈视图
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            stackView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            stackView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor)
        ])
        
        // 添加图文混搭内容
//        for i in 1...1 {
        
        let imageString = model.attachList.first?.imageString ?? model.imageString
        let contentView = createContentView(imageName: imageString, text: "\(model.ftext).")
        stackView.addArrangedSubview(contentView)

//        }
    }
    
    private func createContentView(imageName: String, text: String) -> UIView {
        // 创建容器视图
        let contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        // 创建图片视图
        let imageView = UIImageView()
        imageView.image = UIImage(named: imageName)
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        
        // 创建标签
        let label = UILabel()
        label.text = text
        label.numberOfLines = 0
        label.textAlignment = .center
        label.font = UIFont.systemFont(ofSize: 16)
        label.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加到容器视图
        contentView.addSubview(imageView)
        contentView.addSubview(label)
        
        // 设置约束
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            imageView.heightAnchor.constraint(equalToConstant: fScreenWidth),
            
            label.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 10),
            label.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            label.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
        
        return contentView
    }
}

