//
//  GCApplicationProxy.m
//  GCPublic
//
//  Created by alfie on 2022/1/25.
//

#import "GCApplicationProxy.h"
#import "GCApplicationProxy+Push.h"
#import "GCApplicationProxy+OpenUrlEvent.h"
#import <MWThirdShare/MWShareService.h>
#import <QYSDK/QYSDK.h>
#import <AMapFoundationKit/AMapFoundationKit.h>
#import <AliyunIdentity/AliyunService.h>
#import <CoreTelephony/CTCellularData.h>
#import "MOCrash.h"
#import <MWMarsLog/MWMarsLog.h>
#import <AFBrowser/AFPlayer.h>

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCModuleProxy.h>
#import <GCPublic/GCModuleService.h>
#import <GCPublic/GCSocketProxy.h>
#import <GCPublic/QX9_GCLocationManager_MY7.h>
#import <GCPublic/QX9_GCPermission_MY7.h>
#import "GCAudioSessionProxy.h"
#import "GCCommonDatabase.h"
#import "QX9_GCPlistInfo_MY7.h"
//#import "QX9_GCBeautyManager_MY7.h"
#import <SharetraceSDK/SharetraceSDK.h>
#import <QxReportSDK/QXPublic.h>
#import <GCPublic/HttpUtil.h>
#import "NSArray+YYAdd.h"
#import "QX9_GCDevice_MY7.h"
#import "GCShitiGiftReceiveTostViewQueueManager.h"
#import "OSSReachability.h"

BOOL Global_F_Network_Status;
NSMutableDictionary *Global_F_TriggerTopDic;
NSMutableArray *Global_F_TriggerTopArr;
int Global_F_triggerTopNum;
int Global_F_alreadyTopNum;

@interface GCApplicationProxy ()

@property (nonatomic, assign) BOOL domainsOK;

@property (nonatomic, strong) OSSReachability *reachability;

@end

@implementation GCApplicationProxy

#pragma mark - 生命周期
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
   
    
    NSMutableDictionary *dic = [[NSUserDefaults standardUserDefaults] valueForKey:@"Glob_ShititostDic_Key"];
    if (dic == nil) {
        Glob_ShititostDic = [NSMutableDictionary dictionary];
    }else{
        // 将字典中的 NSData 数组转换为 GCGiftModel 数组（如果需要的话，这里保持原样，因为读取时会转换）
        // 注意：这里保持字典结构不变，因为存储时已经转换为 NSData 数组
        Glob_ShititostDic = [dic mutableCopy];
    }
    NSMutableArray *toparr = [[NSUserDefaults standardUserDefaults] valueForKey:@"Glob_toparr_Key"];
    if (toparr == nil) {
        Global_F_TriggerTopArr = [NSMutableArray array];
    }else{
        Global_F_TriggerTopArr = [toparr mutableCopy];
    }
    Global_F_TriggerTopDic = [NSMutableDictionary dictionary];
    self.tempLaunchOptions = launchOptions;
    
    [self clearSplash];
    //每次启动先设置为0
    MWCache.alertRecommendVideoTime = 0;
    
    // 配置Crash
   // [self configCrash];
    
    // 配置代理
    MWCache.delegate = GCModuleService.class;
    MWToast.delegate = GCModuleProxy.class;
    AFBrowserViewController.loaderProxy = GCModuleProxy.class;
    MWPageStateMaker.makerDelegate = GCModuleProxy.class;
    MWAlerter.delegate = GCModuleProxy.class;
    MWAudioPlayer.delegate = GoChat.audioSessionProxy;
    QX9_GCIAPManager_MY7.delegate = GCModuleProxy.class;
    [QX9_GCIAPManager_MY7 addTransactionObserver];
    
    // 获取联网状态
    [self getNetWorkingStatus];

    // 请求域名配置
//    [GoChat.resendService getUrlConfig];

    self.reachability = [OSSReachability reachabilityForInternetConnection];
    
    // 开始监听
    [self.reachability startNotifier];
    
    // 注册通知监听网络变化
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(networkChanged:)
                                                 name:ossReachabilityChangedNotification
                                               object:nil];
    
    [GCTrackerProxy registTrackerLaunchOptions:launchOptions];
    // socket连接
    GCSocketClient.defaultClient.delegate = GCSocketProxy.shareProxy;

    // 初始化MOPushSDK
    if (MWCache.userPrivacyAndProtocolAgreeKey) {
        [self registerPushSDK];
        [self initTiUiSDK];
    }
    
    // 埋点初始化
