//
//  GCSocketClient.m
//  GCPublic
//
//  Created by alfie on 2022/1/17.
//


#import "GCSocketClient.h"
#import <GCSocket/GCSocketIO.h>
#import <GCPublic/GCPublic.h>
#import <MWApi/MWResponseModel.h>
#import <YYModel/YYModel.h>
#import "GCMessage.h"
#import "GCOssModel.h"
#import "GCUrlConfigModel.h"
#import "QX9_GCDisplayEnum_MY7.h"
#import "MWCache+MemoryAndDisk.h"
#import "MWCache+Memory.h"
#import "MWCache+Disk.h"
#import "QX9_GCDevice_MY7.h"
#import "AFTimer.h"
#import "GCApplicationProxy.h"
#import <GCPublic/GCDatabase.h>
#import <GCPublic/GCDataSource.h>
#import "GCGiftModel.h"
#import "GCShitiGiftReceiveTostViewQueueManager.h"

@interface GCSocketClient () <GCSocketIODelegate>


/** socket通信 */
@property (nonatomic, strong) GCSocketIO            *socketIO;
@property (nonatomic, strong)AFTimer *timer;
@property (nonatomic, strong)AFTimer *touchTimer;

@property (nonatomic, strong) NSMutableArray<GCMessage *> *receivedMsg;

@end




@implementation GCSocketClient




#pragma mark - Getter
+ (instancetype)defaultClient {
    static GCSocketClient *client;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        client = [GCSocketClient new];
        client.receivedMsg = [NSMutableArray array];
    });
    return client;
}


- (GCSocketIO *)socketIO {
    if (!_socketIO) {
        _socketIO = [GCSocketIO new];
        _socketIO.delegate = self;
        _socketIO.source = @"appstore";
//        _socketIO.version = SocketVersion;
        _socketIO.version = [[NSString gc_innerVersion] intValue];
    }
    return _socketIO;
}


/// 是否已连接
- (BOOL)isConnected {
    return self.socketIO.connectionState >= GCConnectionStateConnected;
}


/// 是否已登录
- (BOOL)isLogin {
    return self.socketIO.connectionState == GCConnectionStateLoggedIn;
}


/// 构造seq
+ (NSUInteger)makeSeq {
    return [GCSocketIO makeSeq];
}




#pragma mark - 连接
/// 返回连接地址，如果badUrl不为空，则切换下一个Url继续连接
- (NSString *)connectUrlForSocketIO:(GCSocketIO *)socketIO badUrl:(NSString *)badUrl {

    NSString *url = [MWCache.urlConfig getSocketUrlWithBadUrl:badUrl];
    
    return url;
}


/// 连接
- (void)connect {
    [self.socketIO connect];
}


/// 断开连接
- (void)disconnect {
    if (self.socketIO.connectionState >= GCConnectionStateConnected) {
        [self onSocketDisconnected];
    }
    [self.socketIO disconnect:NO switchUrl:NO];
}


/// 断开与服务器的连接
- (void)disconnect:(BOOL)reConnect switchUrl:(BOOL)switchUrl {
    if (self.socketIO.connectionState >= GCConnectionStateConnected) {
        [self onSocketDisconnected];
    }
    [self.socketIO disconnect:reConnect switchUrl:switchUrl];
}


/// 清空Token
- (void)logout {
    [self.socketIO logout];
}


/// token认证登录
- (void)loginByToken:(int64_t)token {
    NSDictionary *data = @{
        @"param" : @{
            @"deviceInfo" : QX9_GCDevice_MY7.deviceInfo,
            @"reconnect" : [NSNumber numberWithBool:MWCache.isReconnect],
        }
    };
    [self.socketIO loginByToken:token data:data seq:GCSocketClient.makeSeq];
}




