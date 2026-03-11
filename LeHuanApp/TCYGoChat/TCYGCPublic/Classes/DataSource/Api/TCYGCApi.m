//
//  GCApi.m
//  GCPublic
//
//  Created by alfie on 2022/1/6.
//

#import "TCYGCApi.h"
#import <MWToast/MWToast.h>
#import <MWPlayer/MWAudioPlayer.h>
#import <MWVoiceConverter/MWVoiceConverter.h>
#import "GCDefines_Key.h"
#import "GCDefines_Notification.h"
#import "GCSocketClient.h"
#import "GCUrlConfigModel.h"
#import "QX9_GCDisplayEnum_MY7.h"
#import "GCDefines_Main.h"
#import <GCPublic/GCDataSource.h>
#import <AVFoundation/AVFoundation.h>
#import <AFNetworking/AFHTTPSessionManager.h>

BOOL Global_4501;

@interface TCYGCApi () <MWApiDelegate>

/** Toast */
@property (nonatomic, strong) MWToast          *toast;

/** op */
@property (nonatomic, assign) GCReqOp          op;

/** seq */
@property (nonatomic, assign) NSUInteger       seq;

- (NSString *)url;
- (NSString *)apiMethod;

@end


@implementation TCYGCApi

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
    return GCBaseHttpUrl;
}

/// Socket连接超时时间，10秒
+ (NSUInteger)timeoutForReconnectSocket {
    //return 10;
    return 15;
}

/// 请求失败的描述（提示语）
+ (NSString *)api:(MWApi *)api messageForRequestFailReason:(MWApiFailReason)reason {
    switch (reason) {
        case MWApiFailReasonNetworkUnreachable:
        case MWApiFailReasonServiceUnreachable:
            return GCKey_NetWorkUNReachable;
            return @"";
            
        case MWApiFailReasonCancel:
            return @"取消请求";
            
        case MWApiFailReasonTimeout:
            [GCSocketClient.defaultClient connect];
            return @"请求超时";

        default:
            return @"";
    }
}

/// 配置默认的请求依赖，如果不配置默认无依赖
+ (MWApiReqDependency)defaultReqDependency {
    
    if (!MWCache.authKey) return MWApiReqDependencyLogin;
    return AFNetworkReachabilityManager.sharedManager.networkReachabilityStatus == AFNetworkReachabilityStatusNotReachable ? MWApiReqDependencyLogin : MWApiReqDependencyUntilLogin;
}

+ (void)api:(GCApi *)api logString:(NSString *)string {
    NSLog(@"%@", string);
}


#pragma mark - HTTP
/// 即将发起Http请求
+ (void)api:(GCApi *)api willRequestHTTPSessionManager:(AFHTTPSessionManager *)manager {
    NSLog(@"【HTTP-%@】发起请求：url = %@ \n parameters = %@", api.apiMethod, api.url, api.parameters);
}

/// 请求失败的处理（非业务错误），服务器没有返回数据
+ (void)api:(GCApi *)api didRequestFailure:(NSError *)error {
    NSLog(@"【Api-ResponseFailed】发起请求：url = %@ \n error = %@", api.url, error);
}

/// 请求错误的处理（业务错误），服务器有返回对应的数据和code，可以在这里处理一些特殊的错误，如token失效等
+ (void)api:(GCApi *)api didRequestError:(MWResponseModel *)response {
    NSLog(@"【Api-ResponseError】发起请求：url = %@ \n msg = %@", api.url, response.msg);
}


#pragma mark - toast处理
/// 展示Hud
+ (void)api:(GCApi *)api showHudInView:(UIView *)view {
    if (api.toast) {
        [api.toast hide];
        api.toast = nil;
    }
    api.toast = MWToast.new;
    api.toast.superView(view).showHud();
}

/// 展示提示信息
+ (void)api:(GCApi *)api showMsg:(NSString *)message inView:(UIView *)view completionHandle:(void (^)(void))completion {
    if (api.toast) {
        [api.toast hide];
        api.toast = nil;
    }
    if (message.length) {
        api.toast = MWToast.new;
        api.toast.showMsg(message).userInteractionEnabled(NO).superView(view).autoHideFinished(^{
            if (completion) {
                completion();
            }
        });
    } else {
        if (completion) {
            completion();
        }
    }
}

/// 隐藏Hud
+ (void)hideHudForApi:(GCApi *)api {
    [api.toast hide];
}


#pragma mark - Socket处理
/// 返回Socket是否已连接
+ (BOOL)isConnectedSocketForApi:(MWApi *)api {
    return GCSocketClient.defaultClient.isConnected;
}

/// 返回Socket是否已登录
+ (BOOL)isLoginSocketForApi:(MWApi *)api {
    return GCSocketClient.defaultClient.isLogin;
}

/// 为api添加Socket连接成功的通知
+ (void)api:(MWApi *)api addSocketConnectedNotificationWithSelector:(SEL)selector {
    [NSNotificationCenter.defaultCenter addObserver:api selector:selector name:GCNotification_SocketDidConnected object:nil];
}

