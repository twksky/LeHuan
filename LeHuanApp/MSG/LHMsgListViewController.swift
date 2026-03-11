//
//  LHMsgListViewController.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/24.
//

import UIKit

class LHMsgListViewController: LHBaseViewController, UITableViewDelegate, UITableViewDataSource {
    
    var scrollView: UIScrollView!
    var tableView: UITableView!
    var msgList: [LHMessageModel] = []
    var unRead: Int = 0
    var databaseQueue: DispatchQueue!

    var onlineArr: Set<LHOnlineModel> = []
    
    @IBOutlet weak var LH_bg: UIImageView!
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        Global_pushUid = 0
        loadData()
        checkNotFunc()
        lh_db_query_ChatMessageDeList()
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        fmakeTfunc("列表".localized())
        
        if lh_db_Global_Var_DatabaseQueue == nil {
            lh_db_Global_Var_DatabaseQueue = DispatchQueue(label: "cn_HuanApp_queue")
        }
        databaseQueue = lh_db_Global_Var_DatabaseQueue
        
        tableViewUI()

    }
    
    func refreshFunc(with noti: Notification) {
        let model = noti.object as! LHMessageModel
        for mmm in msgList {
            if mmm.caozUID == model.caozUID {
                mmm.deliveryState = model.deliveryState
                break
            }
        }
        tableView.reloadData()
    }
    
    func checkNotFunc() {
        // TODO: Add your check logic here
        UIView.animate(withDuration: 0.3) {
            self.tableView.frame.size.height = self.scrollView.frame.height
            self.tableView.frame.origin.y = 0
        }
    }
    
    func LHCheckAct() -> Bool {
        let userDefault = UserDefaults.standard
        let now = Date()
        if let agoDate = userDefault.object(forKey: "nowDate") as? Date {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd"
            
            let ageDateString = dateFormatter.string(from: agoDate)
            let nowDateString = dateFormatter.string(from: now)
            
            return ageDateString != nowDateString
        }
        return true
    }
    
    func needClose() {
        let nowDate = Date()
        let dataUser = UserDefaults.standard
        dataUser.set(nowDate, forKey: "nowDate")
        dataUser.synchronize()
    }
    
    func hf_goSysSettingFunc() {
        if let url = URL(string: UIApplication.openSettingsURLString), UIApplication.shared.canOpenURL(url) {
            if #available(iOS 10.0, *) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            } else {
                UIApplication.shared.openURL(url)
            }
        }
    }
    
    func unReadDot(_ unR: Int) {
        unRead = unR
        UIApplication.shared.applicationIconBadgeNumber = unR
    }
    
    func lh_db_Active() {
        checkNotFunc()
    }
    
//    func refreshFunc(with noti: Notification) {
//        let model = noti.object as! LHMessageModel
//        model.unRead = 0
//        let online = LHOnlineModel()
//        online.status = "lhOline_On"
//        online.userId = model.caozUID
//        onlineArr.insert(online)
//        kMiSuccessBlock {
//            self.lh_db_query_ChatMessageDeList()
//        }
//    }
    
