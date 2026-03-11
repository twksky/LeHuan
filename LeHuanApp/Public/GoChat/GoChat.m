//
//  GoChat.m
//  Public
//
//  Created by apple on 2022/2/18.
//

#import "GoChat.h"
#import "GCPublic.h"
#import "GCDataSource.h"
#import <AFNetworking/AFHTTPSessionManager.h>


@interface GoChat ()

/** 推送代理 */
@property (nonatomic, strong) GCPushProxy         *pushProxy;

/** 定时服务 */
@property (nonatomic, strong) GCTimerService     *timerService;

/** 串行队列 */
@property (nonatomic, strong) dispatch_queue_t   serialQueue;

@end


@implementation GoChat

static void *GCSerialQueueKey = &GCSerialQueueKey;

#pragma mark - 对象管理
/// 单例
+ (instancetype)shareInstance {
    static GoChat *gochat;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        gochat = GoChat.new;
        gochat.serialQueue = dispatch_queue_create("com.feelu.serialQueue", DISPATCH_QUEUE_SERIAL);
        dispatch_queue_set_specific(gochat.serialQueue, GCSerialQueueKey, &GCSerialQueueKey, NULL);
        
        gochat.timerService = GCTimerService.new;
        
        gochat.pushProxy = GCPushProxy.new;
        [NSNotificationCenter.defaultCenter addObserver:gochat selector:@selector(finishFetchOffLine:) name:GCNotification_FinishedFetchOfflineConversations object:nil];

    });
    return gochat;
}

/// 全局串行队列单例
+ (dispatch_queue_t)serialQueue {
    return GoChat.shareInstance.serialQueue;
}

/// 推送代理
+ (GCPushProxy *)pushProxy {
    return GoChat.shareInstance.pushProxy;
}

/// 定时服务
+ (GCTimerService *)timerService {
    return GoChat.shareInstance.timerService;
}


#pragma mark - 获取id
/// 获取谁看过我会话的id
+ (int64_t)visitorId {
    return GCConversationId_Visitor;
}


#pragma mark - Getter
/// 获取当前展示的控制器
+ (UIViewController *)currentVc {
    UIWindow *window = Global_LH_Windows;
    UIViewController *result = window.rootViewController;
    while (result.presentedViewController && !result.presentedViewController.isBeingDismissed && ![result isKindOfClass:UIAlertController.class]) result = result.presentedViewController;
    while ([result isKindOfClass:UITabBarController.class] || [result isKindOfClass:UINavigationController.class]) {
        if ([result isKindOfClass:UITabBarController.class]) {
            result = [(UITabBarController *)result selectedViewController];
            while (result.presentedViewController && !result.presentedViewController.isBeingDismissed && ![result isKindOfClass:UIAlertController.class]) result = result.presentedViewController;
        } else if ([result isKindOfClass:UINavigationController.class]) {
            result = [(UINavigationController *)result childViewControllers].lastObject;
            while (result.presentedViewController && !result.presentedViewController.isBeingDismissed && ![result isKindOfClass:UIAlertController.class]) result = result.presentedViewController;
        }
    }
    return result;
}

/// 获取当前window
+ (UIWindow *)window {
//    return Global_LH_Windows;
    return Global_LH_Windows;
}

//获取当前屏幕显示的viewcontroller
+ (UIViewController *)getCurrentWindowVC {
    UIViewController *result = nil;
    UIWindow * window = Global_LH_Windows;
    while (!window.rootViewController && [window.superview isKindOfClass:UIWindow.class]) {
        window = (UIWindow *)window.superview;
    }
    if (window.windowLevel != UIWindowLevelNormal) {
        NSArray *windows = [[UIApplication sharedApplication] windows];
        for (UIWindow * tempWindow in windows) {
            if (tempWindow.windowLevel == UIWindowLevelNormal) {
                window = tempWindow;
                break;
            }
        }
    }
    
    UIView *frontView = [[window subviews] objectAtIndex:0];
    id nextResponder = [frontView nextResponder];
    if ([nextResponder isKindOfClass:[UIViewController class]]) {
        result = nextResponder;
    } else {
        result = window.rootViewController;
    }
    
    return  result;
}

