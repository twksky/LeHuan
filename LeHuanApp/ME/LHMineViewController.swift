//
//  LHMineViewController.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/20.
//

import UIKit

class LHMineViewController: LHBaseViewController,UITableViewDelegate,UITableViewDataSource {
    
    @IBOutlet weak var tableView: UITableView!
    
    var t1:String = "隐私协议".localized()
    var t2:String = "用户协议".localized()
    var t3:String = "关于我们".localized()
    var t4:String = "清空设备数据".localized()
    var t5:String = "设置".localized()
    var t6:String = "退出游客模式".localized()
    var t7:String = "举报".localized()
    
//    let fheadH:CGFloat = 96+10+96+10
    let fheadH:CGFloat = 160+40
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
//        self.fmakeTfunc("")
        tableView.delegate = self;
        tableView.dataSource = self
        tableView.register(UINib(nibName: "LHMineTableViewCell", bundle: nil), forCellReuseIdentifier: "LHMineTableViewCell")
        tableView.rowHeight = 68
        
        self.tableView.reloadData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.tableView.reloadData()
    }
       
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return fheadH;
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView:LHMineHeadView = LHMineHeadView.loadFromNib()
        headerView.lh_head_load()
        return headerView
    }
    
    //MARK: - UITableViewDataSource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int  {
        return 7
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell{
        
        let cell:LHMineTableViewCell = tableView.dequeueReusableCell(withIdentifier: "LHMineTableViewCell") as! LHMineTableViewCell
        switch indexPath.row{
        case 0:
            cell.ftext.text = t1
            break
        case 1:
            cell.ftext.text = t2
            break
        case 2:
            cell.ftext.text = t3
            break
        case 3:
            cell.ftext.text = t4
            break
        case 4:
            cell.ftext.text = t5
            break
        case 5:
            cell.ftext.text = t7
            break
        case 6:
            cell.ftext.text = t6
            break
        default:
            break
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        switch indexPath.row{
        case 0:
            lhyinsi()
            break
        case 1:
            lhyonghu()
            break
        case 2:
            fabout()
            break
        case 3:
            lhclearAct()
        case 4:
            lhSettingAct()
        case 5:
            lhReportAct()
            break
        case 6:
            lhExitActi()
            break
        default:
            break
        }
    }
    func lhReportAct() {
        LHHttp.POSTLOG(classString: String(describing: type(of: self)), methodString: "report reAct") { code, msg in
            Global_lh_Current_VC.view.showmsg("report success. Please wait for manual verification")
        } failure: { code, msg in
            Global_lh_Current_VC.view.showmsg("report success. Please wait for manual verification")
        }
    }
    func lhclearAct(){
        //clear sth
        let vc:LHClearACViewController = LHClearACViewController()
        Global_lh_Current_VC.navigationController?.pushViewController(vc, animated: true)
    }
    func lhExitActi(){
        FLoginTool.shared.swift_flogout()
    }
    func lhyinsi(){
        let web:LHWebViewController = LHWebViewController();
        let model:LHModel = LHModel(lhWebName: t1, furl: "https://tcsl.gxdaoqi.com/agreement/1?appId=3003");
        web.lh_Model = model;
        Global_lh_Current_VC.navigationController?.pushViewController(web, animated: true)
    }
    func lhyonghu(){
        let web:LHWebViewController = LHWebViewController();
        let model:LHModel = LHModel(lhWebName: t2, furl: "https://tcsl.gxdaoqi.com/agreement/2?appId=3003");
        web.lh_Model = model;
        Global_lh_Current_VC.navigationController?.pushViewController(web, animated: true)
    }
    func fabout(){
        let vc:LHAbtViewController = LHAbtViewController()
        Global_lh_Current_VC.navigationController?.pushViewController(vc, animated: true)
    }
    func lhSettingAct(){
        let vc:LHMineBotherViewController = LHMineBotherViewController()
        Global_lh_Current_VC.navigationController?.pushViewController(vc, animated: true)
    }


    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
