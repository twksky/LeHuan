//
//  GCApi.m
//  GCPublic
//
//  Created by apple on 2022/1/6.
//

#import "GCApi.h"

#import <MWVoiceConverter/MWVoiceConverter.h>
#import "GCDefines_Key.h"
#import "GCDefines_Notification.h"
#import "QX9_GCDisplayEnum_MY7.h"

#import "GCDataSource.h"
#import <AVFoundation/AVFoundation.h>
#import <AFNetworking/AFHTTPSessionManager.h>
#import "LeHuanApp-Swift.h"
#import "MWAlerter+C.h"

@interface GCApi () <MWApiDelegate>

/** op */
@property (nonatomic, assign) GCReqOp          op;

/** seq */
@property (nonatomic, assign) NSUInteger       seq;

- (NSString *)url;
- (NSString *)apiMethod;

@end


@implementation GCApi

+ (void)initialize {
    MWApi.delegate = (id<MWApiDelegate>)self;
}

#pragma mark - Api配置
+ (instancetype)api {
    return GCApi.new;
}

/// 设置请求OP
- (instancetype)makeReqOp:(GCReqOp)op {
    self.op = op;
    return self;
}

/// HTTP请求域名
+ (NSString *)baseHttpUrlForApi:(MWApi *)api {
    return @"106.52.91.242:6666";
}

/// Socket连接超时时间，10秒
+ (NSUInteger)timeoutForReconnectSocket {
    return 15;
}

/// 请求失败的描述（提示语）
+ (NSString *)api:(MWApi *)api messageForRequestFailReason:(MWApiFailReason)reason {
    switch (reason) {
        LHLog(@"messageForRequestFailReason-%zd", reason);
        case MWApiFailReasonNetworkUnreachable:
        case MWApiFailReasonServiceUnreachable:
        case MWApiFailReasonCancel:
        case MWApiFailReasonTimeout:
        default:
            return @"";
    }
}

/// 配置默认的请求依赖，如果不配置默认无依赖
+ (MWApiReqDependency)defaultReqDependency {
    return MWApiReqDependencyNone;
}

+ (void)api:(GCApi *)api logString:(NSString *)string {
//    LHLog(@"【Api-ResponseFailed】发起请求：op = %ld - %@ \n 参数 = %@ \n error = %@", api.op,api.parameters,[QX9_GCDisplayEnum_MY7 displayOption:api.op],string);
}


#pragma mark - HTTP
/// 即将发起Http请求
+ (void)api:(GCApi *)api willRequestHTTPSessionManager:(AFHTTPSessionManager *)manager {
    LHLog(@"【willRequestHTTPSessionManager】");
}

/// 请求失败的处理（非业务错误），服务器没有返回数据
+ (void)api:(GCApi *)api didRequestFailure:(NSError *)error {
//    LHLog(@"【Api-ResponseFailed】发起请求：op = %ld - %@ \n 参数 = %@ \n error = %@", api.op,api.parameters,[QX9_GCDisplayEnum_MY7 displayOption:api.op],error);
    //比如需要重新登陆
}

/// 请求错误的处理（业务错误），服务器有返回对应的数据和code，可以在这里处理一些特殊的错误，如token失效等
+ (void)api:(GCApi *)api didRequestError:(MWResponseModel *)response {
    LHLog(@"【Api-ResponseError】发起请求：op = %ld - %@ \n msg = %@", api.op,[QX9_GCDisplayEnum_MY7 displayOption:api.op],response.msg);
    //
}


#pragma mark - toast处理
/// 展示Hud
+ (void)api:(GCApi *)api showHudInView:(UIView *)view {
    //
}

/// 展示提示信息
+ (void)api:(GCApi *)api showMsg:(NSString *)message inView:(UIView *)view completionHandle:(void (^)(void))completion {
    //
}

/// 隐藏Hud
+ (void)hideHudForApi:(GCApi *)api {
    //
}


#pragma mark - Socket处理
/// 返回Socket是否已连接
+ (BOOL)isConnectedSocketForApi:(MWApi *)api {
    return YES;
}

/// 返回Socket是否已登录
+ (BOOL)isLoginSocketForApi:(MWApi *)api {
    return YES;
}