#pragma mark - <GCSocketIODelegate>
/// 连接状态变化
- (void)socketIO:(GCSocketIO *)socketIO connectionState:(GCConnectionState)oldState didChangeState:(GCConnectionState)newState {

    // 状态变化回调出去
    if ([self.delegate respondsToSelector:@selector(connectionStateDidChange:)]) {
        if (NSThread.isMainThread) {
            [self.delegate connectionStateDidChange:newState];
        } else {
            dispatch_sync(dispatch_get_main_queue(), ^{
                [self.delegate connectionStateDidChange:newState];
            });
        }
    }

    switch (newState) {

        case GCConnectionStateConnected: {
            // 连接成功，进行登录认证
            if (newState == GCConnectionStateConnected) {
                NSNumber *authKey = MWCache.authKey;
                GCLog(@"-------------------------- AuthKey:%@ --------------------------", authKey);
                if (MWCache.authKey) {
                    [GCSocketClient.defaultClient loginByToken:authKey.longLongValue];
                }
                // 开始发送心跳


            }
        }
            break;


        case GCConnectionStateDisconnected: {
            if (oldState < GCConnectionStateConnected) break;
            [self onSocketDisconnected];
            [self.timer invalidate];
            [self.touchTimer invalidate];
        }
            break;

        case GCConnectionStateLoggedIn: {
            if (oldState != GCConnectionStateLoggedIn) {
                // 记录上线时间
                MWCache.onlineTime = ServerTimestamp;
            }

            [self.timer fire];
            [self.touchTimer fire];
        }
            break;


        default:
            break;
    }
}


/// 网络状态变化
- (void)socketIO:(GCSocketIO *)socketIO reachabilityStatusChange:(AFNetworkReachabilityStatus)status {
    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_NetStatusDidChange object:@(status)];
}


/// 断开连接的处理
- (void)onSocketDisconnected {
    // 断开连接，更新离线时间
    int64_t serverTimestamp = ServerTimestamp;
    if (MWCache.ossConfig.isUpdateSuccess) {
        if (MWCache.offlineTime < serverTimestamp) {
            MWCache.offlineTime = serverTimestamp;
        }
    }
    // 统计在线时长
    int64_t onlineTime = MWCache.onlineTime;
    if (onlineTime > 0 && serverTimestamp > onlineTime) {
        BOOL isToday = [NSDate isToday:onlineTime];
        if (isToday) {
            MWCache.todayOnlineDuration += (serverTimestamp - onlineTime);
        } else {
            // 如果上次在线不是今天，则清空时长统计，重新开始统计
            // 获取零点时间戳，统计时长
            int64_t zeroTime = [NSDate zeroHourTimestampFromTime:serverTimestamp];
            if (serverTimestamp > zeroTime) {
                MWCache.todayOnlineDuration = (serverTimestamp - zeroTime);
            } else {
                MWCache.todayOnlineDuration = 0;
            }
        }
    }
    MWCache.onlineTime = 0;
}




#pragma mark - 发起Socket请求
- (void)sendRequest:(NSDictionary *)param op:(GCReqOp)op seq:(NSUInteger)seq {
    NSMutableDictionary *payload = NSMutableDictionary.new;
    if (param) payload[@"param"] = param;
    [self.socketIO sendData:payload option:op seq:seq];
}




