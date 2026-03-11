//
//  GCOfflineService.m
//  GCPublic
//
//  Created by alfie on 2022/2/8.
//

#import "GCOfflineService.h"
#import "GCPublic.h"
#import "GCDataSource.h"
#import "GCApi+Login.h"
#import "GCApi+Public.h"
#import "GCDatabase.h"
#import "GCModuleService.h"
#import "GCSocketProxy.h"
#import "QX9_GCRtcCallTimeInfo_MY7.h"

@interface GCOfflineService ()

/** 是否需要重新拉取离线会话 */
@property (nonatomic, assign) BOOL needsRefetchConversations;

/** 是否需要重新拉取离线消息 */
@property (nonatomic, assign) BOOL needsRefetchMsgs;

/** 保存正在拉取中的离线会话列表 */
@property (nonatomic, strong) NSMutableArray *fetchingConversations;

/** 保存外部手动触发拉取的会话（会优先拉取） */
@property (nonatomic, weak) GCConversation   *highPriorityConversation;

/** group */
@property (nonatomic, strong) dispatch_group_t     group;

/** 串行队列 */
@property (nonatomic, strong) dispatch_queue_t     queue;

/** 信号量控制 */
@property (nonatomic, strong) dispatch_semaphore_t semaphore;

@end


@implementation GCOfflineService

static void *GCOfflineServiceQueueKey = &GCOfflineServiceQueueKey;

- (instancetype)init {
    if (self = [super init]) {
        self.queue = dispatch_queue_create("com.gochat.offlineService", DISPATCH_QUEUE_SERIAL);
        dispatch_queue_set_specific(self.queue, GCOfflineServiceQueueKey, &GCOfflineServiceQueueKey, NULL);
        self.semaphore = dispatch_semaphore_create(3);
        self.group = dispatch_group_create();
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(refetchOffline) name:UIApplicationWillEnterForegroundNotification object:nil];
    }
    return self;
}


#pragma mark - 拉取离线会话
- (void)fetchOfflineConversations {

    return;
}

/// 分页拉取离线会话，服务端目前没做分页，不过先把逻辑写好，到时候打开注释就行
- (void)getOfflineConversationsWithResultArray:(NSMutableArray *)result timestamp:(int64_t)timestamp size:(int)size completion:(MWResponseBlock)completion {
    
    [[[GCApi.new makeCompletionQueue:dispatch_get_global_queue(0, 0)] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            NSArray *items = response.data[@"items"];
            for (NSDictionary *item in items) {
                GCConversation *conversation = [GCConversation conversationFromServiceData:item];
                conversation.fetchOfflineTime = timestamp;
                MWResponseModel *responseModel = [GCDatabase insertConversation:conversation];
                if (responseModel.code == GCResponseCodeDataBaseInsertFailedAlreadExist) {
                    GCConversation *localConversation = responseModel.data;
                    if (localConversation.fetchOfflineTime <= 0) {
                        localConversation.fetchOfflineTime = conversation.fetchOfflineTime;
                    }
                    conversation = localConversation;
                }
                [GCDatabase updateConversation:conversation];
                [result addObject:conversation];
                // 先不插入最新消息，等离线拉完再插入，这样不会有顺序问题
//                [GCDatabase insertMessage:conversation.latestMessage updateConversation:YES];
            }
            
            // 目前不做分页，所以直接结束请求循环
            completion(response);
            // 还有下一页，继续请求
//                        if (items.count > 0) {
//                            GCConversation *conversation = result.lastObject;
//                            [GCApi.new getOfflineConversationsWithResultArray:result timestamp:conversation.latestMessage.timestamp + 1 size:size completion:completion];
//                        } else {
//                            completion(response);
//                        }
        } else {
            completion(response);
        }
        
    }] getOfflineConversationsWithTimestamp:timestamp size:size];
}


