//
//  LHMineTieziListViewController.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/24.
//

import UIKit

class LHMineTieziListViewController: LHBaseViewController,UITableViewDelegate,UITableViewDataSource {

    @IBOutlet weak var tv: UITableView!
    
    @IBOutlet weak var lh_nodata: UIImageView!
    
    lazy var dataSource:[LHModel] = LHTieDB.shared.model.arr
    
    var fpageNo:Int = 1;
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        
        fmakeTfunc("帖子".localized())
        
        tv.delegate = self;
        tv.dataSource = self
        tv.register(UINib(nibName: "LHTieziTableViewCell", bundle: nil), forCellReuseIdentifier: "LHTieziTableViewCell")
        tv.rowHeight = 96
        tv.fmakeF {
            self.fpageNo = 1;
            self.fdata(fpageNo: self.fpageNo)
        } load: {
            self.fpageNo += 1;
            self.fdata(fpageNo: self.fpageNo)
        }
        
        fdata(fpageNo: self.fpageNo);
    }
    
    func fdata(fpageNo:Int) {
        self.tv.fendingF()
    }
    
    
    //MARK: - UITableViewDataSource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int  {
        if self.dataSource.count > 0{
            self.lh_nodata.isHidden = true;
        }else{
            self.lh_nodata.isHidden = false;
        }
        return self.dataSource.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell{
        
        let cell:LHTieziTableViewCell = tableView.dequeueReusableCell(withIdentifier: "LHTieziTableViewCell") as! LHTieziTableViewCell
        cell.fmodel = self.dataSource[indexPath.row]
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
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