//    if (MWCache.userPrivacyAndProtocolAgreeKey) {
//        [MODataClient registerWithAppKey:@"test" appSecret:@"123123" delegate:GCTrackerProxy.defaultProxy];
//    }
    [GCTrackerProxy registTrackerLaunchOptions:launchOptions];

    // socket连接
    GCSocketClient.defaultClient.delegate = GCSocketProxy.shareProxy;
    [GoChat.resendService getBaseConfig:^(BOOL isS) {
        if(isS){
            self.domainsOK = YES;
            [GCSocketClient.defaultClient disconnect:NO switchUrl:YES];
            [GCSocketClient.defaultClient connect];
        }else{
            self.domainsOK = NO;
        }
    }];
    
    // 初始化音视频
    [GCRtcModuleService initRtc];
    
    
    
    // 三方分享
    MWShareService.config = [MWShareConfig configWithWxAppID:[QX9_GCPlistInfo_MY7 wxLoginAppId] wxAppSecret:[QX9_GCPlistInfo_MY7 wxAppSecrect] qqAppID:[QX9_GCPlistInfo_MY7 qqLoginAppId] qqAppKey:[QX9_GCPlistInfo_MY7 qqLoginAppKey] universalLink:[QX9_GCPlistInfo_MY7 appUniversalLinks]];
    
    MWShareService.config.authModel = kMWAuthModeServerSideCode;

    // 高德地图
    [AMapServices sharedServices].apiKey = [QX9_GCPlistInfo_MY7 appAMapKey];
    
    //bugly
    [GCModuleService startBugReport];
    
    // 阿里云
    [AliyunService initAliyunSdk];
    // 启动app时，上报定位信息
    BOOL permission = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Location];
    if (permission && MWCache.userPrivacyAndProtocolAgreeKey) {
        [[QX9_GCLocationManager_MY7 shareInstance] startSingleLocationWithIsUpdateServer:YES completionBlock:nil];
    }
    
    // 初始化七鱼客服SDK
    [self registerQYSDK];
    
    
    [Sharetrace initWithDelegate:self];
    
    //如果已经同意隐私政策协议
    if(MWCache.userPrivacyAndProtocolAgreeKey){
        // 初始化仟寻sdk
        QX_SDK_INIT;
    }
    
    [[GCApi new] getUrlConfig];
    
    // 初始化openInstallSDK
#ifdef hasOpenInstallSDK
    [OpenInstallSDK initWithDelegate:self];
#endif
    
    // 根控制器
    self.window = [[GCWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.window.rootViewController = GCModuleService.createRootViewController;
    [self.window makeKeyAndVisible];
    
    //中科合作卡住3秒
    sleep(1);

    return YES;
}

/// 应用退出
- (void)applicationWillTerminate:(UIApplication *)application {
    [GCSocketClient.defaultClient disconnect];
    [QX9_GCIAPManager_MY7 removeTransactionObserver];
    [MWMarsLog appenderClose];
}

- (void)applicationWillResignActive:(UIApplication *)application {
    [AFPlayerView pauseAllPlayer:(AFPlayerPauseAllReasonByApplicationInactive)];
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    [AFPlayerView resumeAllPlayer];
    //[GCSocketClient.defaultClient connect];
}

- (void)applicationWillEnterForeground:(UIApplication *)application {

}


#pragma mark - 横竖屏
-(UIInterfaceOrientationMask)application:(UIApplication *)application supportedInterfaceOrientationsForWindow:(UIWindow *)window {
//    if (self.allowRotation) {//如果设置了allowRotation属性，支持全屏
//        return UIInterfaceOrientationMaskAll;
//    }
    return UIInterfaceOrientationMaskPortrait;//默认全局不支持横屏
}


#pragma makr - log
+ (void)openLog {
    [MWMarsLog openXLog];
}


#pragma mark - 获取联网状态
- (void)getNetWorkingStatus {
    if (@available(iOS 9.0, *)) {
        CTCellularData *cellularData = [[CTCellularData alloc]init];
        cellularData.cellularDataRestrictionDidUpdateNotifier =  ^(CTCellularDataRestrictedState state){
            switch (state) {
                case kCTCellularDataRestricted:{
                    Global_F_Network_Status = NO;
                    GCLog(@"--网络权限--- Restricrted");
                    if (self.domainsOK) {
                        return;
                    }
                    [GoChat.resendService getBaseConfig:^(BOOL isS) {
                        if(isS){
                            self.domainsOK = YES;
                            [GCSocketClient.defaultClient disconnect:NO switchUrl:YES];
                            [GCSocketClient.defaultClient connect];
                        }else{
                            self.domainsOK = NO;
                        }
                    }];
                    break;
                }
                case kCTCellularDataNotRestricted:{
                    GCLog(@"--网络权限--- Not Restricted");
                    Global_F_Network_Status = YES;
                    if (self.domainsOK) {
                        return;
                    }
                    [GoChat.resendService getBaseConfig:^(BOOL isS) {
                        if(isS){
                            self.domainsOK = YES;
                            [GCSocketClient.defaultClient disconnect:NO switchUrl:YES];
                            [GCSocketClient.defaultClient connect];
                        }else{
                            self.domainsOK = NO;
                        }
                    }];
                    break;
                }
                case kCTCellularDataRestrictedStateUnknown:
                {
                    GCLog(@"--网络权限--- Unknown");
                    Global_F_Network_Status = YES;
                    if (self.domainsOK) {
                        return;
                    }
                    [GoChat.resendService getBaseConfig:^(BOOL isS) {
                        if(isS){
                            self.domainsOK = YES;
                            [GCSocketClient.defaultClient disconnect:NO switchUrl:YES];
                            [GCSocketClient.defaultClient connect];
                        }else{
                            self.domainsOK = NO;
                        }
                    }];
                    break;
                }
                default:
                    break;
            };
        };
    }
}

- (void)networkChanged:(NSNotification *)notification {
    OSSReachability *reachability = (OSSReachability *)notification.object;
    OSSNetworkStatus status = [reachability currentReachabilityStatus];

    switch (status) {
        case OSSNotReachable:
            NSLog(@"--网络⚠️ 无网络连接");
            Global_F_Network_Status = NO;
            break;
        case OSSReachableViaWiFi:
            NSLog(@"--网络✅ WiFi 连接");
            Global_F_Network_Status = YES;
            break;
        case OSSReachableViaWWAN:
            NSLog(@"--网络📶 移动网络连接");
            Global_F_Network_Status = YES;
            break;
        default:
            break;
    }
}

#pragma mark - 七鱼客服SDK
- (void)registerQYSDK {
    QYSDKOption *option = [[QYSDKOption alloc] init];
    option.appKey = [QX9_GCPlistInfo_MY7 qySdkAppKey];
    option.appName = kAppName;
    option.isFusion = NO;
    [QYSDK.sharedSDK registerWithOption:option];
    GCUserModel *user = MWCache.user;
}


#pragma mark - Crash
- (void)configCrash {
    [MOCrash openCrashProtector:MOCrashTypeContainers catchErrorHandler:^(MOCrashError * _Nullable error) {
        GCLog(@" ------------------ error = %@",error.errorInfos);
        
        NSString * strReason;
        for (NSString *key in error.errorInfos.allKeys) {
            if (![key isEqualToString:MOCrashErrorCallStackSymbols]) {
                strReason = [error.errorInfos valueForKey:key];
                break;
            }
        }
        
#if DEBUG
        UIAlertController *alertController = [UIAlertController alertControllerWithTitle:error.errorName message:[NSString stringWithFormat:@"%@",error.errorInfos] preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        }];
        // add acton
        [alertController addAction:cancelAction];
//        [[GoChat currentVc] presentViewController:alertController animated:YES completion:nil];
        [GCModuleService bugReportWithName:error.errorName reason:@(error.errorType).stringValue userInfo:error.errorInfos];
#else
        [GCModuleService bugReportWithName:error.errorName reason:@(error.errorType).stringValue userInfo:error.errorInfos];
#endif
    }];
}


