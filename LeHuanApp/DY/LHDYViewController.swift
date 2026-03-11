//
//  LHDYViewController.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/20.
//

import UIKit

class LHDYViewController: LHBaseViewController,UITableViewDelegate,UITableViewDataSource {
    
    @IBOutlet weak var tableView: UITableView!
    
    var tid:Int? = 0//如果是0就是全部Request_moment_list
    
    var dataSource:[LHModel] = LHDyDB.shared.model.arr
    var fpageNo:Int = 1
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        fmakeTfunc("动态".localized())
        
        NotificationCenter.default.addObserver(self, selector: #selector(lhfresh(_:)), name: Notification.Name("LH-fresh"), object: nil)

        // Do any additional setup after loading the view.
        let nib = UINib.init(nibName: "LHDYTableViewCell", bundle: nil)
        self.tableView.register(nib, forCellReuseIdentifier: "LHDYTableViewCell")
        self.tableView.dataSource = self
        self.tableView.delegate = self

        self.tableView.fmakeF {
            self.fpageNo = 1;
            self.tableView.reloadData()
            self.tableView.fendingF()
        } load: {
            self.fpageNo += 1;
            self.tableView.reloadData()
            self.tableView.fendingF()
        }
        
        self.tableView.reloadData()
    }
    
    func lhfresh(_ notify: Notification) {
        self.dataSource = LHDyDB.shared.model.arr
        self.tableView.reloadData()
    }
    
    
    // MARK:UITableView
    //MARK: - tableview 协议
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int  {
//        return 1;
        return dataSource.count
    }
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
//        return self.dataSource.count
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return (self.dataSource[indexPath.row]).dyH
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        return UIView()
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
//        return 0.001
        return 0
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
//        return 0.001
        return 0
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell:LHDYTableViewCell = tableView .dequeueReusableCell(withIdentifier: "LHDYTableViewCell") as! LHDYTableViewCell
        cell.model = dataSource[indexPath.row]
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let model:LHModel = self.dataSource[indexPath.row];
        let vc:LHTieziContentViewController = LHTieziContentViewController()
        vc.model = model;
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
