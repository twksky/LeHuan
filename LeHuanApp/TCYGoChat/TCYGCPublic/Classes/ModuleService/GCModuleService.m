//
//  GCModuleService.m
//  GCPublic
//
//  Created by alfie on 2022/1/6.
//

#import "GCModuleService.h"
#import <QYSDK/QYSDK.h>
#import "MWCache+Disk.h"
#import <AFNetworking/AFHTTPSessionManager.h>
#import "GCTabBarController.h"
#import "GCDefines_Notification.h"
#import "MWCache+MemoryAndDisk.h"
#import "GCApi+Mine.h"
#import "GCUserModel.h"
#import "GCSocketClient.h"
#import "GCNavigationController.h"
#import "GCOssModel.h"
#import <AVFoundation/AVFoundation.h>
#import <GCPublic/GCDataBase.h>
#import <GCPublic/QX9_GCPermission_MY7.h>
#import "QX9_GCDebugChangeAddressViewController_MY7.h"
#import "QX9_GCDebugUserInfoViewController_MY7.h"
#import "QX9_GCWKWebviewViewController_MY7.h"
#import "UITabBar+GCBadge.h"

#import <GCPublic/GCTrackerProxy.h>
#import <GCPublic/QX9_GCDevice_MY7.h>
#import <Bugly/Bugly.h>

#import "QX9_GCDebugClearCacheViewController_MY7.h"
#import "TZImagePickerController.h"
#import "QX9_GCPlistInfo_MY7.h"
#import <GCPublic/GCApplicationProxy.h>
#import <GCPublic/GCApplicationProxy+Push.h>

@implementation GCModuleService

#pragma mark - Protocol
/// 返回组件的BundleName
+ (NSString *)registerBundleNameForAssets {
    return @"GCPublic";
}


#pragma mark - Getter
/// 获取服务器时间
+ (int64_t)serverTimestamp {
    int64_t localtime = NSDate.date.timeIntervalSince1970 * 1000;
    GCOssModel *model = MWCache.ossConfig;
    if (model.serverTime <= 0) return localtime;
    int64_t systemUptime = QX9_GCDevice_MY7.getSystemUptime;
    if (model.isUpdateSuccess) return systemUptime + model.serviceTime_diff_systemUptime;
    int64_t localTime_diff_systemUptime = localtime - systemUptime;
    // 本地时间与开机时间差值如果未变化，可认为没有重新启动过
    if (llabs(localTime_diff_systemUptime - model.localTime_diff_systemUptime) < 1) {
        return systemUptime + model.serviceTime_diff_systemUptime;
    }
    return localtime;
}

/// 网络是否可用
+ (BOOL)isNetWorkReachable {
    return AFNetworkReachabilityManager.sharedManager.isReachable;
}

/// Socket是否已连接
+ (BOOL)isSocketConnected {
    return GCSocketClient.defaultClient.isConnected;
}

/// Socket是否已认证成功
+ (BOOL)isSocketLoggedIn {
    return GCSocketClient.defaultClient.isLogin;
}

/// 当前登录用户Id
+ (NSString *)userId {
    return [NSString stringWithFormat:@"%lld", MWCache.user.userId];
}

