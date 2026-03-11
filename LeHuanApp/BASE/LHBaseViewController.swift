//
//  LHBaseViewController.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/20.
//

import UIKit
import Cupcake

@objcMembers
@objc(LHBaseViewController)
class LHBaseViewController: LHOCBaseViewController {

    public var fAnimationSelectedView: UIView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = UIColor.white
        // Do any additional setup after loading the view.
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

//extension LHOCBaseViewController: UIGestureRecognizerDelegate {
//    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
//        return true
//    }
//    @objc func handleCustomTap(_ gesture: UITapGestureRecognizer) {
//        let location = gesture.location(in: collectionView)
//        if let indexPath = collectionView.indexPathForItem(at: location) {
//            print("Custom tap on item at \(indexPath)")
//        }
//    }
//}

