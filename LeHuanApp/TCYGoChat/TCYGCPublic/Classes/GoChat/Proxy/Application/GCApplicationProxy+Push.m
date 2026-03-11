//
//  GCApplicationProxy+Push.m
//  GCPublic
//
//  Created by alfie on 2022/3/7.
//

#import "GCApplicationProxy+Push.h"
#import <UserNotifications/UserNotifications.h>
#import <GCPublic/GCPublic.h>
#import "GCDataSource.h"
#import "GCSettingModel.h"
#import "QX9_GCPlistInfo_MY7.h"
#import "MWCache+Memory.h"
#import "GCApi+Public.h"

@implementation GCApplicationProxy (Push)


- (BOOL)isProduction
{
    BOOL production = YES;
#if DEBUG
    production = NO;
#endif
    
    return production;
}

#pragma mark - 启动MOPushSDK
- (void)registerPushSDK {
    // 3.0.0及以后版本注册
    JPUSHRegisterEntity * entity = [[JPUSHRegisterEntity alloc] init];
    if (@available(iOS 12.0, *)) {
      entity.types = JPAuthorizationOptionAlert|JPAuthorizationOptionBadge|JPAuthorizationOptionSound|JPAuthorizationOptionProvidesAppNotificationSettings;
    } else {
      entity.types = JPAuthorizationOptionAlert|JPAuthorizationOptionBadge|JPAuthorizationOptionSound;
    }
    if ([[UIDevice currentDevice].systemVersion floatValue] >= 8.0) {
        //可以添加自定义categories
        //    if ([[UIDevice currentDevice].systemVersion floatValue] >= 10.0) {
        //      NSSet<UNNotificationCategory *> *categories;
        //      entity.categories = categories;
        //    }
        //    else {
        //      NSSet<UIUserNotificationCategory *> *categories;
        //      entity.categories = categories;
        //    }
    }
    
    [JPUSHService registerForRemoteNotificationConfig:entity delegate:self];
    
    [JPUSHService setupWithOption:self.tempLaunchOptions appKey:[QX9_GCPlistInfo_MY7 jpushAppKey]
                          channel:@"App Store"
                 apsForProduction:[self isProduction]
            advertisingIdentifier:nil];
    
    //2.1.9版本新增获取registration id block接口。
//    [JPUSHService registrationIDCompletionHandler:^(int resCode, NSString *registrationID) {
//      if(resCode == 0){
//          GCLog(@"registrationID获取成功：%@",registrationID);
//        //  MWCache.registrationId = registrationID;
//          [GCApi.new setUroraAliasReq:registrationID];
//      }
//      else{
//          GCLog(@"registrationID获取失败，code：%d",resCode);
//      }
//    }];
}

#pragma mark -别名设置
- (void)setAlias:(NSString *)alias
{
    [JPUSHService setAlias:alias completion:^(NSInteger iResCode, NSString *iAlias, NSInteger seq) {
        
        if(iResCode == 0){
            GCLog(@"添加别名成功,%@",alias);
        }else{
            GCLog(@"添加别名错误，错误码【%@】",@(iResCode));
        }
        
    } seq:0];

}

- (void)deleteAlias
{
    [JPUSHService deleteAlias:^(NSInteger iResCode, NSString *iAlias, NSInteger seq) {
        GCLog(@"删除别名：code【%@】",@(iResCode));
    } seq:0];
}


#pragma mark - token上报
- (void)application:(UIApplication *)application didRegisterForRemoteNotificationsWithDeviceToken:(NSData *)deviceToken {

    const unsigned *tokenBytes = (const unsigned *)[deviceToken bytes];
    MWCache.deviceToken = [NSString stringWithFormat:@"%08x%08x%08x%08x%08x%08x%08x%08x",
                          ntohl(tokenBytes[0]), ntohl(tokenBytes[1]), ntohl(tokenBytes[2]),
                          ntohl(tokenBytes[3]), ntohl(tokenBytes[4]), ntohl(tokenBytes[5]),
                          ntohl(tokenBytes[6]), ntohl(tokenBytes[7])];
    if (MWCache.user) {
        [self setAlias:[NSString stringWithFormat:@"%lld", MWCache.user.userId]];
    }
    
    [JPUSHService registerDeviceToken:deviceToken];
}

/// token注册失败回调
- (void)application:(UIApplication *)application didFailToRegisterForRemoteNotificationsWithError:(nonnull NSError *)error {
    MWLog(@"<------------------------------ 推送注册失败：%@ ------------------------------>", error);
}


- (void)applicationDidEnterBackground:(UIApplication *)application {
  // Use this method to release shared resources, save user data, invalidate
  // timers, and store enough application state information to restore your
  // application to its current state in case it is terminated later.
  // If your application supports background execution, this method is called
  // instead of applicationWillTerminate: when the user quits.
    //[JPUSHService resetBadge];
    //[JPUSHService setBadge:0];
   //[[UIApplication sharedApplication] setApplicationIconBadgeNumber:0];
   
}

- (void)applicationWillEnterForeground:(UIApplication *)application {
   // [JPUSHService resetBadge];
    //[JPUSHService setBadge:0];
  //[application setApplicationIconBadgeNumber:0];
  //[application cancelAllLocalNotifications];
 
}