/// 创建根控制器
+ (UIViewController *)createRootViewController {
//    return GCTabBarController.new;
    GCUserModel *userModel = MWCache.user;
    GCLog(@"%@",userModel);
    GCNavigationController *nav = [[GCNavigationController alloc] initWithRootViewController:GCLoginModuleService.getLoginViewController];
    if (!MWCache.user || MWCache.user.status == GCAccountStatusActiveAllBan) {
        if (!MWCache.user && MWCache.authKey) {
            [GCModuleService logout];
        }
        return nav;
    }
    // 如果未完善资料(进入资料完善页)
    if (MWCache.user.userId > 0 && !MWCache.user.isPerfectInfo){
        GCNavigationController *nav = [[GCNavigationController alloc] initWithRootViewController:[GCLoginModuleService getFinishVCWithUserModel:MWCache.user]];
        return nav;
    }
    // 注销中状态
    if (MWCache.user.revoked == GCAccountRevokedStatusRevoking) {
        [GCModuleService logout];
        return nav;
    }
    
    return MWCache.user ? GCTabBarController.new : nav;
}
/// 进入首页
+ (void)loginSuccessJumpHomeVC{
    id<UIApplicationDelegate> delegate = ((id<UIApplicationDelegate>)[[UIApplication sharedApplication] delegate]);
    UIWindow *window = delegate.window;
    UIViewController *vc = [GCModuleService createRootViewController];
    window.rootViewController = vc;
    [GCModuleService loginSuccess];
}


#pragma mark - 登录成功的统一处理
+ (void)loginSuccess {
    int64_t userId = MWCache.user.userId;
    [GCApi.new getUserInfoDetailWithUserId:userId access:NO];
    [GCModuleService trackerLogin];
    [GCModuleService bindBugReportUserId];
    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_Login object:nil];
    // 设置推送别名
    [[GCApplicationProxy applicationProxy] setAlias:[NSString stringWithFormat:@"%lld", MWCache.user.userId]];
    // 登录七鱼客服SDK
    QYUserInfo *userInfo = QYUserInfo.new;
    userInfo.userId = [NSString stringWithFormat:@"%@,%lld",[[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleDisplayName"],userId];
    [QYSDK.sharedSDK setUserInfo:userInfo userInfoResultBlock:^(BOOL success, NSError *error) {
        MWLog(@"-------------------------- 七鱼SDK登录：%@ --------------------------", error ?: @"成功");
    }];
}


#pragma mark - 退出登录的统一处理
+ (void)logout {
    [self logoutWithIsRoveked:NO];
}

/// 退出登录
/// @param isRoveked 注销自动退出登录，但不切换页面
+(void)logoutWithIsRoveked:(BOOL)isRoveked{
    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_WillLogout object:nil];
//    if (MWCache.user) {
//        [GCApi.new userLogout];
//    }
    MWCache.authKey = nil;
    MWCache.beautySetting = nil;
    [GCSocketClient.defaultClient logout];
    MWCache.user = nil;
    [MWCache clearCache:(MWCacheClearOptionAllMemory)];
    [GCDatabase closeDatabase];
    [GCModuleService trackerLogout];
   
    
    if ([UIApplication.sharedApplication.delegate.window.rootViewController isKindOfClass:UITabBarController.class]) {
        if (!isRoveked) {
            UIApplication.sharedApplication.delegate.window.rootViewController = GCModuleService.createRootViewController;
        }
    }
    
    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_Logout object:nil];
    UIApplication.sharedApplication.applicationIconBadgeNumber = 0;
    [GCSocketClient.defaultClient disconnect];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [GCSocketClient.defaultClient connect];
    });
    
    //推出登陆删除别名
    [[GCApplicationProxy applicationProxy] deleteAlias];

    [QYSDK.sharedSDK logout:^(BOOL success) {
        MWLog(@"-------------------------- 七鱼SDK登出%@ --------------------------", success ? @"成功" : @"失败");
    }];
    // 重置美颜参数
   // [GCRtcModuleService updateBeauty:nil makeup:nil];
}


#pragma mark - tracker

///包括传预置属性给服务端
+ (void)trackerLogin {
//    [MODataClient login:[NSString stringWithFormat:@"%lld",MWCache.user.userId]];
    // SensorsAnalyticsSDK 已移除
    [GCApi eventReportPresetProperties];
}

///同 [MODataClient logout]
+ (void)trackerLogout {
//    [MODataClient logout];
    // SensorsAnalyticsSDK 已移除
}

/////同MODataClient
//+ (MOTrackData *)beginTrack:(NSString *)action {
//    return [MODataClient beginTrack:action];
//}

