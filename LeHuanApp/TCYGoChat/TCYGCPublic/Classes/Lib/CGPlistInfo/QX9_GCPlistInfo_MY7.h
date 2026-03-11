//
//  CGPlistInfo.h
//  AFBrowser
//
//  Created by admin on 2023/3/10.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN


#define kAppName [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleDisplayName"]

#define kAppId [QX9_GCPlistInfo_MY7 appId]

#define kPackageId [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleIdentifier"]

//#define kPackageId @"com.tcxymw.and"

@interface QX9_GCPlistInfo_MY7 : NSObject

/// 获取plist文件信息
/// - Parameter plistKey: key
+ (NSString *)plistInfoWithKey:(NSString *)plistKey;


/// 获取buglyappId
+ (NSString *)tecentBuglyAppId;


/// 获取qq登录appId
+ (NSString *)qqLoginAppId;


/// 目前好像不用
+ (NSString *)qqLoginAppKey;


/// 获取wx登录appId
+ (NSString *)wxLoginAppId;


+ (NSString *)wxAppSecrect;

//univeraseLink
+ (NSString *)appUniversalLinks;

// 高德地图appKey
+ (NSString *)appAMapKey;


// 网易滑块验证id
+ (NSString *)neteaseCaptchaId;


// 网易一键登录businessId
+ (NSString *)neteaseBusinessId;


// 声网appId
+ (NSString *)agoraAppId;



//iOS 应用线上唯一id
+ (NSString *)iOSAppStoreId;


//跳转到appstore
+ (NSString *)appStoreUrl;


// 七鱼客服appkey
+ (NSString *)qySdkAppKey;

// 极光推送appKey
+ (NSString *)jpushAppKey;


// 拓幻美颜sdk离线key
+ (NSString *)tiuiOfflineKey;

// 仟寻appId
+ (NSInteger)appId;


// shareTrace appkey
+ (NSString *)shareTraceAppkey;

@end

NS_ASSUME_NONNULL_END
