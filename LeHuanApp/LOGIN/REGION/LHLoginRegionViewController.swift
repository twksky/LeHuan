//
//  LHLoginRegionViewController.swift
//  LeHuanApp
//
//  Created by twksky on 2025/1/6.
//

import UIKit
import Cupcake

class LHLoginRegionViewController: LHBaseViewController,UITableViewDelegate,UITableViewDataSource{
    
    var regionDic:NSDictionary?
    var sectionRegionArr:[String]!
    var tableView:UITableView!
    var fregionBlcok: fblock_string_v?

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        fmakeTfunc("选择地区".localized())
        
        let path = Bundle.main.path(forResource: "国家地区号", ofType: "txt")!
        var string = try! String(contentsOfFile: path, encoding: .utf8)
        string = string.replacingOccurrences(of: "\n", with: "")
        let jsonData = string.data(using: .utf8)
        do {
            regionDic = try JSONSerialization.jsonObject(with: jsonData!, options: .mutableContainers) as? NSDictionary
        } catch{
            
        }
        sectionRegionArr = regionDic!.allKeys as? [String]

        sectionRegionArr.sort()
        
        tableView = UITableView.init(frame: CGRect.init(x: 0, y: SafeAreaTopHeight(), width: fScreenWidth, height: fScreenHeight - SafeAreaTopHeight()), style: .plain)
        tableView?.register(LHLoginRegionCell.self , forCellReuseIdentifier: "LHLoginRegionCell")
        tableView.separatorColor = Color("#EEEEEE")
        tableView.backgroundColor = Color("#FFFFFF")
        self.tableView.sectionIndexColor = Color("#057AFF")
        tableView.delegate = self
        tableView.dataSource = self
        self.tableView.sectionIndexBackgroundColor = UIColor.clear//右检索背景颜色
        self.view.addSubview(tableView)
    }

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */
    
    //MARK: - tableview 协议
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int  {
        let citys:NSArray = regionDic!.object(forKey: sectionRegionArr[section]) as! NSArray
        return citys.count
    }
    func numberOfSections(in tableView: UITableView) -> Int {
        return self.sectionRegionArr.count
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 44
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if (section == 0) {
            return UIView()
        }
        let headView = UIView.init(frame: CGRect.init(x: 0, y: 0, width: fScreenHeight, height: 32))
        headView.backgroundColor = Color("#EEEEEE")
        let label = UILabel.init(frame: CGRect.init(x: 12, y: 0, width: fScreenHeight - 20, height: 32))
        label.textColor = Color("#333333")
        label.font = Font(12)
        headView.addSubview(label)
        let text = sectionRegionArr[section]
        label.text = text
        return headView
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if (section == 0) {
            return 0.001
        }
        return 32
    }
    func sectionIndexTitles(for tableView: UITableView) -> [String]? {
        return sectionRegionArr
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 0.001
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell:LHLoginRegionCell = tableView .dequeueReusableCell(withIdentifier: "LHLoginRegionCell") as! LHLoginRegionCell
        
        let citys:NSArray = regionDic!.object(forKey: sectionRegionArr[indexPath.section]) as! NSArray
        cell.cityName = citys.object(at: indexPath.row) as? String
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if  let choose = fregionBlcok{
            let citys:NSArray = regionDic!.object(forKey: sectionRegionArr[indexPath.section]) as! NSArray
            let cityName = citys.object(at: indexPath.row) as? String
            let array:[String] = (cityName?.components(separatedBy:" "))!
            choose(array.first!)
        }
        DispatchQueue.main.async {
            self.navigationController?.popViewController(animated: true)
        }
    }

}
