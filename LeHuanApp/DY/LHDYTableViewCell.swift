//
//  LHDYTableViewCell.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/20.
//

import UIKit

class LHDYTableViewCell: UITableViewCell,UICollectionViewDataSource,UICollectionViewDelegate,SDPhotoBrowserDelegate {
    

    @IBOutlet weak private var label: UILabel!

    @IBOutlet weak var picH: NSLayoutConstraint!
    
    @IBOutlet weak var picCollectionView: UICollectionView!
    
    @IBOutlet weak var head: UIImageView!
    
    @IBOutlet weak var name: UILabel!
    @IBOutlet weak var time: UILabel!
    
    @IBOutlet weak var likebtn: UIButton!
    
    @IBOutlet weak var commentbtn: UIButton!
    
    @IBOutlet weak var bottommorebtn: UIButton!

    @IBOutlet weak var reportBtn: UIButton!
    
    var model:LHModel = LHModel(){
        didSet{
            label.text = model.content;
//            label.text = model.ftext;
            self.picH.constant = model.picHeighConstraint
            self.picCollectionView.reloadData()
            self.time.text = FAppTools.FnowDateToTime(ttime:model.createTime ?? 0);
            self.name.text = model.name
            self.head.image = model.image
            if model.likeCount > 0 {
                self.likebtn.color("#E83B39")
            }else{
                self.likebtn.color("#000000")
            }
            self.likebtn.str("Like(\(String(describing: model.likeCount)))")
            if model.collectCount > 0 {
                self.commentbtn.color("#E83B39")
            }else{
                self.commentbtn.color("#000000")
            }
            self.commentbtn.str("Collection(\(String(describing: model.collectCount)))")
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code

        self.picCollectionView.backgroundColor = UIColor.clear
        self.picCollectionView.delegate = self
        self.picCollectionView.dataSource = self
        let nib = UINib.init(nibName: "LHDYPicCollectionViewCell", bundle: nil)
        self.picCollectionView.register(nib, forCellWithReuseIdentifier: "LHDYPicCollectionViewCell")
        
        //pic cv 继续跳
//        self.picCollectionView.onClick { _ in
//            let model:LHModel = self.model
//            let vc:LHTieziContentViewController = LHTieziContentViewController()
//            vc.model = model;
//            Global_lh_Current_VC.navigationController?.pushViewController(vc, animated: true)
//        }
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleCustomTap))
        tapGesture.delegate = self
        picCollectionView.addGestureRecognizer(tapGesture)
    }
    
    @objc func handleCustomTap(_ gesture: UITapGestureRecognizer) {
        let location = gesture.location(in: picCollectionView)
        if let indexPath = picCollectionView.indexPathForItem(at: location) {
            print("Custom tap on item at \(indexPath)")
            collectionView(picCollectionView, didSelectItemAt: indexPath)
        }else{
            //pic cv 继续跳
            let model:LHModel = self.model
            let vc:LHTieziContentViewController = LHTieziContentViewController()
            vc.model = model;
            Global_lh_Current_VC.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.model.attachList.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell:LHDYPicCollectionViewCell = collectionView.dequeueReusableCell(withReuseIdentifier: "LHDYPicCollectionViewCell", for: indexPath) as! LHDYPicCollectionViewCell
        cell.fmodel = self.model.attachList[indexPath.row]
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        print(indexPath.row)
        let browser = SDPhotoBrowser()
        //显示图片UIImageView的父控件
        browser.sourceImagesContainerView =  self.picCollectionView
        
        //显示图片的总数量
        browser.imageCount = self.model.attachList.count
        
        //
        if self.model.attachList.count > (indexPath.item) {
            browser.currentImageIndex = (indexPath.item)
        }
        else
        {
            //要显示的当前图片下标位置
            browser.currentImageIndex = 0
        }
        
        browser.delegate = self
        browser.show()
        
    }
    
    //返回当前UIImageView显示的图片
    func photoBrowser(_ browser: SDPhotoBrowser!, placeholderImageFor index: Int) -> UIImage! {
        return self.model.attachList[index].image
    }
    
//    func photoBrowser(_ browser: SDPhotoBrowser!, highQualityImageURLFor index: Int) -> URL! {
//        return URL(string: self.model.attachList?[index].attachUrl ?? "")
//    }
    //act
    @IBAction func zanAct(_ sender: Any) {
        
        print("zanAct")
        
        if self.model.likeCount>0{
            self.model.likeCount = 0
            if let index = LHZanDB.shared.model.arr.firstIndex(where: { $0.lhid == self.model.lhid }) {
                LHZanDB.shared.model.arr.remove(at: index)
            }
        }else{
            self.model.likeCount = 1
            LHZanDB.shared.model.arr.append(self.model)
        }
        LHDyDB.shared.model = LHDyDB.shared.model;
        LHZanDB.shared.model = LHZanDB.shared.model;
        
        NotificationCenter.default.post(name: Notification.Name("LH-fresh"), object:nil)
    }
    
    @IBAction func collectAct(_ sender: Any) {
        print("collectAct")
        
        if self.model.collectCount>0{
            self.model.collectCount = 0
            if let index = LHCollectDB.shared.model.arr.firstIndex(where: { $0.lhid == self.model.lhid }) {
                LHCollectDB.shared.model.arr.remove(at: index)
            }
        }else{
            self.model.collectCount = 1
            LHCollectDB.shared.model.arr.append(self.model)
        }
        LHDyDB.shared.model = LHDyDB.shared.model;
        LHCollectDB.shared.model = LHCollectDB.shared.model;
        
        NotificationCenter.default.post(name: Notification.Name("LH-fresh"), object:nil)
    }
    
    @IBAction func roomAct(_ sender: Any) {
        
        print("roomAct")
        
        LHHttp.POSTLOG(classString: String(describing: type(of: self)), methodString: "\(String(describing: roomAct))----\(String(describing: self.model.lhid))") { code, msg in
            print("++\(msg)")
        } failure: { code, msg in
            print("--\(msg)")
        }
        
        let vc:LHMusicRoomViewController = LHMusicRoomViewController()
        vc.lh_musicID = self.model.lhid
        Global_lh_Current_VC.navigationController?.pushViewController(vc, animated: true)
    }
    @IBAction func reAct(_ sender: Any) {
        LHHttp.POSTLOG(classString: String(describing: type(of: self)), methodString: "\("report reAct")") { code, msg in
//            print("++\(msg)")
            Global_lh_Current_VC.view.showmsg("report success. Please wait for manual verification")
        } failure: { code, msg in
//            print("--\(msg)")
//            Global_lh_Current_VC.view.showmsg("report fail")
            Global_lh_Current_VC.view.showmsg("report success. Please wait for manual verification")
        }
    }
    
}
