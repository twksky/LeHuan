//
//  LHLoginCompletViewController.swift
//  FeelU_Swift
//
//  Created by twksky on 2024/8/26.
//

import UIKit
import Cupcake


class LHLoginCompletViewController: LHBaseViewController {

    var userModel: GCLoginReplyModel = GCLoginReplyModel()
    
    @IBOutlet weak var ftf: UITextField!
    
    @IBOutlet weak var regionV: UIView!
    
    @IBOutlet weak var birthL: UILabel!
    
    @IBOutlet weak var yaoqingTF: UITextField!
    
    @IBOutlet weak var fnanBtn: UIButton!
    
    @IBOutlet weak var fnvBtn: UIButton!
    
    var gender: GCGenderType = .male
    var nickname: String = ""
    var birthday: String = ""
    var areaCode: String = "0"
    
    lazy var fdatePickerBG:UIView? = {
        let fdatePickerBG = UIView(frame: CGRect(x:0, y:fScreenHeight-SafeAreaBottom()-216, width:fScreenWidth, height:216+SafeAreaBottom()))
        fdatePickerBG.corner = 6
        fdatePickerBG.backgroundColor = UIColor.white
        return fdatePickerBG
    }()
    
    lazy var fdatePicker:UIDatePicker? = {
        let datePicker = UIDatePicker()
        datePicker.backgroundColor = UIColor.white;
        //        let datePicker = UIDatePicker(frame: CGRect(x:self.birthL.x, y:self.birthL.y, width:self.birthL.w, height:self.birthL.h))
        datePicker.locale = Locale(identifier: "zh_CN")
        datePicker.preferredDatePickerStyle = .wheels
        datePicker.datePickerMode = .date // 设置日期选择器的模式为日期
        datePicker.addTarget(self, action: #selector(self.datePickerValueChanged(sender:)), for: .valueChanged)
        datePicker.minimumDate = Calendar.current.date(byAdding: .year, value: -100, to: Date())//最多100年前
        datePicker.maximumDate = Date()
        //        self.birthL.superview!.addSubview(datePicker) // 将日期选择器添加到视
        datePicker.frame = CGRect(x:0, y:fScreenHeight-SafeAreaBottom()-216, width:fScreenWidth, height:216+SafeAreaBottom())
        return datePicker
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        self.fnanBtn.str(self.fnanBtn.titleLabel?.text?.localized())
        self.fnvBtn.str(self.fnvBtn.titleLabel?.text?.localized())

        regionV.onClick { [weak self] _ in
            print("选择地区")
            self?.closeall(tag: 2)
            
            
        }
        
        self.birthL.onClick {  _ in
            //没用
            if self.fdatePicker?.superview == nil {
                self.closeall(tag: 1)
                self.view.addSubview(self.fdatePickerBG!)
                self.view.addSubview(self.fdatePicker!)
            }else{
                self.closeall(tag: -1)
            }
        }
        
        self.fnanBtn.backgroundColor = UIColor.red
        self.fnvBtn.backgroundColor = Color("#CCCCCC")
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        closeall(tag: -1)
    }
    
    @IBAction func nan(_ sender: Any) {
        closeall(tag: -1)
        self.fnanBtn.backgroundColor = UIColor.red
        self.fnvBtn.backgroundColor = Color("#CCCCCC")
        self.gender = .male
    }
    
    @IBAction func nv(_ sender: Any) {
        closeall(tag: -1)
        self.fnanBtn.backgroundColor = Color("#CCCCCC")
        self.fnvBtn.backgroundColor = UIColor.red
        self.gender = .female
    }
    
    func closeall(tag:Int){
        if (tag != 0) {
            self.view.endEditing(true)
        }
        if (tag != 1) {
            self.fdatePickerBG?.removeFromSuperview()
            self.fdatePicker?.removeFromSuperview()
        }
        if (tag != 3) {
            
        }
    }
    
    @objc func datePickerValueChanged(sender: UIDatePicker) {
        let selectedDate = sender.date // 获取选中的日期
        let formatter = DateFormatter()
        //日期样式
        formatter.dateFormat = "yyyy-MM-dd"
        print(formatter.string(from: selectedDate))
        self.birthL.text = formatter.string(from: selectedDate)
    }
    
    @IBAction func fokFunc(_ sender: Any) {
        ///完善资料 参数:CompleteProfileArg 响应:CompleteProfileReply
        self.userModel.user.nickname = self.ftf.text;
        self.userModel.user.gender = self.gender;
        
        var sdb:CompleteProfileArg = CompleteProfileArg()
        sdb.nickname = self.userModel.user.nickname
        sdb.gender = self.gender;
        sdb.avatar = self.userModel.user.avatar
        sdb.birthDay = self.userModel.user.birthDay
        sdb.inviteCode = self.yaoqingTF.text ?? self.userModel.user.inviteCode
        
//        let ps = sdb.customJsonString()
        let ps = sdb.yy_modelToJSONString() ?? ""
        
        LHSocketTool.sendData(op: GCReqOp.reqOp_PerfectInfo, dataString: ps) { result in

            Global_Login_Status = .user_6_Succuss
            LHCache.lh_config_login(model: self.userModel)
            LHAccountManager.lh_config_login(self.userModel.yy_modelToJSONString()!)
            FLoginTool.shared.swift_flogin()
            
        } failure: { result in
            self.view.showmsg(result)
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
