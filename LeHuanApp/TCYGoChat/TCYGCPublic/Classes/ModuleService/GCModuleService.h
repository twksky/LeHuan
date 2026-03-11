//
//  GCModuleService.h
//  AFBrowser
//
//  Created by alfie on 2022/1/6.
//
//  全局组件服务

#import <Foundation/Foundation.h>
#import "GCGiftModuleService.h"
#import "GCHomeModuleService.h"
#import "GCIMModuleService.h"
#import "GCLoginModuleService.h"
#import "GCMineModuleService.h"
#import "GCMomentModuleService.h"
#import "GCReportModuleService.h"
#import "GCRoomModuleService.h"
#import "GCRtcModuleService.h"
#import "GCInteractionModuleService.h"

@class TZImagePickerController;

@interface GCModuleService : NSObject <MWAssetsProtocol>

/// 设置 MWCache 的资源委托（LeHuan 宿主应用调用）
+ (void)lh_dele;

/// 获取服务器时间
+ (int64_t)serverTimestamp;

/// 创建根控制器
+ (UIViewController *)createRootViewController;

/// 网络是否可用
+ (BOOL)isNetWorkReachable;

/// Socket是否已连接
+ (BOOL)isSocketConnected;

/// Socket是否已认证成功
+ (BOOL)isSocketLoggedIn;

/// 当前登录用户Id
+ (NSString *)userId;

/// 登录成功进入首页
+ (void)loginSuccessJumpHomeVC;

/// 退出登录的统一处理
+ (void)logout;

/// 退出登录
/// @param isRoveked 注销自动退出登录，但不切换页面
+(void)logoutWithIsRoveked:(BOOL)isRoveked;

/// 打开app设置
+ (void)openAppSetting;

/// 获取keywindow
+ (UIWindow *)getKeyWindow;

/**
 *  听筒和扬声器的切换
 *
 *  @param speaker   是否转为扬声器，NO则听筒
 *  @param temporary 决定使用kAudioSessionProperty_OverrideAudioRoute还是kAudioSessionProperty_OverrideCategoryDefaultToSpeaker
 */
+ (void)redirectAudioRouteWithSpeaker:(BOOL)speaker temporary:(BOOL)temporary;


#pragma mark - tracker

+ (void)trackerLogin;

/////同MODataClient
//+ (MOTrackData *)beginTrack:(NSString *)action;
//
/////同MODataClient
//+ (void)endTrack:(int64_t)trackId attributes:(NSDictionary * _Nullable)attributes;

#pragma mark - bug report
///启动崩溃上报
+ (void)startBugReport;
///绑定用户
+ (void)bindBugReportUserId;
///手动上报错误
+ (void)bugReportWithName:(NSString *)name reason:(NSString *)reason userInfo:(NSDictionary *)userInfo;


#pragma mark - 获取wkwebview控制器
/// 获取wkwebview控制器
/// @param url webview地址
+(UIViewController *)getWkWebViewControllerWihtUrl:(NSString *)url;

#pragma mark -- Debug
/// 获取h5环境切换控制器
+(UIViewController *)getDebugChangeAddressViewController;
/// 获取登录用户信息控制器
+(UIViewController *)getDebugUserInfoViewController;
/// 获取清除缓存
+(UIViewController *)getDebugCleanCacheController;

/// 跳转应用市场
+(void)openAppStore;

#pragma mark - 三方sdk注册

/// 初始化埋点
+(void)registerMODataSDK;

#pragma mark - 获取自定义UI图片选择器

/// 获取自定义UI图片选择器
/// @param maxCount 选择图片或者视频的最大数
/// @param delegate 代理必须实现 TZImagePickerControllerDelegate
+ (TZImagePickerController *_Nullable)imagePickerWithSelectMaxCount:(NSUInteger)maxCount delegate:(id _Nonnull )delegate;

/// 获取自定义UI图片选择器
/// @param maxCount 选择图片或者视频的最大数
/// @param delegate 代理必须实现 TZImagePickerControllerDelegate
/// @param completion 获取图片选择器回调，没有权限的情况下为空
+ (void)getImagePickerWithSelectMaxCount:(NSUInteger)maxCount delegate:(id _Nonnull)delegate completion:(void(^)(TZImagePickerController *_Nullable ctl))completion;

+ (void)gotoDwonload:(NSString *)url;
@end