+ (UIViewController *)getCurrentUIVC {
    UIViewController  *superVC = [[self class]  getCurrentWindowVC];
    
    if ([superVC isKindOfClass:[UITabBarController class]]) {
        UIViewController  *tabSelectVC = ((UITabBarController*)superVC).selectedViewController;
        
        if ([tabSelectVC isKindOfClass:[UINavigationController class]]) {
            return ((UINavigationController*)tabSelectVC).viewControllers.lastObject;
        }
        
        return tabSelectVC;
    }
    if ([superVC isKindOfClass:[UINavigationController class]]) {
        return ((UINavigationController*)superVC).viewControllers.lastObject;
    }
    return superVC;
}

+ (UIViewController *)recursiveFindCurrentShowViewControllerFromViewController:(UIViewController *)fromVC {
    if ([fromVC isKindOfClass:[UINavigationController class]]) {
        return [self recursiveFindCurrentShowViewControllerFromViewController:[((UINavigationController *)fromVC) visibleViewController]];
    } else if ([fromVC isKindOfClass:[UITabBarController class]]) {
        return [self recursiveFindCurrentShowViewControllerFromViewController:[((UITabBarController *)fromVC) selectedViewController]];
    } else {
        if (fromVC.presentedViewController) {
            return [self recursiveFindCurrentShowViewControllerFromViewController:fromVC.presentedViewController];
        } else {
            return fromVC;
        }
    }
}

+ (UIViewController *)getCurrentShowViewController {
    UIViewController *rootVC = Global_LH_Windows.rootViewController;
    UIViewController *currentShowVC = [self recursiveFindCurrentShowViewControllerFromViewController:rootVC];
    return currentShowVC;
}

+ (UINavigationController *)getCurrentNavigation {
    UINavigationController *navigation = [self getCurrentShowViewController].navigationController;
    if (!navigation) {
        navigation = [self getCurrentUIVC].navigationController;
    }
    return navigation;
}

/// 网络是否可用
+ (BOOL)isNetWorkReachable {
    return AFNetworkReachabilityManager.sharedManager.isReachable;
}

/// 网络是否不可用
+ (BOOL)isNetWorkUnreachable {
    return AFNetworkReachabilityManager.sharedManager.networkReachabilityStatus == AFNetworkReachabilityStatusNotReachable;
}

/// 是否Wifi网络
+ (BOOL)isWifi {
    return AFNetworkReachabilityManager.sharedManager.isReachableViaWiFi;
}

/// 是否WWAN网络
+ (BOOL)isWWAN {
    return AFNetworkReachabilityManager.sharedManager.isReachableViaWWAN;
}

#pragma mark - 通知
/// 离线拉取完成
- (void)finishFetchOffLine:(NSNotification *)noti {
    // 同步礼物表
    [GCApi.new syncGiftConfig];
    [GCApi.new getMessageQuestionList];

}


#pragma mark - Push
/// push控制器，使用这个方法跳转相对安全些
+ (void)pushViewController:(UIViewController *)viewController {
    [GCRtcModuleService animateCallVcToFloatView];
    UIViewController *currentVc = GoChat.currentVc;
    while ([currentVc.navigationController isKindOfClass:UIImagePickerController.class] && currentVc.presentingViewController) {
        currentVc = currentVc.presentingViewController;
        [currentVc.presentedViewController dismissViewControllerAnimated:NO completion:nil];
        while ([currentVc isKindOfClass:UITabBarController.class] || [currentVc isKindOfClass:UINavigationController.class]) {
            if ([currentVc isKindOfClass:UITabBarController.class]) {
                currentVc = [(UITabBarController *)currentVc selectedViewController];
                while (currentVc.presentedViewController && !currentVc.presentedViewController.isBeingDismissed) currentVc = currentVc.presentedViewController;
            } else if ([currentVc isKindOfClass:UINavigationController.class]) {
                currentVc = [(UINavigationController *)currentVc childViewControllers].lastObject;
                while (currentVc.presentedViewController && !currentVc.presentedViewController.isBeingDismissed) currentVc = currentVc.presentedViewController;
            }
        }
    }
    // 音视频控制器dimiss后，这里需要重新获取currentVc来push
    [currentVc.navigationController pushViewController:viewController animated:YES];
}


@end


