//
//  GCResendService.m
//  GCPublic
//
//  Created by alfie on 2022/2/17.
//

#import "GCResendService.h"
#import "GCDatabase.h"
#import <GCPublic/GCDataSource.h>
#import "MWCache+MemoryAndDisk.h"
#import "GCUrlConfigModel.h"
#import <GCPublic/FUManager.h>
#import <GCPublic/QX9_GCPlistInfo_MY7.h>
#import <GCPublic/HttpUtil.h>
@interface GCMarkMsgModel : NSObject

/** 类型 */
@property (nonatomic, assign) GCConversationType   type;

/** 会话Id */
@property (nonatomic, assign) int64_t              conversationId;

/** 消息Id集合 */
@property (nonatomic, strong) NSMutableArray <NSNumber *> *msgs;

@end


@implementation GCMarkMsgModel

- (NSMutableArray <NSNumber *> *)msgs {
    if (!_msgs) {
        _msgs = NSMutableArray.array;
    }
    return _msgs;
}

@end


@interface GCResendService ()

@property (nonatomic ,assign)NSInteger retryCount;

@end

@implementation GCResendService

#pragma mark - 构造
- (instancetype)init {
    if (self = [super init]) {
        _retryCount = 0;
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(applicationWillEnterForegroundNotification) name:UIApplicationWillEnterForegroundNotification object:nil];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didFinishedFetchOfflineMsgs) name:GCNotification_FinishedFetchOfflineMsgs object:nil];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(netStatusDidChange) name:GCNotification_NetStatusDidChange object:nil];
        
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(loginAct) name:GCNotification_Login object:nil];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(loginAct) name:GCNotification_SocketLoggedIn object:nil];
        
        
    }
    return self;
}

- (void)loginAct{
    [self getFUKey];
}

- (void)getFUKey{
    [[[[[GCApi.new makeReqOp:720]makeParameters:@{@"appID":@(kAppId),@"os":@2}] makeSuccessHandler:^(MWResponseModel *response) {
        
        NSString *contnet = [NSString stringWithFormat:@"%@",response.data[@"content"]];
        NSLog(@"美颜参数：%@",contnet);
        [[FUManager shareManager]setConfigData:contnet];
    }]makeFailureHandler:^(MWResponseModel *response) {
        NSLog(@"美颜参数：%@",response.error.description);
        [[FUManager shareManager]setConfigData:@""];
    }]SOCKET];
}



#pragma mark - 请求域名配置，如果请求失败，会自动尝试重新请求

- (void)getBaseConfig:(void(^)(BOOL isS))block{

    [[HttpUtil sharedHttp] getAppBaseConfigWith:^(BOOL isS) {
        block(isS);
    }];
    
}


- (void)getUrlConfig {
#if DEBUG
    return;
#endif
    [self getUrlConfigWithBadUrl:nil];
}

- (void)getUrlConfigWithBadUrl:(NSString *)badUrl {
    
    if (GoChat.isNetWorkUnreachable) {
        MWLog(@"-------------------------- 配置接口忽略请求，网络未连接:%@ --------------------------", badUrl);
        return;
    }
    if (MWCache.urlConfig.isUpdateSuccess) {
        MWLog(@"-------------------------- 配置接口忽略请求，已请求成功:%@ --------------------------", badUrl);
        return;
    }
#ifdef DEBUG
    MWLog(@"-------------------------- 配置接口忽略请求,因为是测试环境 --------------------------");
    return;
#else
    
#endif
    NSString *url = [GCUrlConfigModel getConfigUrlWithBadUrl:badUrl];
    MWLog(@"--------------------------获取到请求域名:%@--------------------------",url);
    
    [[[[[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
        GCUrlConfigModel *model = response.data;
        model.isUpdateSuccess = YES;
        MWCache.urlConfig = model;
        MWLog(@"-------------------------- 配置接口请求成功:%@ --------------------------", url);
    }] makeFailureHandler:^(MWResponseModel *response) {
        
        if (GoChat.isNetWorkUnreachable) return;
        MWLog(@"-------------------------- 配置接口请求失败，5秒后切换重试:%@ --------------------------", url);
        // 如果请求域名失败，在网络正常的情况下，每5秒去重试一次
        if(self.retryCount <= 3){
            self.retryCount += 1;
            // 如果请求域名失败，在网络正常的情况下，每5秒去重试一次
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [self getUrlConfigWithBadUrl:url];
            });
        }
        
    }] makeDataClass:GCUrlConfigModel.class] makeBaseUrl:url] getUrlConfig];
}


#pragma mark - 自动查找，将所有需要标记已读的消息置为已读

- (void)markMsgsAsReadIfNeeded {
    
    if (!GCModuleService.isSocketLoggedIn) return;
    
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        // 获取所有需要标记已读的消息，按会话Id排序
        NSArray *markMsgs = GCDatabase.getAllNeedsMarkReadMsgs;
        // 保存结果的数组
        NSMutableArray *result = NSMutableArray.array;
        // 标记当前的Model
        GCMarkMsgModel *model;
        for (GCMessage *msg in markMsgs) {
            if (msg.conversationId <= 0 || msg.conversationType != GCConversationTypeChat) {
                //过滤小助手、非单聊
                continue;
            }
            if (msg.conversationId != model.conversationId || msg.conversationType != model.type) {
                // 不同会话，构造一个新的Model再添加
                model = GCMarkMsgModel.new;
                model.conversationId = msg.conversationId;
                model.type = msg.conversationType;
                [result addObject:model];
            }
            [model.msgs addObject:@(msg.msgId)];
        }
        
        for (GCMarkMsgModel *item in result) {
            [GCApi.new markMsgAsReadWithConversationId:item.conversationId type:item.type msgIds:item.msgs];
        }
    });
}


#pragma mark - 重新发送消息
- (void)resendMsgsIfNeeded {
    if (!GCModuleService.isSocketLoggedIn) return;
    
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        // 获取所有需要重新发送的消息，按时间升序排序
        NSArray *resendMsgs = GCDatabase.getAllNeedResendMsgs;
        for (GCMessage *msg in resendMsgs) {///发送失败可能弹多个弹窗 、toast
            [GCApi.new sendMessage:msg progress:nil completion:nil];
        }
    });
}


#pragma mark - 通知
/// 网络状态变化通知
- (void)netStatusDidChange {
    [self getUrlConfig];
}

/// 进入前台，重新发送
- (void)applicationWillEnterForegroundNotification {
    [self markMsgsAsReadIfNeeded];
    [self resendMsgsIfNeeded];
}

/// 拉完离线重新发送
- (void)didFinishedFetchOfflineMsgs {
    [self markMsgsAsReadIfNeeded];
    [self resendMsgsIfNeeded];
}

@end