#pragma mark - 拉取离线消息
/// 拉取完离线会话后，后台循环拉取每个离线会话的离线消息
- (void)fetchAllOfflineMsgs {
    
    self.needsRefetchMsgs = NO;
    dispatch_async(self.queue, ^{
        // 获取需要拉取离线的会话列表，包含最新的和之前拉取失败的会话，所以要从数据库获取
        NSMutableArray *offlineConversations = GCDatabase.getOfflineConversations.mutableCopy;
        // 添加系统通知的会话（存在MWCache）
        GCConversation *conversation = MWCache.systemConversation;
        if (!conversation) conversation = [GCConversation conversationWithId:0 type:(GCConversationTypeSystem)];
        if (conversation.fetchOfflineTime <= 0) {
            conversation.fetchOfflineTime = self.beginTimestampForFetchConversations;
        }
        [offlineConversations addObject:conversation];
        MWLog(@"-------------------------- 准备拉取会话离线消息：count = %ld --------------------------", offlineConversations.count);
        for (GCConversation *conversation in offlineConversations) {
            dispatch_group_enter(self.group);
            // 过滤不需要发起的情况
            int64_t timestamp = [self beginTimestampForFetchConversationOfflineMsgs:conversation];
            if (timestamp <= 0) {
                dispatch_group_leave(self.group);
                continue;
            }
            // 使用信号量控制并发数，Max：3
            dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
            // 设置会话为拉取中
            [self addFetchingConversation:conversation];
            // 开始循环分页拉取离线消息，一次30条
            MWLog(@"-------------------------- 开始拉取会话离线消息:%lld --------------------------", conversation.conversationId);
            [self fetchOfflineMessagesWithResultArray:NSMutableArray.array conversationId:conversation.conversationId conversationType:conversation.type timestamp:timestamp count:30 completion:^(MWResponseModel *response) {
                [self didFinishendFetchConversationOfflineMsgs:conversation response:response];
                dispatch_semaphore_signal(self.semaphore);
                dispatch_group_leave(self.group);
            }];
        }
        /// 全部拉取结束，修改状态
        dispatch_group_notify(self.group, dispatch_get_main_queue(), ^{
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_FinishedFetchOfflineMsgs object:nil];
            MWLog(@"-------------------------- 离线消息全部拉取结束 --------------------------");
        });
    });
}

/// 判断会话是否需要拉取离线消息，如果需要，会返回对应的起始时间
- (int64_t)beginTimestampForFetchConversationOfflineMsgs:(GCConversation *)conversation {
    if (!GCModuleService.isSocketLoggedIn) {
        MWLog(@"-------------------------- Socket未认证，过滤拉取会话离线：%lld --------------------------", conversation.conversationId);
        return 0;
    }
    if (conversation.conversationId == 0 && conversation.type != GCConversationTypeSystem) {
        MWLog(@"-------------------------- 过滤拉取无效会话离线：%lld --------------------------", conversation.conversationId);
        return 0;
    }
    // 会话不存在离线消息，不用拉取
    // 也可能是本地fetchOfflineTime未更新，等待会话列表拉取完毕后如果存在离线消息会优先拉取
    if (conversation.fetchOfflineTime <= 0) {
        MWLog(@"-------------------------- 过滤拉取会话离线 %lld，fetchOfflineTime = %lld -------------------------", conversation.conversationId, conversation.fetchOfflineTime);
        return 0;
    }
    // 会话已经在拉取中，过滤重复操作
    if ([self isFetchingConversation:conversation]) {
        MWLog(@"-------------------------- 过滤重复拉取会话离线消息，已经在拉取中：%lld --------------------------", conversation.conversationId);
        return 0;
    }
    // 判断拉取的起始时间
    int64_t timestamp = [self beginTimestampForFetchConversationMsgs:conversation];
    if (timestamp <= 0) {
        MWLog(@"-------------------------- 过滤拉取会话离线 %lld，beginTimestamp = %lld --------------------------", conversation.conversationId, timestamp);
    }
    return timestamp;
}

/// 拉取指定会话的离线消息，外部触发
- (void)fetchConversationOfflineMsgs:(GCConversation *)conversation {
    
    self.highPriorityConversation = conversation;
    int64_t timestamp = [self beginTimestampForFetchConversationOfflineMsgs:conversation];
    if (timestamp <= 0) return;
    // 存在请求失败的离线，直接触发全部拉取，当前的会话也会一起拉
    if (self.refetchOffline) return;
    dispatch_group_enter(self.group);
    // 外部触发的离线拉取优先级较高，不需要信号量来控制，直接发起请求
    dispatch_async(self.queue, ^{
        // 设置会话为拉取中
        [self addFetchingConversation:conversation];
        // 开始循环分页拉取离线消息，一次30条
        [self fetchOfflineMessagesWithResultArray:NSMutableArray.array conversationId:conversation.conversationId conversationType:conversation.type timestamp:timestamp count:30 completion:^(MWResponseModel *response) {
            [self didFinishendFetchConversationOfflineMsgs:conversation response:response];
            dispatch_group_leave(self.group);
        }];
    });
}

