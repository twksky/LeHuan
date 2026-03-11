//
//  CGPlistInfo.m
//  AFBrowser
//
//  Created by admin on 2023/3/10.
//

#import "QX9_GCPlistInfo_MY7.h"

@implementation QX9_GCPlistInfo_MY7

/// 获取plist文件信息
/// - Parameter plistKey: key
+ (NSString *)plistInfoWithKey:(NSString *)plistKey {
    
    if(plistKey == nil || plistKey.length <= 0){
        return @"";
    }
    NSDictionary *infoDictionary = [[NSBundle mainBundle] infoDictionary];
    NSString *plistInfo = [infoDictionary objectForKey:plistKey];
    return plistInfo ?: @"";
}



/// 获取buglyappId
+ (NSString *)tecentBuglyAppId
{
    NSString *plistKey = @"qx_tencent_bugly_appid";
    return [self plistInfoWithKey:plistKey];
}


/// 获取qq登录appId
+ (NSString *)qqLoginAppId
{
    //101998621(旧版) 102052575（新版）
    NSString *plistKey = @"qx_qq_login_appid";
    return [self plistInfoWithKey:plistKey];
}



/// 目前好像不用
+ (NSString *)qqLoginAppKey
{
    return @"53oLdgUEl5B3h7IG";
}


/// 获取qq登录appId
+ (NSString *)wxLoginAppId
{
    //wx6ae580bda4915931(以前)
    NSString *plistKey = @"qx_wx_login_appid";
    return [self plistInfoWithKey:plistKey];
}


// 目前没有用到
+ (NSString *)wxAppSecrect
{
    //return @"234bd9e055dbc22454d7a6df0a7111d2";
    return @"568f615afc088ce8b318abddd31405c9";
}


// 换appId后需要再苹果后台重新生成
+ (NSString *)appUniversalLinks
{
    //https://cy.mowanggz.com 以前的https://apple.92qianxun.com/
    NSString *plistKey = @"qx_app_universal_links";
    return [self plistInfoWithKey:plistKey];
}


// 高德地图appKey
+ (NSString *)appAMapKey{
    
    NSString *plistKey = @"qx_app_amap_key";
    
    return [self plistInfoWithKey:plistKey];
}


// 网易滑块验证id
+ (NSString *)neteaseCaptchaId{
    
    NSString *plistKey = @"qx_app_netease_captchaid";
    return [self plistInfoWithKey:plistKey];
    
}

// 网易一键登录businessId
+ (NSString *)neteaseBusinessId{
    
    NSString *plistKey = @"qx_app_netease_businessid";
    return [self plistInfoWithKey:plistKey];
}


// 声网appId
+ (NSString *)agoraAppId{
    NSString *plistKey = @"qx_app_agora_appid";
    return [self plistInfoWithKey:plistKey];
}


//iOS 应用线上唯一id
+ (NSString *)iOSAppStoreId
{
    NSString *plistKey = @"qx_app_appstoreid";
    return [self plistInfoWithKey:plistKey];
}


// 跳转到appStore
+ (NSString *)appStoreUrl
{
    NSString *appId = [self iOSAppStoreId];
    NSString *url = [NSString stringWithFormat:@"https://itunes.apple.com/cn/app/id%@?mt=8",appId];
    return url;
    
}

// 七鱼客服appkey
+ (NSString *)qySdkAppKey
{
    NSString *plistKey = @"qx_app_qy_appkey";
    return [self plistInfoWithKey:plistKey];
}


+ (NSString *)qySdkAppSecret
{
    return @"AA6CCAA957104161A73655C4D59401A1";
}

// 极光推送appId
+ (NSString *)jpushAppKey
{
    NSString *plistKey = @"qx_app_jpush_appkey";
    return [self plistInfoWithKey:plistKey];
}


// 拓幻美颜sdk离线key
+ (NSString *)tiuiOfflineKey
{
    NSString *plistKey = @"qx_app_tiui_offline_key";
    return [self plistInfoWithKey:plistKey];
}

// 仟寻appId
+ (NSInteger)appId
{
    NSString *plistKey = @"qx_app_id";
    return [[self plistInfoWithKey:plistKey] integerValue];
}

// shareTrace appkey
+ (NSString *)shareTraceAppkey
{
    NSString *plistKey = @"com.sharetrace.APP_KEY";
    return [self plistInfoWithKey:plistKey];
}

@end