#pragma mark - ☀️☀️☀️收到Socket数据，进行OP事件分发 <GCSocketIODelegate>
- (void)socketIO:(GCSocketIO *)socketIO didReceivedDataWithHeader:(NSDictionary *)header body:(NSString *)body {
    NSNumber *option = [header valueForKey:@"op"];
    NSNumber *seq = [header valueForKey:@"seq"];
    GCReqOp op = option.integerValue;
    
    //消息去重
    GCMessage *msg = [GCMessage messageFromServiceData:body];
    for (GCMessage *mmm in self.receivedMsg) {
        if (msg.msgId == mmm.msgId) {
            return;
        }
    }
    if (msg != nil) {
        [self.receivedMsg addObject:msg];
    }
    
    switch (op) {
            /// 收到消息，根据消息类型，包装成代理方法，交付给外部代理处理
        case GCReqOp_ReceivedMsg: {
            if (!body) {
                GCLog(@"-------------------------- Socket收到异常的空消息：header：%@ \n body:%@ --------------------------", header, body);
                return;
            } else {
                
                
                //
                if (msg.msgType == GCMessageType_RtcAudio ||msg.msgType == GCMessageType_RtcVideo) {
                    NSLog(@"type3");
                    GCRtcMessageContent *model = msg.content;
                    //type=3
                    if (model.event == GCRtcEventJoinedRoom) {
                        MWSafePerformOnMainThead(^{
                            [[NSNotificationCenter defaultCenter] postNotificationName:GCNotification_Type3 object:model];
                        });
                    }
                }
                
                if (msg.msgType == GCMessageType_Gift && (!msg.isSender)) {
                    GCGiftMessageContent *cc = msg.content;
                    if (((GCGiftModel *)cc.giftModel).type == GCGiftTypeShiti){
                        NSMutableArray *existingDataArray = [Glob_ShititostDic valueForKey:[NSString stringWithFormat:@"%lld",msg.sender.userId]];
                        
                        // 先将现有的数据转换为 GCGiftModel 数组（兼容旧格式和新格式）
                        NSMutableArray<GCGiftModel *> *modelArray = [NSMutableArray array];
                        if (existingDataArray && existingDataArray.count > 0) {
                            for (id item in existingDataArray) {
                                if ([item isKindOfClass:[NSData class]]) {
                                    // 新格式：NSData 数组，需要反序列化
                                    @try {
                                        GCGiftModel *model = [NSKeyedUnarchiver unarchiveObjectWithData:(NSData *)item];
                                        if (model && [model isKindOfClass:[GCGiftModel class]]) {
                                            [modelArray addObject:model];
                                        }
                                    } @catch (NSException *exception) {
                                        NSLog(@"反序列化 GCGiftModel 失败: %@", exception);
                                    }
                                } else if ([item isKindOfClass:[GCGiftModel class]]) {
                                    // 旧格式：直接是 GCGiftModel 对象
                                    [modelArray addObject:(GCGiftModel *)item];
                                }
                            }
                        }
                        
                        // 添加新的 model
                        [modelArray addObject:cc.giftModel];
                        
                        // 将 GCGiftModel 数组转换为 NSData 数组，以便存储到 NSUserDefaults
                        NSMutableArray *dataArray = [NSMutableArray array];
                        for (GCGiftModel *model in modelArray) {
                            model.greeting = cc.greeting;
                            NSData *modelData = [NSKeyedArchiver archivedDataWithRootObject:model requiringSecureCoding:NO error:nil];
                            if (modelData) {
                                [dataArray addObject:modelData];
                            }
                        }
                        
                        [Glob_ShititostDic setValue:dataArray forKey:[NSString stringWithFormat:@"%lld",msg.sender.userId]];
                        [[NSUserDefaults standardUserDefaults] setObject:Glob_ShititostDic forKey:@"Glob_ShititostDic_Key"];
                        [[NSUserDefaults standardUserDefaults] synchronize];
                    }
                }
                GCLog(@"-------------------------- Socket收到消息【%@】：header：%@ \n body:%@ --------------------------", [QX9_GCDisplayEnum_MY7 displayMsgType:msg.msgType], header, body);
                MWSafePerformOnMainThead(^{
                    
                    [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
                    }]send20MessageReceipt:msg.fromId msgId:msg.msgId msgids:@[]];
                    
                    [self.delegate didReceivedMessage:msg isOffline:NO];

                });
            }
        }
            break;

        case GCReqOp_ReceivedMsgArr: {
            NSArray *bodyArr = (NSArray *)body;
            NSMutableArray *items = [NSMutableArray array];
            for (id bodyStr in bodyArr) {
                if (!bodyStr) {
                    GCLog(@"-------------------------- Socket收到异常的空消息：header：%@ \n body:%@ --------------------------", header, body);
                    return;
                } else {
                    GCMessage *msg = [GCMessage messageFromServiceData:bodyStr];
                    //                    printf("%s\n", [[NSString stringWithFormat:@"-------------------------- Socket收到消息【%@】：header：%@ \n body:%@ --------------------------", [GCDisplayEnum displayMsgType:msg.msgType], header, body] UTF8String]);
                    GCLog(@"-------------------------- Socket收到消息【%@】：header：%@ \n body:%@ --------------------------", [QX9_GCDisplayEnum_MY7 displayMsgType:msg.msgType], header, bodyStr);
                    

                    if (msg.sysId>0) {
                        [items addObject:@(msg.sysId)];
                    }else{
                        [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
                        }]send20MessageReceipt:msg.fromId msgId:msg.msgId msgids:@[]];
                    }
                    MWSafePerformOnMainThead(^{
                        [self.delegate didReceivedMessage:msg isOffline:NO];
                    });
                }
            }
            
            [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
            }]send20MessageReceipt:0 msgId:0 msgids:items];
            
        }
            break;

        case GCReqOp_FamilySystemMsg: {
            GCLog(@"-------------------------- 收到家族系统通知：header：%@ \n body:%@ --------------------------", header, body);
            GCMessage *msg = [GCMessage messageFromServiceData:body];
            MWSafePerformOnMainThead(^{
                [self.delegate didReceivedGroupMessage:msg isOffline:NO];
            });
        }
            break;
            /// 收到系统消息
        case GCReqOp_SystemMsg: {
            GCLog(@"-------------------------- 收到系统通知：header：%@ \n body:%@ --------------------------", header, body);
            GCMessage *msg = [GCMessage messageFromServiceData:body];
            MWSafePerformOnMainThead(^{
                [self.delegate didReceivedSystemMessage:msg isOffline:NO];
            });
        }
            break;


            /// Socket心跳回执
        case GCSocketOp_HeartBeat: {
            GCLog(@"-------------------------- 收到Socket心跳回执：header：%@ \n body:%@ --------------------------", header, body);
        }
            break;


            /// 异地登录
        case GCReqOp_LoginByOther: {
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_Logout object:nil];
            GCLog(@"-------------------------- 收到异地登录通知：header：%@ \n body:%@ --------------------------", header, body);
            if ([self.delegate respondsToSelector:@selector(didReceivedOtherLoginResponse:)]) {
                MWSafePerformOnMainThead(^{
                    [self.delegate didReceivedOtherLoginResponse:[NSDictionary dictionaryWithJson:body deleteSpecialChar:NO]];
                });
            }
        }
            break;
        case GCReqOp_LoginByOther99999: {
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_Logout object:nil];
            GCLog(@"-------------------------- 收到异地登录通知：header：%@ \n body:%@ --------------------------", header, body);
            if ([self.delegate respondsToSelector:@selector(didReceivedOtherLoginResponse:)]) {
                MWSafePerformOnMainThead(^{
                    [self.delegate didReceivedOtherLoginResponse:[NSDictionary dictionaryWithJson:body deleteSpecialChar:NO]];
                });
            }
        }
            break;
            /// 异地登录
        case GCReqOp_SystemOnlineMessage: {
            GCLog(@"-------------------------- 收到系统在线通告消息：header：%@ \n body:%@ --------------------------", header, body);
            GCMessage *msg = [GCMessage onlineSystemMessageFromServiceData:body];
            MWSafePerformOnMainThead(^{
                GCSystemOnlineNoticeMessageContent *msgContent = msg.content;
                [MWAlerter alertOnlineSystemViewWithTitle:@"在线公告" msg:msgContent.content duration:msgContent.stay_duration];
            });
        }
            break;

            /// 聊天滚动消息
        case GCReqOp_RollChat: {
            GCLog(@"-------------------------- 收到聊天滚动消息：header：%@ \n body:%@ --------------------------", header, body);
            GCMessage *msg = [GCMessage rollChatMessageServiceData:body];
            MWSafePerformOnMainThead(^{
                if(msg.content){
                    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_RollChatSuccess object:msg.content];
                }
            });
        }
            break;

            // 微信支付宝支付成功通知
        case GCReqOp_NativePaySuccess:{
            GCLog(@"-------------------------- 收到支付成功通知消息：header：%@ \n body:%@ --------------------------", header, body);
            GCMessage *msg = [GCMessage nativePaySuccessMessageServiceData:body];
            MWSafePerformOnMainThead(^{
                [self.delegate didReceivedNativePaySuccess:msg];
            });
        }
            break;
            
        case GCReqOp_NotifyRealDuration:{
            GCLog(@"-------------------------- 收到通用指令消息：header：%@ \n body:%@ --------------------------", header, body);
            GCMessage *msg = [GCMessage rtcCallTimeMessageData:body];
            MWSafePerformOnMainThead(^{
                [self.delegate didReceivedRtcTimeMessage:msg];
            });
            
        }
            break;
            
        case GCReqOp_NotifyCallPunishment:{
//            content = "{\"channel\":\"574f54ba-9dc5-4ce9-93ba-ccc53803f12d\", \"point\":\"1\", \"intimacy\":2}";
//            conversationType = 1;
//            msgId = 1742812235274;
//            msgType = 1000;
//            sendTime = 1742812235274;
//            to = 102021;
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                NSDictionary *dic = [NSDictionary dictionaryWithJson:body deleteSpecialChar:NO];
                GCMessagePunishmentContent *punishModel = [GCMessagePunishmentContent yy_modelWithJSON:dic[@"content"]];
                GCMessage *mmm = [GCDatabase getMessageWithChannel:punishModel.channel];
                ((GCRtcMessageContent *)mmm.content).point = punishModel.point;
                ((GCRtcMessageContent *)mmm.content).intimacy = punishModel.intimacy;
//                ((GCRtcMessageContent *)mmm.content).point = @"9999999";
//                ((GCRtcMessageContent *)mmm.content).intimacy = @"9999999";
                ((GCRtcMessageContent *)mmm.content).attributeText = [((GCRtcMessageContent *)mmm.content) makeAttribute];
//                [GCDatabase updateMessage:mmm];
                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_MessageContentDidChange object:mmm.content];
                
                GCLog(@"-------------------------- 收积分校准消息：header：%@ \n body:%@ --------------------------", header, body);
                
            });
           
        }
            break;

        case GCReqOp_SendMsg:{
            NSDictionary *dic = [NSDictionary dictionaryWithJson:body deleteSpecialChar:NO];
            GCMessage *msg = GCMessage.new;
            if (dic && [dic isKindOfClass:NSDictionary.class] && [dic[@"data"] isKindOfClass:NSDictionary.class]) {
                msg = [GCMessage messageFromServiceData:dic[@"data"][@"msg"]];
            }
            if (msg.msgType == GCMessageType_Image_fen) {
                
                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_MessageDidChange object:msg];
            }
            
            GCLog(@"-------------------------- Socket收到请求回执：【%@】\n header：%@ \n body:%@ --------------------------", [QX9_GCDisplayEnum_MY7 displayOption:op], header, body);
            MWSafePerformOnMainThead(^{
                [self didReceivedResponse:[MWResponseModel yy_modelWithJSON:body] option:option seq:seq];
            });
           
        }
            break;;
            /// 请求回执，交付给GCApi处理
        default: {
            GCLog(@"-------------------------- Socket收到请求回执：【%@】\n header：%@ \n body:%@ --------------------------", [QX9_GCDisplayEnum_MY7 displayOption:op], header, body);
            MWSafePerformOnMainThead(^{
                [self didReceivedResponse:[MWResponseModel yy_modelWithJSON:body] option:option seq:seq];
            });
        }
            break;
    }
}




