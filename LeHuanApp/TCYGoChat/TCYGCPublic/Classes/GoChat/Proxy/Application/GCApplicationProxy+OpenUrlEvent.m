//
//  GCApplicationProxy+OpenUrlEvent.m
//  GCPublic
//
//  Created by xqh on 2022/6/16.
//

#import "GCApplicationProxy+OpenUrlEvent.h"
#import <MWThirdShare/MWShareService.h>
#import <MWToast/MWToast.h>
#import <GCPublic/GCPublic.h>

@implementation GCApplicationProxy (OpenUrlEvent)


#pragma mark - OpenUrl
/// iOS9以上，会优先走这个方法
- (BOOL)application:(UIApplication *)app openURL:(NSURL *)url options:(NSDictionary<UIApplicationOpenURLOptionsKey,id> *)options {
    MWLog(@"【OpenUrl-options】, %@", url);
    //处理通过openinstall URL scheme唤起App的数据
#ifdef hasOpenInstallSDK
    if ([OpenInstallSDK handLinkURL:url]) return YES;
#endif
    
    // SensorsAnalyticsSDK 已移除
    if ([GCApplicationProxy gc_handleOpenURL:url]) return YES;
    return [MWShareService mwthird_handleOpenURL:url];
}

- (BOOL)application:(UIApplication *)application handleOpenURL:(NSURL *)url {
    MWLog(@"【OpenUrl-handleOpenURL】, %@", url);
    if ([GCApplicationProxy gc_handleOpenURL:url]) return YES;
    return  [MWShareService mwthird_handleOpenURL:url];
}

/// 适用目前所有iOS版本
- (BOOL)application:(UIApplication *)application openURL:(NSURL *)url sourceApplication:(NSString *)sourceApplication annotation:(id)annotation {
    MWLog(@"【OpenUrl-sourceApplication】, %@", url);
    //处理通过openinstall URL scheme唤起App的数据
#ifdef hasOpenInstallSDK
     if ([OpenInstallSDK handLinkURL:url]) return YES;
#endif
    if ([GCApplicationProxy gc_handleOpenURL:url]) return YES;
    return [MWShareService mwthird_handleOpenURL:url];
}

- (void)application:(UIApplication *)application didFailToContinueUserActivityWithType:(NSString *)userActivityType error:(NSError *)error {
    MWLog(@"【OpenUrl-didFailToContinueUserActivityWithType】, %@", error);
}

- (BOOL)application:(UIApplication *)application continueUserActivity:(NSUserActivity *)userActivity restorationHandler:(void (^)(NSArray<id<UIUserActivityRestoring>> * _Nullable))restorationHandler {
    MWLog(@"【OpenUrl-continueUserActivity】, %@", userActivity.userInfo);
    //处理通过openinstall一键唤起App时传递的数据
   // if ([OpenInstallSDK continueUserActivity:userActivity]) return YES;
    return [MWShareService mwthird_handleOpenUniversalLink:userActivity];
}

+ (BOOL)gc_handleOpenURL:(NSURL *)url {
    NSString *scheme = url.scheme;
    NSString *router = url.host;
    if ([scheme isEqualToString:@"gochat"] && [router isEqualToString:@"widthdrawAuth"]) {
        [self goWXAuthWithOpenUrl:url];
        return YES;
    }
    return NO;
}

///跳转微信授权，并打开链接
+ (void)goWXAuthWithOpenUrl:(NSURL *)url {
    [MWShareService auth_wechat_login:^(id  _Nonnull response) {
        if (response[@"code"]) {
            NSString *code = response[@"code"];
            NSString *stringQuery = [[url query] stringByRemovingPercentEncoding];
            NSString *jumpString = [NSString stringWithFormat:@"%@&code=%@",[stringQuery substringFromIndex:4],code];
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:jumpString] options:@{} completionHandler:^(BOOL success) {
                if (!success) {
                    MWToast.showMsg(@"未安装微信");
                }
            }];
        }
        else{
            MWToast.showMsg(@"微信授权失败，请重试");
        }
        
    } failure:^(NSError * _Nonnull error) {
        if (error.code == MWShareErrorCodeUnInstall) {
            MWToast.showMsg(@"未安装微信");
        } else {
            MWToast.showMsg(@"微信授权失败，请重试");
        }
    }];
}


#pragma mark - OpenInstallDelegate

#ifdef hasOpenInstallSDK
/// 唤醒时获取h5页面动态参数（如果是渠道链接，渠道编号会一起返回）
- (void)getWakeUpParams:(OpeninstallData *)appData {
    if (appData.data) {//(获取自定义参数)
        //e.g.如免填邀请码建立邀请关系、自动加好友、自动进入某个群组或房间等
    }
    if (appData.channelCode) {//(获取渠道编号参数)
        //e.g.可自己统计渠道相关数据等
    }
    NSLog(@"OpenInstallSDK:\n动态参数：%@;\n渠道编号：%@",appData.data,appData.channelCode);
}
#endif



////sceneDelegate.m中
//- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)connectionOptions  API_AVAILABLE(ios(13.0)){
//    //最好先加载完UI代码[self.window makeKeyAndVisible];
//    //通用链接相关代码，用于App被杀死后一键拉起后传递动态参数
//    for (NSUserActivity *userActivity in connectionOptions.userActivities) {
//        [OpenInstallSDK continueUserActivity:userActivity];
//    }
//}
////通用链接相关代码，用于App退到后台时一键拉起后传递动态参数
// - (void)scene:(UIScene *)scene continueUserActivity:(NSUserActivity *)userActivity API_AVAILABLE(ios(13.0)){
//    [OpenInstallSDK continueUserActivity:userActivity];
//}
///sceneDelegate.m中
//- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)connectionOptions  API_AVAILABLE(ios(13.0)){
//    //最好先加载完UI代码[self.window makeKeyAndVisible];
//    //scheme相关代码，用于App被杀死后一键拉起起后传递动态参数
//    for (UIOpenURLContext *urlcontext in connectionOptions.URLContexts) {
//        [OpenInstallSDK handLinkURL:urlcontext.URL];
//    }
//}
////scheme相关代码
//- (void)scene:(UIScene *)scene openURLContexts:(NSSet<UIOpenURLContext *> *)URLContexts API_AVAILABLE(ios(13.0)){
//    for (UIOpenURLContext *urlcontext in URLContexts){
//        [OpenInstallSDK handLinkURL:urlcontext.URL];
//    }
//}
@end
