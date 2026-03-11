//
//  GoChat.h
//  Public
//
//  Created by alfie on 2022/2/18.
//
//  项目全局管理

#import <Foundation/Foundation.h>
#import "GCDownloadService.h"
#import "GCOfflineService.h"
#import "GCResendService.h"
#import "GCTimerService.h"
#import "GCBadgeService.h"
#import "GCGlobalService.h"
#import "GCPushProxy.h"
#import "GCAudioSessionProxy.h"

@interface GoChat : NSObject

/// 全局串行队列单例
+ (dispatch_queue_t)serialQueue;

/// 推送代理
+ (GCPushProxy *)pushProxy;

/// 音频控制代理
+ (GCAudioSessionProxy *)audioSessionProxy;

/// 全局服务
+ (GCGlobalService *)globalService;

/// 下载服务
+ (GCDownloadService *)downloadService;

/// 离线服务
+ (GCOfflineService *)offlineService;

/// 消息重发服务
+ (GCResendService *)resendService;

/// 定时服务
+ (GCTimerService *)timerService;

/// 获取当前展示的控制器
+ (UIViewController *)currentVc;

/// 获取当前window
+ (UIWindow *)window;

+ (UINavigationController *)getCurrentNavigation;

/// 网络是否可用，不包括未识别的状态
+ (BOOL)isNetWorkReachable;

/// 网络是否不可用，不包括未识别的状态
+ (BOOL)isNetWorkUnreachable;

/// 是否Wifi网络
+ (BOOL)isWifi;

/// 是否WWAN网络
+ (BOOL)isWWAN;

/// Socket是否已连接
+ (BOOL)isSocketConnected;

/// Socket是否已认证成功
+ (BOOL)isSocketLoggedIn;

/// App当前是否审核环境
+ (BOOL)isAppReviewing;

/// 获取谁看过我会话的id
+ (int64_t)visitorId;

/// push控制器，使用这个方法跳转相对安全些
+ (void)pushViewController:(UIViewController *)viewController;

@end