#pragma mark - 🌺🌺🌺 OP分发：收到请求回执，交付给GCApi处理
- (void)didReceivedResponse:(MWResponseModel *)model option:(NSNumber *)option seq:(NSNumber *)seq {
#warning !!!!! bugly 报错 --- [__NSPlaceholderDictionary initWithObjects:forKeys:count:]: attempt to insert nil object from objects[0]"
    GCReqOp op = option.integerValue;
    switch (op) {
            // 登录回执
        case GCReqOp_LoginByToken:
        case GCReqOp_LoginAndRegister: {
            if (model.code == GCResponseCodeSuccess) {
                // 登录成功，保存authKey，用于token认证登录
                GCLog(@"login authkey:%@",model.data);
                NSNumber *authKey = [model.data valueForKey:@"authKey"];
                if (authKey) MWCache.authKey = authKey;
                int64_t offlineTime = [[model.data valueForKey:@"offlineTime"] longLongValue];
                if (MWCache.offlineTime < offlineTime) {
                    MWCache.offlineTime = offlineTime;
                }
                MWCache.lastLoginDeviceId = [model.data valueForKeyPath:@"deviceInfo.idfa"];
                if (!MWCache.user) {
                    MWCache.user = [GCUserModel yy_modelWithJSON:[model.data valueForKey:@"user"]];
                }
                [GCModuleService trackerLogin];
                [GCModuleService bindBugReportUserId];
                self.socketIO.connectionState = GCConnectionStateLoggedIn;
                // 登录完再去调用一次Token认证（服务端需要推爱神)
                if (op == GCReqOp_LoginAndRegister && authKey) {
                    [self loginByToken:authKey.longLongValue];
                }
            }
        }
            break;


            // 其他事件回执
        default:
            break;
    }
    // 需要重新登录
    if (model.code == GCResponseCodeNeedsLogin) {
        [GCModuleService bugReportWithName:@"登录失效" reason:option.stringValue userInfo:@{@"authKey":MWCache.authKey ? MWCache.authKey:@"" ,@"isLogin":@(self.isLogin),@"respModel":model.yy_modelToJSONString}];
        if ([self.delegate respondsToSelector:@selector(didReceivedNeedsLoginResponse)]) {
            [self.delegate didReceivedNeedsLoginResponse];
        }
    }
    // 交付给GCApi处理
    [NSNotificationCenter.defaultCenter postNotificationName:[NSString stringWithFormat:@"GCNotification_ReceivedSocketResponse_%@_%@", option, seq] object:model];
}