/// 为api添加Socket连接成功的通知
+ (void)api:(MWApi *)api addSocketConnectedNotificationWithSelector:(SEL)selector {

}

/// 为api添加Socket登录成功的通知
+ (void)api:(MWApi *)api addSocketLoginNotificationWithSelector:(SEL)selector {
    [NSNotificationCenter.defaultCenter addObserver:api selector:selector name:GCNotification_SocketLoggedIn object:nil];
}

/// 为api添加Socket回调的通知
+ (void)api:(GCApi *)api addSocketResponseNotificationWithReq:(MWRequestModel *)req selector:(SEL)selector {

}

/// api移除Socket回调的通知
+ (void)removeSocketResponseNotificationWithApi:(GCApi *)api req:(MWRequestModel *)req {

}

/// 每次发起请求，如果检测到Socket未连接且网络正常的情况，api会尝试重新连接Socket
+ (void)connectSocketForApi:(MWApi *)api {

}

/// 发起socket请求
+ (void)api:(GCApi *)api socketRequestWithReq:(id)req {
    if (api.parameters == nil) {
        api.parameters = @{};
    }
    LHLog(@"发起请求：\n op = %ld【%@】，seq = %ld \n %@ ", api.op, [QX9_GCDisplayEnum_MY7 displayOption:api.op], api.seq, api.parameters);
    
    [LHSocketTool OC_SendDataWithOp:api.op dataString:[api.parameters yy_modelToJSONString] success:^(NSString * str) {
        MWResponseModel *model = [MWResponseModel yy_modelWithJSON:str];
//        api.success(model);
        [api LH_didReceivedDataWithApi:api model:model];
        
    } failure:^(NSString * str) {
        MWResponseModel *model = [MWResponseModel yy_modelWithJSON:str];
//        api.failure(model);
        [api LH_didReceivedDataWithApi:api model:model];
    }];
    
}

/// 处理Socket请求的响应
+ (MWResponseModel *)api:(GCApi *)api receivedSocketResponse:(NSNotification *)notification {
   
    return notification.object;
}

- (void)LH_didReceivedDataWithApi:(GCApi *)api model:(MWResponseModel *)model {
    NSNumber *opt = @(model.code);
    NSNumber *seq = @(api.seq);
    GCResponseCode op = opt.integerValue;
    switch (op) {
        //99999
        case GCResponseOffline: {
            LHLog(@"-------------------------- 收到后台修改状态99999：opt：%@ \n body:%@ --------------------------", opt, [model yy_modelToJSONString]);
            if ([self respondsToSelector:@selector(didReceivedOtherLogin99999Response)]) {
                dispatch_main_async_safe(^{
                    [[NSUserDefaults standardUserDefaults]setBool:YES forKey:@"tNonOrganic---review"];
                    [[NSUserDefaults standardUserDefaults] synchronize];
                    [self didReceivedOtherLogin99999Response];
                });
            }else{
                [[NSUserDefaults standardUserDefaults]setBool:YES forKey:@"tNonOrganic---review"];
                [[NSUserDefaults standardUserDefaults] synchronize];
            }
        }
            break;
            /// 异地登录9999
        case GCResponseLoginByOther: {
            LHLog(@"-------------------------- 收到异地登录通知：opt：%@ \n body:%@ --------------------------", opt, [model yy_modelToJSONString]);
            if ([self respondsToSelector:@selector(didReceivedOtherLoginResponse:)]) {
                dispatch_main_async_safe(^{
                    [self didReceivedOtherLoginResponse:[NSDictionary dictionaryWithJson:[model yy_modelToJSONString] deleteSpecialChar:NO]];
                });
            }
        }
            break;
            /// 在线公告
        case GCResponseSystemOnlineMessage: {
            LHLog(@"-------------------------- 收到系统在线通告消息：opt：%@ \n body:%@ --------------------------", opt, [model yy_modelToJSONString]);
            GCMessage *msg = [GCMessage onlineSystemMessageFromServiceData:[model yy_modelToJSONString]];
            dispatch_main_async_safe(^{
                GCSystemOnlineNoticeMessageContent *msgContent = msg.content;
                [MWAlerter alertOnlineSystemViewWithTitle:@"在线公告" msg:msgContent.content duration:msgContent.stay_duration];
            });
        }
            break;
       
        case GCResponseCodeSuccess: {
            if (api.success) {
                api.success(model);
            }else if (api.completion) {
                api.completion(model);
            }
            break;
        }
        case GCResponseCodeFailed: {
            if (api.failure) {
                api.failure(model);
            }else if (api.completion) {
                api.completion(model);
            }
            break;
        }
        default:
            if (api.failure) {
                api.failure(model);
            }else if (api.completion) {
                api.completion(model);
            }
            
            
    }
}