#pragma mark - 收到APNS推送
/// iOS 7 Support - 静默推送
- (void)application:(UIApplication *)application didReceiveRemoteNotification:(NSDictionary *)userInfo fetchCompletionHandler:(void (^)(UIBackgroundFetchResult))completionHandler {
    // iOS 7
    [JPUSHService handleRemoteNotification:userInfo];
    completionHandler(UIBackgroundFetchResultNewData);
    MWLog(@"-------------------------- 收到静默推送：%@ --------------------------", userInfo);
}

/// iOS 10 Support - 前台收到推送回调
//- (void)userNotificationCenter:(UNUserNotificationCenter *)center willPresentNotification:(UNNotification *)notification withCompletionHandler:(void (^)(UNNotificationPresentationOptions))completionHandler API_AVAILABLE(ios(10.0)){
//    NSDictionary *userInfo = notification.request.content.userInfo;
//    MWLog(@"-------------------------- 收到前台推送：%@ --------------------------", userInfo);
//    completionHandler(UNNotificationPresentationOptionBadge | UNNotificationPresentationOptionSound | UNNotificationPresentationOptionAlert);
//}



#pragma mark - 点击推送
/// iOS 10 Support - 通过点击推送打开应用的回调
//- (void)userNotificationCenter:(UNUserNotificationCenter *)center didReceiveNotificationResponse:(UNNotificationResponse *)response withCompletionHandler:(void (^)(void))completionHandler  API_AVAILABLE(ios(10.0)) {
//    NSDictionary *userInfo = response.notification.request.content.userInfo;
//    MWLog(@"-------------------------- 点击推送：%@ --------------------------", userInfo);
//}


#pragma mark - JPUSHRegisterDelegate

- (void)jpushNotificationCenter:(UNUserNotificationCenter *)center willPresentNotification:(UNNotification *)notification withCompletionHandler:(void (^)(NSInteger options))completionHandler {
    NSDictionary * userInfo = notification.request.content.userInfo;
    
    UNNotificationRequest *request = notification.request; // 收到推送的请求
    UNNotificationContent *content = request.content; // 收到推送的消息内容
    
    NSNumber *badge = content.badge;  // 推送消息的角标
    NSString *body = content.body;    // 推送消息体
    UNNotificationSound *sound = content.sound;  // 推送消息的声音
    NSString *subtitle = content.subtitle;  // 推送消息的副标题
    NSString *title = content.title;  // 推送消息的标题
    
  if([notification.request.trigger isKindOfClass:[UNPushNotificationTrigger class]]) {
    [JPUSHService handleRemoteNotification:userInfo];
    
      
    GCLog(@"iOS10 前台收到远程通知");

  }
  else {
    // 判断为本地通知
      GCLog(@"iOS10 前台收到本地通知:");
  }
  completionHandler(UNNotificationPresentationOptionBadge|UNNotificationPresentationOptionSound|UNNotificationPresentationOptionAlert); // 需要执行这个方法，选择是否提醒用户，有Badge、Sound、Alert三种类型可以设置
}


- (void)jpushNotificationCenter:(UNUserNotificationCenter *)center didReceiveNotificationResponse:(UNNotificationResponse *)response withCompletionHandler:(void(^)(void))completionHandler {
  
  NSDictionary * userInfo = response.notification.request.content.userInfo;
  UNNotificationRequest *request = response.notification.request; // 收到推送的请求
  UNNotificationContent *content = request.content; // 收到推送的消息内容
  
  NSNumber *badge = content.badge;  // 推送消息的角标
  NSString *body = content.body;    // 推送消息体
  UNNotificationSound *sound = content.sound;  // 推送消息的声音
  NSString *subtitle = content.subtitle;  // 推送消息的副标题
  NSString *title = content.title;  // 推送消息的标题
  
  if([response.notification.request.trigger isKindOfClass:[UNPushNotificationTrigger class]]) {
    [JPUSHService handleRemoteNotification:userInfo];
      GCLog(@"iOS10 收到远程通知:");

  }
  else {
    // 判断为本地通知
      GCLog(@"iOS10 收到本地通知:{\nbody:%@，\ntitle:%@,\nsubtitle:%@,\nbadge：%@，\nsound：%@，\nuserInfo：%@\n}",body,title,subtitle,badge,sound,userInfo);
  }
  completionHandler();  // 系统要求执行这个方法
}


#ifdef __IPHONE_12_0
- (void)jpushNotificationCenter:(UNUserNotificationCenter *)center openSettingsForNotification:(UNNotification *)notification {
    NSString *title = nil;
    if (notification) {
        title = @"从通知界面直接进入应用";
    }else{
        title = @"从系统设置界面进入应用";
    }
    MWLog(@"jpushNotificationCenter:%@", title);
}
#endif


// 向服务器上报推送registrationId
- (void)setRegistrationId
{
   // [GCApi.new setUroraAliasReq:MWCache.registrationId];
    [JPUSHService registrationIDCompletionHandler:^(int resCode, NSString *registrationID) {
      if(resCode == 0){
          GCLog(@"registrationID获取成功：%@",registrationID);
        //  MWCache.registrationId = registrationID;
          [GCApi.new setUroraAliasReq:registrationID];
      }
      else{
          GCLog(@"registrationID获取失败，code：%d",resCode);
      }
    }];
}

@end