/////同MODataClient
//+ (void)endTrack:(int64_t)trackId attributes:(NSDictionary * _Nullable)attributes {
//    [MODataClient endTrack:trackId attributes:attributes];
//}

#pragma mark - bug report

+ (void)startBugReport {
    
    BuglyConfig * config = [[BuglyConfig alloc] init];
    NSString *appId = [QX9_GCPlistInfo_MY7 tecentBuglyAppId];
#if DEBUG
    config.channel = @"DEBUG";
//    MWLog(@"--------------------------DEBUG buggly初始化：%@ --------------------------" ,appId);
#else
    config.channel = @"App Store";
//    MWLog(@"--------------------------Release buggly初始化：%@ --------------------------" );
#endif
    // 设置自定义日志上报的级别，默认不上报自定义日志
    config.reportLogLevel = BuglyLogLevelWarn;
    
    [Bugly startWithAppId:appId config:config];

}

+ (void)bindBugReportUserId {
    if (MWCache.user) {
        [Bugly setUserIdentifier:[NSString stringWithFormat:@"%lld",MWCache.user.userId]];
    }
}

+ (void)bugReportWithName:(NSString *)name reason:(NSString *)reason userInfo:(NSDictionary *)userInfo {
    name = [NSString stringWithFormat:@"%@_%@",name,[NSDate stringYMDFromTimeInterval:ServerTimestamp]];
    NSException *exception = [NSException exceptionWithName:name reason:reason userInfo:userInfo];
    [Bugly reportException:exception];
}

#pragma mark - tools 之后移动
///打开app设置
+ (void)openAppSetting {
    NSURL * url = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
    if([[UIApplication sharedApplication] canOpenURL:url]) {
        NSURL*url =[NSURL URLWithString:UIApplicationOpenSettingsURLString];
        if (@available(iOS 10.0, *)) {
            [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:^(BOOL success) {
                
            }];
        } else {
            [[UIApplication sharedApplication] openURL:url];
        }
    }
}
///获取keywindow
+ (UIWindow *)getKeyWindow{
    UIWindow *keyWindow = nil;
    if ([[UIApplication sharedApplication].delegate respondsToSelector:@selector(window)]) {
        keyWindow = [[UIApplication sharedApplication].delegate window];
    }else{
        NSArray *windows = [UIApplication sharedApplication].windows;
        for (UIWindow *window in windows) {
            if (!window.hidden) {
                keyWindow = window;
                break;
            }
        }
    }
    return keyWindow;
}

+ (void)redirectAudioRouteWithSpeaker:(BOOL)speaker temporary:(BOOL)temporary {
    if (![[AVAudioSession sharedInstance].category isEqualToString:AVAudioSessionCategoryPlayAndRecord]) {
        return;
    }
    if (temporary) {
        [[AVAudioSession sharedInstance] overrideOutputAudioPort:speaker ? AVAudioSessionPortOverrideSpeaker : AVAudioSessionPortOverrideNone error:nil];
    } else {
        [[AVAudioSession sharedInstance] setCategory:[AVAudioSession sharedInstance].category withOptions:speaker ? AVAudioSessionCategoryOptionDefaultToSpeaker : 0 error:nil];
    }
}
#pragma mark - 获取wkwebview控制器
/// 获取wkwebview控制器
/// @param url webview地址
+(UIViewController *)getWkWebViewControllerWihtUrl:(NSString *)url{
    QX9_GCWKWebviewViewController_MY7 *vc = [QX9_GCWKWebviewViewController_MY7 new];
    vc.url = url;
    return vc;
}

#pragma mark -- Debug
/// 获取h5环境切换控制器
+(UIViewController *)getDebugChangeAddressViewController{
    return [QX9_GCDebugChangeAddressViewController_MY7 new];
}
/// 获取登录用户信息控制器
+(UIViewController *)getDebugUserInfoViewController{
    return [QX9_GCDebugUserInfoViewController_MY7 new];
}
/// 获取清除缓存
+(UIViewController *)getDebugCleanCacheController{
    return [QX9_GCDebugClearCacheViewController_MY7 new];
}