#pragma mark - 心跳处理




- (AFTimer *)timer {
    if (!_timer) {
        _timer = [AFTimer GCDTimerWithInterval:8 target:self selector:@selector(sendHeartBeatTask) userInfo:nil repeats:YES queue:dispatch_get_global_queue( DISPATCH_QUEUE_PRIORITY_DEFAULT, 0)];
    }
    return _timer;
}




- (AFTimer *)touchTimer
{
    if (!_touchTimer) {
        _touchTimer = [AFTimer GCDTimerWithInterval:6 target:self selector:@selector(sendTouchScreenTask) userInfo:nil repeats:YES queue:dispatch_get_global_queue( DISPATCH_QUEUE_PRIORITY_DEFAULT, 0)];
    }
    return _touchTimer;
}




- (void)sendHeartBeatTask
{
    GCLog(@"开始发送心跳");
    if(MWCache.user){
        [self sendRequest:nil op:GCReqOp_HeartBeat seq:GCSocketClient.makeSeq];
    }

}




// 女性用户根据是否触摸屏幕，来判断是否在线
- (void)sendTouchScreenOp
{
    if(MWCache.user){
        [self sendRequest:nil op:GCReqOp_TouchPage seq:GCSocketClient.makeSeq];
    }

}




- (void)sendTouchScreenTask
{
   // if(MWCache.user.isMale) return;
    //清空在线状态

    MWSafePerformOnMainThead(^{
        if(GCApplicationProxy.applicationProxy.hasTouchScreen){
            GCLog(@"触摸 屏幕开始发送心跳");
            GCApplicationProxy.applicationProxy.hasTouchScreen = NO;
            [self sendTouchScreenOp];

        }
    });

}


@end
