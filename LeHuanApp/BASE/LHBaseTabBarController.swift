//
//  LHBaseTabBarController.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/19.
//

import UIKit
import Cupcake

class LHBaseTabBarController: UITabBarController {
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        FTabberUIFunc();
    }
    
    func FTabberUIFunc(){
        self.view.backgroundColor = UIColor.green
        
//        let home:LHHomeViewController = LHHomeViewController()
//        let homeNav:LHBaseNavigationController = LHBaseNavigationController(rootViewController: home)
//        let dong:LHDYViewController = LHDYViewController()
//        let dongNav:LHBaseNavigationController = LHBaseNavigationController(rootViewController: dong)
//        let message:LHMsgListViewController = LHMsgListViewController()
//        let messageNav:LHBaseNavigationController = LHBaseNavigationController(rootViewController: message)
//        let me:LHMineViewController = LHMineViewController()
//        let meNav:LHBaseNavigationController = LHBaseNavigationController(rootViewController: me)
//        self.setViewControllers([homeNav,dongNav,messageNav,meNav], animated: false)
        
        let home:LHHomeViewController = LHHomeViewController()
        let homeNav:LHBaseNavigationController = LHBaseNavigationController(rootViewController: home)
        let dong:LHDYViewController = LHDYViewController()
        let dongNav:LHBaseNavigationController = LHBaseNavigationController(rootViewController: dong)
        let message:LHMsgListViewController = LHMsgListViewController()
        let messageNav:LHBaseNavigationController = LHBaseNavigationController(rootViewController: message)
        let me:LHMineViewController = LHMineViewController()
        let meNav:LHBaseNavigationController = LHBaseNavigationController(rootViewController: me)
        self.setViewControllers([homeNav,dongNav,messageNav,meNav], animated: false)
        
        self.tabBar.isTranslucent = false
        self.tabBar.backgroundColor = UIColor.white
        self.tabBar.barTintColor = UIColor.white
        
        let tabArr:Array = ["首页".localized(),"动态".localized(),"消息".localized(),"我的".localized()]
        var iiii:Int = 0
        for str:String? in tabArr {
            let btn:LHBaseTabView = LHBaseTabView.loadFromNib()
            btn.label.str(str)
            btn.frame = CGRect(x: fScreenWidth/CGFloat(tabArr.count)*CGFloat(iiii), y: 0, width: fScreenWidth/CGFloat(tabArr.count), height: self.tabBar.frame.size.height)
            btn.icon.image = Img("icon_lhtab_\(iiii+1)")
            self.tabBar.addSubview(btn)
            btn.onClick { _ in
                self.fBtnAction(btn: btn)
            }
            btn.tag = iiii
            iiii += 1
        }
    
    }
    
//    func fBtnAction() -> Bool {
////        if (UserDefaults.standard.value(forKey: FUSERTOKEN+Str(FUserTool.shared.model.userId)) as? String ?? "N") == "Y" {
////            return false
////        }else{
////            return true
////        }
//        return true
//    }
    
    @objc func fBtnAction(btn:LHBaseTabView) {
        switch btn.tag {
        case 0:
            //FNetworkLog.log(logstr: "tab1");
            print(btn.label.titleLabel?.text ?? "0");
            self.selectedIndex = btn.tag
            
            LHHttp.POSTLOG(classString: String(describing: type(of: self)), methodString: "\(#function)--\(btn.tag)") { code, msg in
                print("++\(msg)")
            } failure: { code, msg in
                print("--\(msg)")
            }
            
        case 1:
            //FNetworkLog.log(logstr: "tab2");
            print(btn.label.titleLabel?.text ?? "1");
            self.selectedIndex = btn.tag
            
            LHHttp.POSTLOG(classString: String(describing: type(of: self)), methodString: "\(#function)--\(btn.tag)") { code, msg in
                print("++\(msg)")
            } failure: { code, msg in
                print("--\(msg)")
            }
            
        case 2:
            //FNetworkLog.log(logstr: "tab3");
            print(btn.label.titleLabel?.text ?? "2");
            self.selectedIndex = btn.tag
            
            LHHttp.POSTLOG(classString: String(describing: type(of: self)), methodString: "\(#function)--\(btn.tag)") { code, msg in
                print("++\(msg)")
            } failure: { code, msg in
                print("--\(msg)")
            }
        case 3:
            //FNetworkLog.log(logstr: "tab3");
            print(btn.label.titleLabel?.text ?? "3");
            self.selectedIndex = btn.tag
            
            LHHttp.POSTLOG(classString: String(describing: type(of: self)), methodString: "\(#function)--\(btn.tag)") { code, msg in
                print("++\(msg)")
            } failure: { code, msg in
                print("--\(msg)")
            }
        default:
            print("空");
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