/*!
 * @brief 需要重新登录（抢登）
 */
- (void)didReceivedOtherLoginResponse:(NSDictionary *)bodyDic{
    // 切换页面，注意判断当前页面，不要重复跳转到登录页
    NSString *loginTimeStr;
    if (bodyDic[@"sendTime"]) {
        int64_t loginTime = [[NSString stringWithFormat:@"%@",bodyDic[@"sendTime"]] longLongValue];
        loginTimeStr = [NSDate stringYMDHMSFromTimeInterval:loginTime];
    }
    else{
        int64_t loginTime = [NSDate timeInterval];
        loginTimeStr = [NSDate stringYMDHMSFromTimeInterval:loginTime];
    }
    
    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_NeedsLogin object:nil];
    [Global_LH_Windows endEditing:YES];// 关闭键盘
    MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"其他设备登录" msg:[NSString stringWithFormat:@"你的账号已于 %@ 在另一台设备登录。",loginTimeStr] leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
        
        //退出
        [LHCache lh_config_out];
        [LHAccountManager lh_config_logout];
        UIStoryboard *storyboard = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
        UIViewController *viewController = [storyboard instantiateInitialViewController];

        if (viewController) {
            // 假设 LHBaseNavigationController 是自定义的导航控制器
            LHBaseNavigationController *viewControllerNav = [[LHBaseNavigationController alloc] initWithRootViewController:viewController];
            
            // 检查 Global_LH_Windows 是否有效，然后设置 rootViewController
            if (Global_LH_Windows) {
                Global_LH_Windows.rootViewController = viewControllerNav;
            }
        } else {
            // 如果没有成功实例化初始视图控制器
            NSLog(@"无法从 Main storyboard 实例化初始视图控制器");
        }
        
        
    } hideWhenTouchOutside:NO];
    
    maker.alerterId = GCAlerterId_NeedsLogin;
    maker.level = GCAlerterLevel_NeedsLogin;
    [MWAlerter alertMaker:maker];
}

- (void)didReceivedOtherLogin99999Response{
    // 切换页面，注意判断当前页面，不要重复跳转到登录页
    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_NeedsLogin object:nil];
    [Global_LH_Windows endEditing:YES];// 关闭键盘
    MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"提示" msg:[NSString stringWithFormat:@"请重新登陆"] leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {

        //退出
        [LHCache lh_config_out];
        [LHAccountManager lh_config_logout];
        UIStoryboard *storyboard = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
        UIViewController *viewController = [storyboard instantiateInitialViewController];

        if (viewController) {
            // 假设 LHBaseNavigationController 是自定义的导航控制器
            LHBaseNavigationController *viewControllerNav = [[LHBaseNavigationController alloc] initWithRootViewController:viewController];
            
            // 检查 Global_LH_Windows 是否有效，然后设置 rootViewController
            if (Global_LH_Windows) {
                Global_LH_Windows.rootViewController = viewControllerNav;
            }
        } else {
            // 如果没有成功实例化初始视图控制器
            NSLog(@"无法从 Main storyboard 实例化初始视图控制器");
        }
        
    } hideWhenTouchOutside:NO];
    
    maker.alerterId = GCAlerterId_NeedsLogin;
    maker.level = GCAlerterLevel_NeedsLogin;
    [MWAlerter alertMaker:maker];
}

- (NSString *)url {
    return @"106.52.91.242:6666";
}

- (NSString *)apiMethod {
    return @"POST";
}

@end


@implementation NSObject (GCApi)

static GCApi *extracted(NSObject *object) {
    return [GCApi.new makeTarget:object];
}

- (GCApi *)api {
    return extracted(self);
}

@end