- (void)clearSplash
{
    BOOL changeLanuch = YES; //如果发版本后修改了启动图需要修改这个值
    if(changeLanuch /*&& !MWCache.clearSplash*/){
        NSError *error;
        [NSFileManager.defaultManager removeItemAtPath:[NSString stringWithFormat:@"%@/Library/SplashBoard",NSHomeDirectory()] error:&error];
        if (error) {
            NSLog(@"Failed to delete launch screen cache: %@",error);
        }
        MWCache.clearSplash = YES;
    }
    
}


- (void)initTiUiSDK
{
//    NSString *sanboxTillusory = [[NSSearchPathForDirectoriesInDomains(NSLibraryDirectory, NSUserDomainMask, YES) lastObject]stringByAppendingString:@"/Tillusory"];
//    [[TiSDK shareInstance] setResPath:sanboxTillusory];
//    NSString *key = [QX9_GCPlistInfo_MY7 tiuiOfflineKey];
//    [[TiSDK shareInstance] initOffline:key];
    
    
}


#pragma mark 全局获取application
+ (GCApplicationProxy *)applicationProxy
{
    GCApplicationProxy *app = (GCApplicationProxy *)[[UIApplication sharedApplication] delegate];
    return app;
}

- (void)getWakeUpTrace:(AppData * _Nullable)appData
{
    NSLog(@"ShareTrace success:  getWakeUpTrace：%@", [appData paramsData]);
}


#pragma mark - ios监听用户是否触摸了屏幕的一种实现
- (void)sendEvent:(UIEvent *)event
{
    [super sendEvent:event];//这里一定不能漏掉，否则app将不能成功启动。
    
//    if(MWCache.user.isMale) return;
    
    NSSet *allTouches = [event allTouches];
    if ([allTouches count] > 0)
    {
        UITouchPhase phase = ((UITouch *)[allTouches anyObject]).phase;
        if (phase == UITouchPhaseBegan){
            //NSLog(@"send event");
            GCLog(@"user has Touch Screen");
            self.hasTouchScreen = YES;
        }
           
    }
}



@end
