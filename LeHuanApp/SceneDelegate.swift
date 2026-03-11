//
//  SceneDelegate.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/19.
//

import UIKit
import Network
import Cupcake

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        // Use this method to optionally configure and attach the UIWindow `window` to the provided UIWindowScene `scene`.
        // If using a storyboard, the `window` property will automatically be initialized and attached to the scene.
        // This delegate does not imply the connecting scene or session are new (see `application:configurationForConnectingSceneSession` instead).
//        guard let _ = (scene as? UIWindowScene) else { return }
//        let contentView = FTabBar()
        if let windowScene = scene as? UIWindowScene {

            Global_F_i = true
            //设置window
            let window = UIWindow(windowScene: windowScene)
            self.window = window
            Global_LH_Windows = window;
            window.makeKeyAndVisible()
            
            //
            let networkMonitor = NetworkMonitor()

        }
        
        //默认
        if let viewController = UIStoryboard(name: "Main", bundle: nil).instantiateInitialViewController() {
            let viewControllerNav = LHBaseNavigationController(rootViewController: viewController)
            Global_LH_Windows.rootViewController = viewControllerNav
        }
        
    }
    
    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }


}

class NetworkMonitor {
    let monitor = NWPathMonitor()
    let queue = DispatchQueue.global(qos: .background)

    init() {
        monitor.pathUpdateHandler = { [self] path in
            if path.status == .satisfied {
                //FNetworkLog.log(logstr: "有网");
                Global_F_Network_Status = true
                //有网
                swift_appconfig {
                    
                }
            } else {
                //FNetworkLog.log(logstr: "无网");
                Global_F_Network_Status = false
                //无网
            }

            print(path.isExpensive)
        }
        monitor.start(queue: queue)
    }
    
    deinit {
        monitor.cancel()
    }
    
    //配置
    func swift_appconfig(success : @escaping () ->()){
        
    }
}