/// 拉取指定会话的离线消息，循环分页加载
- (void)fetchOfflineMessagesWithResultArray:(NSMutableArray *)result conversationId:(int64_t)conversationId conversationType:(GCConversationType)conversationType timestamp:(int64_t)timestamp count:(int)count completion:(MWResponseBlock)completion {
    [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
        
        if (response.isSuccess) {
            NSArray *items = response.data[@"items"];
            if (items.count) {
                GCMessage *lastMsg;
                for (NSDictionary *item in items) {
                    GCMessage *msg = [GCMessage messageFromServiceData:item];
                    // 服务端没返回会话类型，需要赋值一次
                    if (!msg.conversationType) msg.conversationType = conversationType;
                    // 收到离线消息的处理
                    if ([GCSocketProxy.shareProxy didReceivedMessage:msg isOffline:YES]) [result addObject:msg];
                    lastMsg = msg;
                    //拉消息也要回执
                    [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
                    }]send20MessageReceipt:msg.fromId msgId:msg.msgId msgids:@[]];
                }
                // 请求成功：还有下一页，继续请求，这里要对时间加1再去请求下一页，避免数据重复
                [self fetchOfflineMessagesWithResultArray:result conversationId:conversationId conversationType:conversationType timestamp:lastMsg.timestamp+1 count:count completion:completion];
            } else {
                // 请求成功：没有下一页，说明这个会话的离线消息都拉完了，结束请求
                response.data = result;
                completion(response);
            }
        } else {
            // 请求失败
            response.data = result;
            completion(response);
        }
        
    }] getHistoryMessagesWithConversationId:conversationId conversationType:conversationType timestamp:timestamp count:count];
}

/// 会话离线消息拉取结束
- (void)didFinishendFetchConversationOfflineMsgs:(GCConversation *)conversation response:(MWResponseModel *)response {

    NSArray *data = response.data;
    if (data.count) {
        // 有拉取到消息，更新离线时间
        if (response.isSuccess) {
            conversation.fetchOfflineTime = 0;
        } else {
            GCMessage *model = data.lastObject;
            conversation.fetchOfflineTime = model.timestamp;
        }
        // 非系统消息，更新会话
        if (conversation.type != GCConversationTypeSystem) {
            // 更新会话信息
            conversation.latestMessage = nil; // 设置为nil之后会重新从数据库获取最新消息
            if (conversation.timestamp < conversation.latestMessage.timestamp) {
                conversation.timestamp = conversation.latestMessage.timestamp;
            }
            // 更新未读数
            int64_t addNum = 0;
            for (GCMessage *msg in response.data) {
                if (msg.badge > 0) {
                    conversation.unreadMessagesCount += msg.badge;
                    if (msg.conversationType == GCConversationTypeChat) {
                        addNum += msg.badge;
                    } else if (msg.conversationType == GCConversationTypeGroupChat) {
                        // 如果家族未开启免打扰，则添加角标
                        GCFamilyModel *family = MWCache.user.family;
                        if (!family.notDisturb && msg.conversationId == family.familyId) addNum += msg.badge;
                    }
                }
            }
            GCLog(@"---badge add : %lld",addNum);
            [GCBadgeService addBadge:addNum];
            MWDS_Sync(conversation, fetchOfflineTime.latestMessage.timestamp.unreadMessagesCount);
        }
    }
    if (conversation.type == GCConversationTypeSystem) {
        MWLog(@"-------------------------- 离线通知消息拉取%@, count = %ld --------------------------", response.isSuccess ? @"成功" : @"失败", data.count);
        MWCache.systemConversation = conversation;
    } else {
        MWLog(@"-------------------------- 会话离线消息拉取%@, conversationId = %lld, count = %ld --------------------------", response.isSuccess ? @"成功" : @"失败", conversation.conversationId, data.count);
    }
    // 从拉取列表中移除
    [self removeFetchingConversation:conversation];
    // 通知外部会话更新
    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_FinishedFetchOfflineConversationMsgs object:response];
}


#pragma mark - 时间
/// 获取开始拉取离线会话列表的起始时间
- (int64_t)beginTimestampForFetchConversations {
    // 1、如果用户登录设备未切换过
    if (MWCache.lastLoginDeviceId == MWCache.deviceId) {
        // 1.1：如果之前离线会话未拉取完成，则从上次拉取的时间继续拉
        if (MWCache.lastFetchOfflineTime > 0) return MWCache.lastFetchOfflineTime;
        // 1.2：如果之前离线会话全部拉取完成，则从上次离线时间开始拉取
        return MWCache.offlineTime;
    }
    // 2、如果用户登录设备切换过，对比上次离线时间和上次拉取成功的时间，从大的开始拉
    return MAX(MWCache.offlineTime, MWCache.lastFetchOfflineTime);
}

/// 获取开始拉取会话离线消息的起始时间
- (int64_t)beginTimestampForFetchConversationMsgs:(GCConversation *)conversation {
    // 1、如果用户登录设备未切换过
    if (MWCache.lastLoginDeviceId == MWCache.deviceId) {
        // 1.1：如果之前离线未拉取完成，则从会话上次拉取的时间继续拉
        if (conversation.fetchOfflineTime > 0) return conversation.fetchOfflineTime;
        // 1.2：如果之前离线全部拉取完成，则从上次离线时间开始拉取
        return MWCache.offlineTime;
    }
    // 2、如果用户登录设备切换过，对比上次离线时间和上次拉取成功的时间，从大的开始拉
    return MAX(MWCache.offlineTime, conversation.fetchOfflineTime);
}


