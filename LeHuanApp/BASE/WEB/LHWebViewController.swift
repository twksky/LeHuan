//
//  LHWebViewController.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/24.
//

import UIKit
import WebKit

class LHWebViewController: LHBaseViewController,WKUIDelegate,WKNavigationDelegate {
    
    var lh_web:WKWebView?
    
    var lh_Model: LHModel = LHModel() {
        didSet{
//            if ((lh_Model?.fwebName) != nil) {
//            }else{
//            }
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        self.fmakeTfunc(self.lh_Model.name);
        // Do any additional setup after loading the view.
        
        let webConfiguration = WKWebViewConfiguration()
        let myURL = URL(string: lh_Model.furl.count>0 ? lh_Model.furl : "")
        self.lh_web = WKWebView(frame: CGRect(x: 0, y: SafeAreaTopHeight(), width: fScreenWidth, height: fScreenHeight-SafeAreaTopHeight()), configuration: webConfiguration)
        let lh_R = URLRequest(url: myURL!)
        self.lh_web?.uiDelegate = self;
        self.lh_web!.navigationDelegate = self;
        self.lh_web!.load(lh_R)
        // 设置背景颜色透明
        self.lh_web!.backgroundColor = UIColor.clear
        self.lh_web!.isOpaque = false
        self.lh_web!.scrollView.backgroundColor = .clear
        view.addSubview(self.lh_web!)
        
        LHHttp.POSTLOG(classString: "Web-address------", methodString: "\(String(describing: self.lh_Model.furl))") { code, msg in
            print("++\(msg)")
        } failure: { code, msg in
            print("--\(msg)")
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