//    func refreshFunc(with noti: Notification) {
//        let model = noti.object as! LHMessageModel
//        if model.socketEnum == .notice {
//            model.unRead = 0
//            kMiSuccessBlock {
//                self.lh_db_query_ChatMessageDeList()
//            }
//        } else if model.sendUser.userId == Global_pushUid {
//            model.unRead = 0
//            kMiSuccessBlock {
//                self.lh_db_query_ChatMessageDeList()
//            }
//        } else {
//            lh_db_query_ChatMessageDeList()
//        }
//    }
    
    func kMiSuccessBlock(successBlock: @escaping () -> Void) {
        databaseQueue.async {
            
            LHDBManager.shared().lh_db_query_ChatMessageDeListModelWithuid(Global_pushUid) { mm in
                mm.unRead = 0
                LHDBManager.shared().lh_db_update(toListModel: mm, withuid: Global_pushUid) {
                    DispatchQueue.main.async {
                        successBlock()
                    }
                }
            }

        }
    }
    
    func loadData() {
        // TODO: Implement data loading
    }
    
    func lh_db_query_ChatMessageDeList() {
        databaseQueue.async {
            
            LHDBManager.shared().lh_db_query_ChatMessageDeListSuccessBlock { list in
                DispatchQueue.main.async {
                    self.msgList.removeAll()
                    var unR = 0
                    for model in list {
                        unR += Int(model.unRead)
                        self.msgList.append(model)
                    }
                    self.unReadDot(unR)
                    self.lhAddSthMSGWithSysFunc()
                    self.tableView.reloadData()
                }
            }
        }
    }
    
    func lhAddSthMSGWithSysFunc() {
        var sysModel: LHMessageModel?
        for model in msgList {
            if model.socketEnum == .notice {
                sysModel = model
                break
            }
        }
        
        if sysModel == nil {
            sysModel = LHMessageModel()
            sysModel?.socketEnum = .notice
            sysModel?.sendUser = LHSamlUsrModel()
            sysModel?.sendUser.userId = Go_Socket_MSG_UID.sys.rawValue
            msgList.append(sysModel!)
            // Add other system messages...
            
            var sysModel1 = LHMessageModel()
            sysModel1.socketEnum = .notice
            sysModel1.sendUser = LHSamlUsrModel()
            sysModel1.sendUser.userId = Go_Socket_MSG_UID.sys_1.rawValue
            msgList.append(sysModel1)
            
            var sysModel2 = LHMessageModel()
            sysModel2.socketEnum = .notice
            sysModel2.sendUser = LHSamlUsrModel()
            sysModel2.sendUser.userId = Go_Socket_MSG_UID.sys_2.rawValue
            msgList.append(sysModel2)
            
            var sysModel3 = LHMessageModel()
            sysModel3.socketEnum = .notice
            sysModel3.sendUser = LHSamlUsrModel()
            sysModel3.sendUser.userId = Go_Socket_MSG_UID.sys_3.rawValue
            msgList.append(sysModel3)
            
//            var sysModel4 = LHMessageModel()
//            sysModel4.socketEnum = .notice
//            sysModel4.sendUser = LHSamlUsrModel()
//            sysModel4.sendUser.userId = Go_Socket_MSG_UID.sys_4.rawValue
//            msgList.append(sysModel4)
            
        } else {
            msgList.removeAll { $0 == sysModel }
            msgList.insert(sysModel!, at: 0)
        }
    }
    
    func tableViewUI() {
        let scrollViewHeight = view.frame.height - tabBarController!.tabBar.frame.height - SafeAreaBottom()
        scrollView = UIScrollView(frame: CGRect(x: 0, y: basennn.frame.height, width: view.frame.width, height: scrollViewHeight))
        scrollView.contentSize = CGSize(width: view.frame.width, height: scrollViewHeight)
        scrollView.isPagingEnabled = true
        scrollView.backgroundColor = .white
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.bounces = false
        scrollView.delegate = self
        view.addSubview(scrollView)
        
        tvWithCell("LHMessageListTableViewCell", index: 0)
    }
    
    func tvWithCell(_ cell: String, index: Int) {
        let tableView = UITableView(frame: CGRect(x: view.frame.width * CGFloat(index), y: 0, width: scrollView.frame.width, height: scrollView.frame.height), style: .plain)
        if index == 0 {
            self.tableView = tableView
        }
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UINib(nibName: cell, bundle: nil), forCellReuseIdentifier: cell)
        scrollView.addSubview(tableView)
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableView == self.tableView {
            LH_bg.isHidden = msgList.count > 0
            return msgList.count
        } else {
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return indexPath.row == 0 ? 74 : 98
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "LHMessageListTableViewCell", for: indexPath) as! LHMessageListTableViewCell
        cell.model = msgList[indexPath.row]
        
        for online in onlineArr {
            if online.userId == msgList[indexPath.row].caozUID {
                if online.status == "lhOline_On" {
                    msgList[indexPath.row].online = online
                    cell.lh_online_act()
                } else {
                    cell.lh_No_online_act()
                }
                break
            }
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let model = msgList[indexPath.row]
        if model.unRead > 0 {
            unReadDot(unRead - Int(model.unRead))
            model.unRead = 0
            lhAddSthMSGWithSysFunc()
            tableView.reloadData()
            databaseQueue.async {
                LHDBManager.shared().lh_db_update(toListModel: model, withuid: model.caozUID) {
                    
                }
            }
        }
        
        if (indexPath.row == 0) {
            self.view.showmsg("no new system messages")
            return;
        }
        
        let toUid = model.caozUID
        let vc = LHMusicRoomViewController()
        vc.lh_musicID = Int((model.sendUser.userId + 1) % 12)
        navigationController?.pushViewController(vc, animated: true)
    }
    
    func deleteLocalGroup(at indexPath: IndexPath) {
        // Implement deletion logic
    }
    
    func markerRead(with indexPath: IndexPath, model: LHMessageModel) {
        if model.unRead > 0 {
            unRead -= Int(model.unRead)
            model.unRead = 0
        } else {
            unRead += 1
            model.unRead = 1
        }
        databaseQueue.async {
            LHDBManager.shared().lh_db_update(toListModel: model, withuid: model.caozUID) {
                
            }
        }
    }
}

