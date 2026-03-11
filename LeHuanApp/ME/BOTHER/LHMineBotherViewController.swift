//
//  LHMineBotherViewController.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/24.
//

import UIKit

class LHMineBotherViewController: LHBaseViewController,UITableViewDelegate,UITableViewDataSource {
    
    @IBOutlet weak var tableView: UITableView!
    
    var t1:String = "系统消息推送".localized()
    var t2:String = "新帖子推送".localized()
    var t3:String = "热门资讯".localized()
    var t4:String = "更新推送".localized()
    var t5Report:String = "举报".localized()
    
    lazy var dataSource:NSMutableArray = []{
        didSet{
            self.tableView.reloadData()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        self.fmakeClearTfunc("设置".localized())

        tableView.delegate = self;
        tableView.dataSource = self
        tableView.register(UINib(nibName: "LHMineNoBotherCell", bundle: nil), forCellReuseIdentifier: "LHMineNoBotherCell")
        tableView.rowHeight = 56
        tableView.fmakeF ({
            self.lh_bother_data()
            
        }, load: nil)
        tableView.backgroundColor = UIColor.clear

        self.dataSource.add(LHModel(ftext:t1,fsw:UserDefaults().bool(forKey: t1),ftype: "lh_bother1"));
        self.dataSource.add(LHModel(ftext:t2,fsw:UserDefaults().bool(forKey: t2),ftype: "lh_bother2"));
        self.dataSource.add(LHModel(ftext:t3,fsw:UserDefaults().bool(forKey: t3),ftype: "lh_bother3"));
        self.dataSource.add(LHModel(ftext:t4,fsw:UserDefaults().bool(forKey: t4),ftype: "lh_bother4"));
        self.dataSource.add(LHModel(ftext:t5Report,fsw:false,ftype: "lh_report"));

        self.tableView.backgroundColor = UIColor.clear
        self.tableView.reloadData()
        lh_bother_data()
    }
    
    func lh_bother_data(){
        tableView.fendingF()
    }
    
    //MARK: - UITableViewDataSource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int  {
        return self.dataSource.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell{
        
        let cell:LHMineNoBotherCell = tableView.dequeueReusableCell(withIdentifier: "LHMineNoBotherCell") as! LHMineNoBotherCell
        cell.backgroundColor = UIColor.clear
        let model = self.dataSource[indexPath.row] as! LHModel
        cell.ftext.text = model.ftext
        cell.fsw.isOn = model.fsw
        let isReportRow = (model.ftype == "lh_report")
        cell.fsw.isHidden = isReportRow
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        let model = self.dataSource[indexPath.row] as! LHModel
        if model.ftype == "lh_report" {
            lhReportAct()
        }
    }
    
    func lhReportAct() {
        LHHttp.POSTLOG(classString: String(describing: type(of: self)), methodString: "report reAct") { code, msg in
            Global_lh_Current_VC.view.showmsg("report success. Please wait for manual verification")
        } failure: { code, msg in
            Global_lh_Current_VC.view.showmsg("report success. Please wait for manual verification")
        }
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