/// 跳转应用市场
+(void)openAppStore{
    //跳转到应用市场
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:[QX9_GCPlistInfo_MY7 appStoreUrl]]];
}

+ (void)gotoDwonload:(NSString *)url
{
    if(url && url.length>0){
        [[UIApplication sharedApplication] openURL:[NSURL URLWithString:url]];
    }else{
        [[UIApplication sharedApplication] openURL:[NSURL URLWithString:@"https://app.gxzhangqu.com/tcxy/"]];
    }
    
}

#pragma mark - 三方sdk注册

/// 初始化埋点
+(void)registerMODataSDK {
    
    BOOL permiss = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Tracking];
    if (!permiss) {
       [QX9_GCPermission_MY7 authorizeWithType:GCPermissionType_Tracking completion:^(BOOL granted, BOOL firstTime) {
           if (granted) {

           }
       }];
    }

    // 埋点初始化
//    [MODataClient registerWithAppKey:@"test" appSecret:@"123123" delegate:GCTrackerProxy.defaultProxy];
}

#pragma mark - 获取自定义UI图片选择器
+ (TZImagePickerController *)imagePickerWithSelectMaxCount:(NSUInteger)maxCount delegate:(id)delegate {
    BOOL permission = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Photos];
    if (!permission) {
        [QX9_GCPermission_MY7 authorizeWithType:GCPermissionType_Photos completion:^(BOOL granted, BOOL firstTime) {
            if (!granted && !firstTime) {
                NSString *msg = [NSString stringWithFormat:@"%@需要访问您的相册。点击“设置”前往系统设置允许%@访问您的相册",kAppName,kAppName];
                
                [MWAlerter alertTitle:nil msg:msg leftTitle:@"取消" leftAction:nil rightTitle:@"去设置" rightAction:^(MWAlerter *alerter) {
                    [GCModuleService openAppSetting];
                } hideWhenTouchOutside:YES];
            }
        }];
        return nil;
    }
    TZImagePickerController *ctl = [[TZImagePickerController alloc] initWithMaxImagesCount:maxCount delegate:delegate];
//    ctl.canPlayOrTakeVideoHandler = ^BOOL{
//        BOOL canPlay = ![GCRtcModuleService tipRtcIfHasCall:YES];
//        return canPlay;
//    };
    return ctl;
}

+ (void)getImagePickerWithSelectMaxCount:(NSUInteger)maxCount delegate:(id)delegate completion:(void(^)(TZImagePickerController *_Nullable ctl))completion {
    [QX9_GCPermission_MY7 authorizeWithType:GCPermissionType_Photos completion:^(BOOL granted, BOOL firstTime) {
        if (granted) {
            TZImagePickerController *ctl = [[TZImagePickerController alloc] initWithMaxImagesCount:maxCount delegate:delegate];
//            ctl.canPlayOrTakeVideoHandler = ^BOOL{
//                BOOL canPlay = ![GCRtcModuleService tipRtcIfHasCall:YES];
//                return canPlay;
//            };
            MWSafePerformOnMainThead(^{
                !completion ?: completion(ctl);
            });
        } else {
            if (!granted && !firstTime) {
                NSString *msg = [NSString stringWithFormat:@"%@需要访问您的相册。点击“设置”前往系统设置允许%@访问您的相册",kAppName,kAppName];
                
                [MWAlerter alertTitle:nil msg:msg leftTitle:@"取消" leftAction:nil rightTitle:@"去设置" rightAction:^(MWAlerter *alerter) {
                    [GCModuleService openAppSetting];
                } hideWhenTouchOutside:YES];
            }
            MWSafePerformOnMainThead(^{
                !completion ?: completion(nil);
            });
        }
    }];
}

@end