/// 为api添加Socket登录成功的通知
+ (void)api:(MWApi *)api addSocketLoginNotificationWithSelector:(SEL)selector {
    [NSNotificationCenter.defaultCenter addObserver:api selector:selector name:GCNotification_SocketLoggedIn object:nil];
}

/// 为api添加Socket回调的通知
+ (void)api:(GCApi *)api addSocketResponseNotificationWithReq:(MWRequestModel *)req selector:(SEL)selector {
    api.seq = GCSocketClient.makeSeq;
    [NSNotificationCenter.defaultCenter addObserver:api selector:selector name:[NSString stringWithFormat:@"GCNotification_ReceivedSocketResponse_%@_%@", @(api.op), @(api.seq)] object:nil];
}

/// api移除Socket回调的通知
+ (void)removeSocketResponseNotificationWithApi:(GCApi *)api req:(MWRequestModel *)req {
    [NSNotificationCenter.defaultCenter removeObserver:api name:[NSString  stringWithFormat:@"GCNotification_ReceivedSocketResponse_%@_%@", @(api.op), @(api.seq)] object:nil];
}

/// 每次发起请求，如果检测到Socket未连接且网络正常的情况，api会尝试重新连接Socket
+ (void)connectSocketForApi:(MWApi *)api {
    [GCSocketClient.defaultClient connect];
}

/// 发起socket请求
+ (void)api:(GCApi *)api socketRequestWithReq:(id)req {
    GCLog(@"发起请求：\n op = %ld【%@】，seq = %ld \n %@ ", api.op, [QX9_GCDisplayEnum_MY7 displayOption:api.op], api.seq, api.parameters);
    [GCSocketClient.defaultClient sendRequest:api.parameters op:api.op seq:api.seq];
}

/// 处理Socket请求的响应
+ (MWResponseModel *)api:(GCApi *)api receivedSocketResponse:(NSNotification *)notification {
    MWResponseModel *model = notification.object;
    if (model.code == GCResponseCodeNeedsLogin) {
        // 登录失效的情况已经在SocketProxy进行统一的Alert弹窗处理了
        // 为了避免api再进行toast提示，这里需要进行toast忽略，直接设置msg为空即可
        model.msg = nil;
    }
    return notification.object;
}

/// 下载完成，对文件进行处理（如格式转码）
+ (void)convertFormatForDownloadFile:(NSString *)url group:(NSString *)group fromPath:(NSURL *)fromPath toPath:(NSURL *)toPath {

    // 语音下载，做一次转码
    if ([group isEqualToString:MWAudioPlayer.downloadGroup]) {
        NSString *toFilePath = toPath.path;
        NSString *converPath = [NSString stringWithFormat:@"%@.%@", fromPath.path.stringByDeletingPathExtension, toFilePath.pathExtension];
        NSURL *converUrl = [NSURL fileURLWithPath:converPath];
        NSError *error;
        if(![NSFileManager.defaultManager fileExistsAtPath:converPath]) {
            [NSFileManager.defaultManager moveItemAtURL:fromPath toURL:converUrl error:&error];
        }
        if (![MWVoiceConverter DecodeAmrToWav:converPath wavSavePath:toFilePath sampleRateType:Sample_Rate_8000]) {
            [NSFileManager.defaultManager moveItemAtURL:converUrl toURL:toPath error:&error];
        }
    }
}


#pragma mark - 下载代理
/*!
 * @brief 下载失败回调
 *
 * @discussion
 * 如果下载失败，可在这里拦截查询数据是否违规，并将数据加入黑名单
 * group不负责违规查询，需要开发者自己调用接口查询
 * 如果属于违规状态，则可调用shouldBlockFailed(true);
 * 如果不加入黑名单，则调用shouldBlockFailed(false);
 */
+ (void)downloadGroup:(NSString *)group fileLoadFailed:(NSString *)url error:(NSError *)error shouldBlockFile:(void (^)(BOOL block))shouldBlockFile {
    
    // 网络不可达，则不加入黑名单
    if (!GoChat.isNetWorkReachable) {
        shouldBlockFile(NO);
        return;
    }
    
    // 音频下载
    if ([group isEqualToString:MWAudioPlayer.downloadGroup]) {
        // 调用接口查询url是否存在，
        if (url && error.code == 404) {
            // 不存在（代表违规）则加入黑名单
            shouldBlockFile(YES);
        } else {
            // 存在，则不处理
            shouldBlockFile(NO);
        }
    }
    
    // 视频下载
    else if ([group isEqualToString:@"video"]) {
        // 调用接口查询url是否存在，
        if (url && error.code == 404) {
            // 不存在（代表违规）则加入黑名单
            shouldBlockFile(YES);
        } else {
            // 存在，则不处理
            shouldBlockFile(NO);
        }
    }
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