#pragma mark - 拉取中的会话列表
/// 获取会话是否正在拉取中
- (BOOL)isFetchingConversation:(GCConversation *)conversation {
    NSString *key = [NSString stringWithFormat:@"%ld_%lld", conversation.type, conversation.conversationId];
    __block BOOL isFetching = NO;
    dispatch_block_t block = ^{
        for (NSString *fetchingKey in self.fetchingConversations) {
            if ([key isEqualToString:fetchingKey]) {
                isFetching = YES;
            }
        }
    };
    NSThread.isMainThread ? block() : dispatch_sync(dispatch_get_main_queue(), block);
    return isFetching;
}

/// 添加会话到正在拉取中的列表
- (void)addFetchingConversation:(GCConversation *)conversation {
    dispatch_block_t block = ^{
        NSString *key = [NSString stringWithFormat:@"%ld_%lld", conversation.type, conversation.conversationId];
        for (NSString *fetchingKey in self.fetchingConversations) {
            if ([key isEqualToString:fetchingKey]) return ;
        }
        [self.fetchingConversations addObject:key];
    };
    NSThread.isMainThread ? block() : dispatch_sync(dispatch_get_main_queue(), block);
}

/// 将会话从拉取中的列表移除
- (void)removeFetchingConversation:(GCConversation *)conversation {
    NSString *key = [NSString stringWithFormat:@"%ld_%lld", conversation.type, conversation.conversationId];
    for (NSString *fetchingKey in self.fetchingConversations) {
        if ([key isEqualToString:fetchingKey]) {
            [self.fetchingConversations removeObject:fetchingKey];
            return;
        }
    }
}


#pragma mark - 重新拉取失败的离线
/// 触发时机：1、后台进前台；2、每次进入离线拉取失败的会话的聊天页面（调用 fetchConversationOfflineMsgs: 方法）
- (BOOL)refetchOffline {
    if (self.needsRefetchConversations) {
        // 重新拉取离线会话
        [self fetchOfflineConversations];
        return YES;
    } else if (self.needsRefetchMsgs) {
        if (!GCModuleService.isSocketLoggedIn) return NO;
        // 重新拉取失败的离线消息
        [self fetchAllOfflineMsgs];
        return YES;
    }
    return NO;
}

#pragma mark - 从服务端获取通话时间

- (void)fetchRtcCalltime
{
    
    
    if (MWCache.rtcMessageList.count <= 0) {
        return;
    }
    
    
    NSArray *rtcMessageList = MWCache.rtcMessageList;
   
    
    NSMutableArray *roomList = [NSMutableArray array];

    for (NSString *msgStr in rtcMessageList) {
        GCMessage * itemMessage = [GCMessage rtcMessageFromCache:msgStr];
        if (!itemMessage.content) {
            continue;
        }
        if (![itemMessage.content isKindOfClass:GCRtcMessageContent.class]) {
            continue;
        }
        GCRtcMessageContent *itemMessageContent = (GCRtcMessageContent*)itemMessage.content;
        if (itemMessageContent.roomId) {
            [roomList addObject:itemMessageContent.roomId];
        }
    }
    
    
    
    [[[GCApi.new makeDataClass:QX9_GCRtcCallTimeInfo_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
        
        if (!response.isSuccess) {
            return;
        }
        
        QX9_GCRtcCallTimeInfo_MY7 *info = (QX9_GCRtcCallTimeInfo_MY7 *)response.data;
        
        
        for (NSString *msgStr in rtcMessageList) {
            GCMessage * itemMessage = [GCMessage rtcMessageFromCache:msgStr];
            if (!itemMessage.content) {
                continue;
            }
            if (![itemMessage.content isKindOfClass:GCRtcMessageContent.class]) {
                continue;
            }
            GCRtcMessageContent *itemMessageContent = (GCRtcMessageContent*)itemMessage.content;
            
            int32_t duration = [self getCallTimeDuration:itemMessageContent.roomId timeInfo:info];
            
            if (duration >0) {
                itemMessageContent.serverTime = duration;
            }
            
            [GCDatabase updateMessage:itemMessage];
            
        }
        
        // 清空
        MWCache.rtcMessageList = nil;
        
    }]requestRoomCallTime:roomList];
}

- (int32_t)getCallTimeDuration:(NSString *)roomId timeInfo:(QX9_GCRtcCallTimeInfo_MY7 *)info
{
    QX9_GCRtcCallTimeItem_MY7 *timeItem = nil;
    
    for (QX9_GCRtcCallTimeItem_MY7 *item in info.record) {
        
        if ([roomId isEqualToString:item.room]) {
            timeItem = item;
            break;
        }
        
    }
    
    if (timeItem) {
        return timeItem.duration;
    }
    
    return 0;
}



      
      
@end
