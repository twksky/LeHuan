//
//  LHBaseNavigationController.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/19.
//

import UIKit

enum GCTransitionType: UInt {
    /// 默认转场
    case `default` = 0
    /// 半屏转场，例如群聊的排行榜页面
    case halfScreen
}

//class LHBaseNavigationController: UINavigationController,UINavigationControllerDelegate,UIGestureRecognizerDelegate {
class LHBaseNavigationController: UINavigationController{
//    class func navigationWithRootViewController(rootVc: UIViewController, transitionType: GCTransitionType) -> LHBaseNavigationController {
//        let navi = LHBaseNavigationController(rootViewController: rootVc)
//        
//        switch transitionType {
//        case .halfScreen:
//            let animator = MWTransitionAnimator()
//            animator.interactiveRectEdge = .down
//            animator.presentedVcCornerRadius = 16.0
//            let height = UIScreen.main.bounds.height / 2.0
//            animator.presentedVcPresentEndFrame = CGRect(x: 0,
//                                                         y: UIScreen.main.bounds.height - height,
//                                                         width: UIScreen.main.bounds.width,
//                                                         height: height)
//            navi.transitionAnimator = animator
//            navi.transitioningDelegate = animator
//        default:
//            break
//        }
//        
//        return navi
//    }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.isNavigationBarHidden = true
        self.navigationBar.isHidden = true
        self.delegate = self
        navigationBar.isTranslucent = true
//        initMWNavigation()
        modalPresentationStyle = .fullScreen
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.isNavigationBarHidden = true;
        self.navigationBar.isHidden = true;
        if self.children.last is LHBaseTabBarController {
            return
        }
        if self.children.last is GCTabBarController {
            return
        }
        print("控制器-viewDidAppear- \(String(describing:self.children.last!))")
        Global_lh_Current_VC = self.viewControllers.last
    }

    override func pushViewController(_ viewController: UIViewController, animated: Bool) {
        if self.children.count>0 {
            viewController.hidesBottomBarWhenPushed = true;
        }
        super.pushViewController(viewController, animated: animated);
    }
    
    override func navigationController(_ navigationController: UINavigationController, didShow viewController: UIViewController, animated: Bool) {
        if viewController is LHBaseTabBarController {
            return
        }
        if viewController is GCTabBarController {
            return
        }
        print("控制器-navigationController- \(String(describing: type(of: viewController)))")
        Global_lh_Current_VC = viewController;
        LHHttp.POSTLOG(classString: String(describing: type(of: viewController)), methodString: #function) { code, msg in
            print("++\(msg)")
        } failure: { code, msg in
            print("--\(msg)")
        }
    }
    
    //******

//    override func navigationController(_ navigationController: UINavigationController,
//                                       interactionControllerFor animationController: UIViewControllerAnimatedTransitioning) -> UIViewControllerInteractiveTransitioning? {
//        if let animator = animationController as? MWTransitionAnimator {
//            return animator.percentTransition
//        }
//        return nil
//    }
//    
//    override func navigationController(_ navigationController: UINavigationController,
//                                       animationControllerFor operation: UINavigationController.Operation,
//                                       from fromVC: UIViewController,
//                                       to toVC: UIViewController) -> UIViewControllerAnimatedTransitioning? {
//        let vc = (operation == .push) ? toVC : fromVC
//        return vc.transitionAnimator?.animationNavigationControllerOperation(operation)
//    }
//    
//    // MARK: - 旋转控制
//    override var shouldAutorotate: Bool {
//        return topViewController?.shouldAutorotate ?? false
//    }
//    
//    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
//        return topViewController?.supportedInterfaceOrientations ?? .portrait
//    }
//    
//    override var preferredInterfaceOrientationForPresentation: UIInterfaceOrientation {
//        return topViewController?.preferredInterfaceOrientationForPresentation ?? .portrait
//    }
    
    
    
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
