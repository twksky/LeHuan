//
//  GCDefines_Main.h
//  Pods
//
//  Created by alfie on 2022/1/6.
//
//  全局定义，定义应用里关键和重要的信息，如基础域名，SDK key...

#ifndef GCDefines_Main_h
#define GCDefines_Main_h


// 判断是否有DoraemonKit
//#define  hasDoraemonKit 1
/// 版本号
static int SocketVersion = 10000;
/// 默往推送AppID、AppSecret
//static NSString * const MOPushAppID = @"SEnuSbBXbp";
//static NSString * const MOPushAppSecret = @"0561c5f8f40d2eb5cd239bd407e93853";
/// 应用id
//static NSString * const GCAppId = @"1606289169";
/// 声网AppId
//static NSString * const AgoraAppId = @"c5d90d18d5e64cf9b09f449d4dd65436";
/// 网易易盾 - 一键登录 bussid
//static NSString * const GCNTEQLBusinessId = @"77b4983fbffe4cfc836516796b7128f7";
/// 网易易盾 - 行为验证码
//static NSString * const GCNTEVerifyCodeBusinessId = @"c42b51288fea4a2cb5ce89f1312a819f";
/// 高德地图apikey
//static NSString * const GCAMapApiKey = @"8edf7aaa2a69fc2a58510a1233bc6716";
/// App Store地址
//static NSString * const GCAppStoreUrl = @"https://itunes.apple.com/cn/app/id1606289169?mt=8";
/// 七鱼客服SDK AppKey、AppSecret
//static NSString *QYSDKAppKey = @"dab820cd9b046f97b9c0df7251820d0c";
//static NSString *QYSDKAppSecret = @"9E77874F9DAE419BB4FA44337A4F9166";


/// 获取HTTP基础域名
#define GCBaseHttpUrl ([MWCache.urlConfig getHttpUrlWithBadUrl:nil])
/// 获取H5页面地址
#define GCBaseH5Url  ([MWCache.urlConfig getWebUrlWithBadUrl:nil])


#pragma mark - 🌺🌺 获取域名配置接口的地址
/// 线上
static NSString * const GCBaseUrl_Release = @"https://scheme.gzshik.com/scheme/1020";

#pragma mark - 🌺🌺 默认域名配置

#pragma mark - 默认线上环境调试
/// Socket的默认基础域名-线上
static NSString * const GCBaseUrl_DefaultSocket_Release = @"tcp://socket.gzshik.com:6666";
/// HTTP的默认基础域名-线上
static NSString * const GCBaseUrl_DefaultHttp_Release = @"https://znjy-api.gzshik.com";
/// H5的默认基础域名-线上
static NSString * const GCBaseUrl_DefaultWeb_Release = @"https://tcznjy-h5.gzshik.com";
//
static NSString * const GCBaseUrl_BehaviorHttp_Release = @"https://behavior-api.gzshik.com";
//qd
static NSString * const GCBaseUrl_QD_Release = @"https://qd.gzquans.com";

#pragma mark - 默认测试环境调试
/// Socket的默认基础域名-测试服
static NSString * const GCBaseUrl_DefaultSocket_Dev = @"tcp://47.97.87.72:6666";
/// HTTP的默认基础域名-测试服
static NSString * const GCBaseUrl_DefaultHttp_Dev = @"http://47.97.87.72:5679";
/// H5的默认基础域名-测试服
static NSString * const GCBaseUrl_DefaultWeb_Dev = @"http://47.97.87.72:9092";
//
static NSString * const GCBaseUrl_BehaviorHttp_Dev = @"http://47.97.87.72:8070";

#pragma mark - 🌺🌺 DEBUG
#if DEBUG
/// 获取域名配置接口的域名
#define GCBaseUrl_Config  (@[GCBaseUrl_Dev,GCBaseUrl_Release][MWCache.environment])


// 是否有分享功能


#else


#pragma mark - 🌺🌺 Release
/// 请求域名配置的接口域名
#define GCBaseUrl_Config  GCBaseUrl_Release

#endif


#pragma mark - 🌺🌺 开关定义
/// 定义是否启用语聊房版本
//#define GCDEFINE_AUDIOROOM 1
//#define GCDEFINE_AUDIOROOM 1



static NSString * const AppDefaultMaleAvatarUrl = @"https://oss.mowanggz.com/user/icon/male_03.png";
static NSString * const AppDefaultFeMaleAvatarUrl = @"https://oss.mowanggz.com/user/icon/female_03.png";


#define GCHasShareOperation       1

// 是否支持充值
#define GCSupportPay              1


#endif /* GCDefines_Main_h */
