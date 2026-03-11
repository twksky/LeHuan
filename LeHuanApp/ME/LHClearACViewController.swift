//
//  LHClearACViewController.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/27.
//

import UIKit

class LHClearACViewController: LHBaseViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        self.fmakeClearTfunc("清空设备数据".localized())
        // Do any additional setup after loading the view.
    }

    @IBAction func lhBackAct(_ sender: Any) {
        self.lhBackFunc()
    }
    
    @IBAction func lhClearAct(_ sender: Any) {
        UserDefaults.standard.removeObject(forKey: LH_LHUserDB_Key)
        UserDefaults.standard.removeObject(forKey: LH_LHTieDB_Key)
        UserDefaults.standard.removeObject(forKey: LH_LHDyDB_Key)
        UserDefaults.standard.removeObject(forKey: LH_LHZanDB_Key)
        UserDefaults.standard.removeObject(forKey: LH_LHLikeDB_Key)
        UserDefaults.standard.removeObject(forKey: LH_LHCollectDB_Key)
        UserDefaults.standard.removeObject(forKey: LH_LHHisDB_Key)
        UserDefaults.standard.synchronize()
        
        LHUserDB.shared.reset()
        LHTieDB.shared.reset()
        LHZanDB.shared.reset()
        LHLikeDB.shared.reset()
        LHCollectDB.shared.reset()
        LHHisDB.shared.reset()
        LHDyDB.shared.reset()
        
        //
        if let viewController = UIStoryboard(name: "Main", bundle: nil).instantiateInitialViewController() {
            let viewControllerNav = LHBaseNavigationController(rootViewController: viewController)
            Global_LH_Windows.rootViewController = viewControllerNav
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
