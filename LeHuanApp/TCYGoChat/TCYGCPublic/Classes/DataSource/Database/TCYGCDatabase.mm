//
//  GCDatabase.m
//  AFBrowser
//
//  Created by alfie on 2022/1/6.
//

#import "TCYGCDatabase.h"
#import "Model+WCDB.h"
#import "MWCache+MemoryAndDisk.h"
#import "MWCache+Memory.h"
#import "MWCache+Disk.h"
#import <YYModel/YYModel.h>
#import "GCDefines_Notification.h"
#import <GCPublic/NSString+Extension.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDefines_Macro.h>
#import <GCPublic/GCApi+IM.h>
#import "QX9_GCMessageTrackHelper_MY7.h"
#import <GCPublic/QX9_GCSafeMutableDictionary_MY7.h>
#import <GCPublic/GCGlobalConfigModel.h>

/// 会话表
#define ConversationTable [GCDatabase createTable:@"ConversationTable" class:GCConversation.class]
/// 消息表
#define MessageTable [GCDatabase createTable:@"MessageTable" class:GCMessage.class]
/// 用户表
#define UserTable [GCDatabase createTable:@"UserTable" class:GCUserModel.class]


@implementation TCYGCDatabase

static WCTDatabase *_database;
static dispatch_once_t onceToken;

#pragma mark - 数据库操作

/// 创建数据库
+ (WCTDatabase *)database {
    if (MWCache.user.userId > 0) {
        dispatch_once(&onceToken, ^{
#ifdef DEBUG
            NSString *path;
            if (MWCache.isDebug) {
                path = [NSHomeDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"Documents/GoChat/Database/%lld.db", MWCache.user.userId]];
            } else {
                path = [NSHomeDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"Documents/GoChat/Database/user_%lld.db", MWCache.user.userId]];
            }
#else
            NSString *path = [NSHomeDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"Documents/GoChat/Database/user_%lld.db", MWCache.user.userId]];
#endif
            
            GCLog(@"-------------------------- DBPath: %@ --------------------------", path);
            _database = [[WCTDatabase alloc] initWithPath:path];
            
#ifdef DEBUG

#else
            NSString *pwd = [NSString stringWithFormat:@"GoChatDB_%lld", MWCache.user.userId];
            [_database setCipherKey:[pwd dataUsingEncoding:NSASCIIStringEncoding] andCipherPageSize:4096];
#endif
            if (!_database.canOpen) {
                GCLog(@"-------------------------- 无法打开数据库: %@ --------------------------", path);
            }
        });
    } else {
        GCLog(@"-------------------------- 无法打开数据库: username 为空 --------------------------");
    }
    return _database;
}

/// 关闭数据库
+ (void)closeDatabase {
    [_database close];
    _database = nil;
    mTable = nil;
    uTable = nil;
    cTable = nil;
    onceToken = 0;
}

static WCTTable *mTable = nil;
static WCTTable *uTable = nil;
static WCTTable *cTable = nil;

/// 建表
+ (WCTTable *)createTable:(NSString *)tableName class:(Class)aClass {
    if ([tableName isEqualToString:@"UserTable"] && uTable) {
        return uTable;
    }
    if ([tableName isEqualToString:@"ConversationTable"] && cTable) {
        return cTable;
    }
    if ([tableName isEqualToString:@"MessageTable"] && mTable) {
        return mTable;
    }

    BOOL result = [self.database createTableAndIndexesOfName:tableName withClass:aClass];
    if (!result) {
        GCLog(@"建表失败:%@", tableName);
        return nil;
    }
    WCTTable *table = [self.database getTableOfName:tableName withClass:aClass];
    if ([tableName isEqualToString:@"UserTable"]) {
        uTable = table ;
    }
    if ([tableName isEqualToString:@"ConversationTable"]) {
        cTable = table ;
    }
    if ([tableName isEqualToString:@"MessageTable"]) {
        mTable = table ;
    }
    return table;
}


#pragma mark - 会话表
/// 获取单个会话
+ (GCConversation *)getConversationWithId:(int64_t)conversationId type:(GCConversationType)type createIfNotExit:(BOOL)create {
    GCConversation *conversation = [ConversationTable getOneObjectWhere:GCConversation.conversationId == conversationId && GCConversation.type == type];
    if (!conversation && create) {
        conversation = [GCConversation conversationWithId:conversationId type:type];
        GCMessage *msg = [GCDatabase getLatestMessageWithConversationId:conversationId type:type];
        if (msg) {
            conversation.timestamp = msg.timestamp;
            [QX9_GCMessageTrackHelper_MY7 trackCreateConversation:conversation];
        }
        [ConversationTable insertOrReplaceObject:conversation];
        MWSafePerformOnMainThead(^{
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedNewConversation object:conversation];
        });
    }
    return conversation;
}

/// 获取所有会话，异步
+ (void)getAllConversations:(MWResponseBlock)completion {
    
    if (!completion) return;
    
        MWResponseModel *response = [MWResponseModel new];
        response.data = [ConversationTable getObjectsWhere:GCConversation.type == GCConversationTypeChat orderBy:{GCConversation.isTop.order(WCTOrderedDescending),GCConversation.timestamp.order(WCTOrderedDescending)}];
        response.code = GCResponseCodeSuccess;
        static dispatch_once_t onceToken;
        dispatch_once(&onceToken, ^{
            // 首次获取列表，做一次未读数的更新，避免计算错误
            for (GCConversation *conversation in response.data) {
                [GCDatabase getUnReadMessageCountForConversations:conversation];
            }
        });
        
        completion(response);
}

/// 获取需要拉取离线的会话列表，需要升序使消息的逻辑按时间顺序从旧到新处理
+ (NSArray <GCConversation *> *)getOfflineConversations; {
    return [ConversationTable getObjectsWhere:GCConversation.fetchOfflineTime > 0 orderBy:GCConversation.timestamp.order(WCTOrderedAscending)];
}

/// 获取所有会话的未读数量
+ (int64_t)getUnReadMessageCountForAllConversations {
    id count = [[ConversationTable getOneColumnOnResult:GCConversation.unreadMessagesCount.total()] firstObject];
    return [count longLongValue];
}

/// 获取会话的未读数量，获取后再更新数据库
+ (int64_t)getUnReadMessageCountForConversations:(GCConversation *)conversation {
    id number = [[MessageTable getOneColumnOnResult:GCMessage.badge.total() where:(GCMessage.badge > 0 && GCMessage.conversationId == conversation.conversationId && GCMessage.isDelete == NO && GCMessage.isSender == NO)] firstObject];
    NSArray *data = [MessageTable getObjectsWhere:(GCMessage.badge > 0 && GCMessage.conversationId == conversation.conversationId && GCMessage.isDelete == NO && GCMessage.isSender == NO) && GCMessage.badge > 0];
    int64_t count = [number longLongValue];
    if (count != conversation.unreadMessagesCount) {
        conversation.unreadMessagesCount = count;
        MWDS_Sync(conversation, unreadMessagesCount);
    }
    return count;
}

/// 插入一个会话
+ (MWResponseModel *)insertConversation:(GCConversation *)conversation {
    MWResponseModel *response = [MWResponseModel new];
    if (conversation.conversationId == 0) {
        response.code = GCResponseCodeInvalidConversation;
        response.msg = @"插入会话失败，无效的会话id";
        return response;
    }
    GCConversation *model = [ConversationTable getOneObjectWhere:GCConversation.conversationId == conversation.conversationId && GCConversation.type == conversation.type];
    if (model) {
        response.data = model;
        response.code = GCResponseCodeDataBaseInsertFailedAlreadExist;
        return response;
    }
    response.code = [ConversationTable insertOrReplaceObject:conversation] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
    return response;
}

/// 删除会话
+ (MWResponseModel *)deleteConversation:(int64_t)conversationId type:(GCConversationType)type isDeleteMessages:(BOOL)isDeleteMessages {
    MWResponseModel *response = [MWResponseModel new];
    if (conversationId == 0) {
        response.code = GCResponseCodeInvalidConversation;
        response.msg = @"删除会话失败，无效的会话id";
        return response;
    }
    GCConversation *model = [ConversationTable getOneObjectWhere:GCConversation.conversationId == conversationId && GCConversation.type == type];
    if (!model) {
        response.code = GCResponseCodeDataBaseOperationFailed;
    } else {
        GCLog(@"---badge min : %lld",model.unreadMessagesCount);
        [GCBadgeService minusBadge:model.unreadMessagesCount];
        if ([ConversationTable deleteObjectsWhere:GCConversation.conversationId == conversationId && GCConversation.type == type]) {
            response.code = GCResponseCodeSuccess;
            if (isDeleteMessages) {
                if (![MessageTable deleteObjectsWhere:GCMessage.conversationId == conversationId && GCMessage.conversationType == type]) {
                    response.code = GCResponseCodeDataBaseOperationFailed;
                }
            }
        } else {
            response.code = GCResponseCodeDataBaseOperationFailed;
        }
    }
    // 删除会话需要更新通话列表
    if (type == GCConversationTypeChat) {
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_UpdateRtcCallList object:nil];
    }
    return response;
}

/// 删除会话类型的会话
+ (MWResponseModel *)deleteConversationType:(GCConversationType)type isDeleteMessages:(BOOL)isDeleteMessages {
    MWResponseModel *response = [MWResponseModel new];
    if ([ConversationTable deleteObjectsWhere:GCConversation.type == type]) {
        response.code = GCResponseCodeSuccess;
        if (isDeleteMessages) {
            if (![MessageTable deleteObjectsWhere:GCMessage.conversationType == type]) {
                response.code = GCResponseCodeDataBaseOperationFailed;
            }
        }
    } else {
        response.code = GCResponseCodeDataBaseOperationFailed;
    }
    // 删除会话需要更新通话列表
    if (type == GCConversationTypeChat) {
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_UpdateRtcCallList object:nil];
    }
    return response;
}

///删除会话
+ (MWResponseModel *)deleteConversations:(NSArray <GCConversation *>*)conversations isDeleteMessages:(BOOL)isDeleteMessages {
    MWResponseModel *response = [MWResponseModel new];
    if (conversations.count <= 0) {
        response.code = GCResponseCodeInvalidConversation;
        response.msg = @"删除会话失败，无效的会话数组";
        return response;
    }
    NSMutableArray *deleteFailArray = [NSMutableArray new];
    for (GCConversation *conversation in conversations) {
        MWResponseModel *delResp = [GCDatabase deleteConversation:conversation.conversationId type:conversation.type isDeleteMessages:isDeleteMessages];
        if (!delResp.isSuccess) {
            [deleteFailArray addObject:conversation];
        }
    }
    response.code = deleteFailArray.count == 0 ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
    response.data = deleteFailArray;
    // 删除会话需要更新通话列表
    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_UpdateRtcCallList object:nil];
    return response;
}

/// 更新会话，更新所有字段
+ (MWResponseModel *)updateConversation:(GCConversation *)conversation {
    MWResponseModel *response = [MWResponseModel new];
    if (conversation.conversationId != 0) {
        response.code = [ConversationTable updateRowsOnProperties:GCConversation.AllProperties withObject:conversation where:GCConversation.conversationId == conversation.conversationId && GCConversation.type == conversation.type]  ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
    } else {
        response.code = GCResponseCodeInvalidConversation;
        response.msg = @"更新会话失败，会话id不能为空";
    }
    return response;
}

/// 更新会话信息
+ (MWResponseModel *)updateConversation:(GCConversation *)conversation properties:(NSArray <NSString *>*)properties option:(MWDataSyncOption)option {
    MWResponseModel *response = [MWResponseModel new];
    if (conversation.conversationId == 0) {
        response.code = GCResponseCodeInvalidConversation;
        NSLog(@"数据库--更新会话信息1-%@",response.isSuccess?@"成功":@"失败");
        return response;
    }
    if ([ConversationTable insertOrReplaceObject:conversation]) {
        response.code = GCResponseCodeSuccess;
        NSLog(@"数据库--更新会话信息2-%@",response.isSuccess?@"成功":@"失败");
        return response;
    };
    WCTPropertyList propertyList = [GCConversation propertyListWithProperties:properties option:option];
    response.code = [ConversationTable updateRowsOnProperties:propertyList withObject:conversation where:GCConversation.conversationId == conversation.conversationId]  ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
    NSLog(@"数据库--更新会话信息3-%@",response.isSuccess?@"成功":@"失败");
    return response;
}


/// 更新会话信息
+ (MWResponseModel *)updateTopConversation:(GCConversation *)conversation postNotifcaion:(BOOL)postNotifcaion{
    MWResponseModel *response = [MWResponseModel new];
    if (conversation.conversationId == 0) {
        response.code = GCResponseCodeInvalidConversation;
        return response;
    }
    if ([ConversationTable insertOrReplaceObject:conversation]) {
        response.code = GCResponseCodeSuccess;
        
        //WCTPropertyList propertyList = [GCConversation propertyListWithProperties:properties option:option];
        response.code = [ConversationTable updateRowsOnProperties:GCConversation.AllProperties withObject:conversation where:GCConversation.conversationId == conversation.conversationId]  ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
        
        if (response.code) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_ConversationisTopDidChange object:conversation];
            });
        }
        
        return response;
    };
    
    return response;
}

/*
 
 暂时注销，使用下面的来亲密度来更新
+ (MWResponseModel *)updateTopConversation:(int64_t)conversationId type:(GCConversationType)type isTop:(BOOL)isTop {
    MWResponseModel *response = [MWResponseModel new];
    if (conversationId == 0) {
        response.code = GCResponseCodeInvalidConversation;
        response.msg = @"更新会话失败，无效的会话id";
        return response;
    }
    
    GCConversation *conversation = [ConversationTable getOneObjectWhere:GCConversation.conversationId == conversationId && GCConversation.type == type];
    if (conversation) {
        if ([ConversationTable updateRowsOnProperty:GCConversation.isTop withValue:@(isTop) where:GCConversation.conversationId == conversationId && GCConversation.type == type]) {
            response.code = GCResponseCodeSuccess;
            conversation.isTop = isTop;
            MWDS_Sync(conversation, isTop)
            dispatch_async(dispatch_get_main_queue(), ^{
                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_ConversationisTopDidChange object:conversation];
            });
        } else {
            response.code = GCResponseCodeDataBaseOperationFailed;
        }
    } else {
        response.code = GCResponseCodeInvalidConversation;
        response.msg = @"更新会话失败，数据库无数据";
    }
    return response;
}
*/

+ (MWResponseModel *)updateTopConversation:(int64_t)conversationId type:(GCConversationType)type withTopIntimacyLevel:(int32_t)intimacyLevel  isTop:(BOOL)isTop{
    // top 权重值，值越大越靠前
    int32_t topValue = intimacyLevel;
    if (topValue <= 0) {
        topValue = 1;
    }
   
    if (!isTop) {
        topValue = 0;
    }
    
    MWResponseModel *response = [MWResponseModel new];
    if (conversationId == 0) {
        response.code = GCResponseCodeInvalidConversation;
        response.msg = @"更新会话失败，无效的会话id";
        return response;
    }
    
    GCConversation *conversation = [ConversationTable getOneObjectWhere:GCConversation.conversationId == conversationId && GCConversation.type == type];
    if (conversation) {
        if ([ConversationTable updateRowsOnProperty:GCConversation.isTop withValue:@(topValue) where:GCConversation.conversationId == conversationId && GCConversation.type == type]) {
            response.code = GCResponseCodeSuccess;
            conversation.isTop = topValue;
            MWDS_Sync(conversation, isTop)
            dispatch_async(dispatch_get_main_queue(), ^{
                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_ConversationisTopDidChange object:conversation];
            });
        } else {
            response.code = GCResponseCodeDataBaseOperationFailed;
        }
    } else {
        response.code = GCResponseCodeInvalidConversation;
        response.msg = @"更新会话失败，数据库无数据";
    }
    return response;
}







#pragma mark - 消息表
+ (GCMessage *)getMessageWithChannel:(NSString *)channel {
    return [MessageTable getOneObjectWhere:GCMessage.contentId == channel];
}
/// 获取一条消息（包含假删消息）
+ (GCMessage *)getMessageWithId:(int64_t)msgId {
    return [MessageTable getOneObjectWhere:GCMessage.msgId == msgId];
}

+ (GCMessage *)getMessageWithId:(int64_t)msgId fromId:(int64_t)fromId {
    return [MessageTable getOneObjectWhere:GCMessage.msgId == msgId && GCMessage.fromId == fromId];
}

/// 获取一条消息（未删除）
+ (GCMessage *)getMessageNotDeleteWithId:(int64_t)msgId {
    return [MessageTable getOneObjectWhere:GCMessage.msgId == msgId && GCMessage.isDelete == NO];
}

/// 根据ContentId获取消息（包含假删消息）
+ (GCMessage *)getMessageWithContentId:(NSString *)contentId msgType:(GCMessageType)msgType {
    return [MessageTable getOneObjectWhere:GCMessage.contentId == contentId && GCMessage.msgType == msgType];
}

/// 获取会话的最后一条消息，同步
+ (GCMessage *)getLatestMessageWithConversationId:(int64_t)conversationId type:(GCConversationType)type {
    return [MessageTable getOneObjectWhere:GCMessage.conversationId == conversationId && GCMessage.conversationType == type && GCMessage.isDelete == NO && GCMessage.latestMsgEnable == YES orderBy:GCMessage.timestamp.order(WCTOrderedDescending)];
}

/// 获取会话的最早一条消息，同步
+ (GCMessage *)getFirstMessageWithConversationId:(int64_t)conversationId type:(GCConversationType)type {
    return [MessageTable getOneObjectWhere:GCMessage.conversationId == conversationId && GCMessage.conversationType == type && GCMessage.isDelete == NO && GCMessage.latestMsgEnable == YES orderBy:GCMessage.timestamp.order(WCTOrderedAscending)];
}


///获取最早一条未读 @我的消息
+ (GCMessage *)getFirstAtMessageWithConversationId:(int64_t)conversationId type:(GCConversationType)type {
    NSArray *array = [MessageTable getObjectsWhere:GCMessage.conversationId == conversationId && GCMessage.conversationType == type && GCMessage.isDelete == NO && GCMessage.atIds.isNotNull() && GCMessage.badge > 0 && GCMessage.isSender == NO orderBy:GCMessage.timestamp.order(WCTOrderedAscending)];
    
    for (GCMessage *msg in array) {
        NSArray *atIds = [msg.atIds componentsSeparatedByString:@","];
        if ([atIds containsObject:@(MWCache.user.userId)] || [atIds containsObject:[NSString stringWithFormat:@"%lld",MWCache.user.userId]]) {
            return msg;
        }
    }
    return nil;
}

+ (GCMessage *)getLastNeedHightLightInConversationListWithConversationId:(int64_t)conversationId type:(GCConversationType)type {
    if (conversationId == 0) return nil;
    
    NSArray *array = [MessageTable getObjectsWhere:GCMessage.conversationId == conversationId &&
                      GCMessage.conversationType == type &&
                      GCMessage.isDelete == NO &&
                      (((GCMessage.atIds.isNotNull() || GCMessage.msgType == GCMessageType_Gift || GCMessage.msgType == GCMessageType_Redpacket) && GCMessage.badge > 0) || ((/*GCMessage.contentType == GCSystemContentType_HeartBeat ||*/ GCMessage.contentType == GCSystemContentType_Cupid) && GCMessage.isBrowsed == NO)) &&
                      GCMessage.isSender == NO
                                           orderBy:GCMessage.timestamp.order(WCTOrderedDescending)];
    
    for (GCMessage *msg in array) {
        if (msg.atIds.length) {///@优先级高
            NSArray *atIds = [msg.atIds componentsSeparatedByString:@","];
            if ([atIds containsObject:@(MWCache.user.userId)] || [atIds containsObject:[NSString stringWithFormat:@"%lld",MWCache.user.userId]]) {
                return msg;
            }
        }
    }
    
    for (GCMessage *msg in array) {
        if (msg.msgType == GCMessageType_Gift) {
            GCGiftMessageContent *content = msg.content;
            if (msg.conversationType == GCConversationTypeGroupChat && (content.userId == MWCache.user.userId || [content.ids containsObject:@(MWCache.user.userId)])) {
                return msg;
            }//单聊不需要收到礼物红色提示
        }
    }
    for (GCMessage *msg in array) {
        if (msg.msgType == GCMessageType_Redpacket) {
            return msg;
        }
        if (/*msg.contentType == GCSystemContentType_HeartBeat ||*/
            msg.contentType == GCSystemContentType_Cupid) {
            return msg;
        }
    }


    return nil;
}

/// 获取会话最新的消息
+ (NSArray <GCMessage *> *)getLatestMessagesWithConversationId:(int64_t)conversationId type:(GCConversationType)type count:(NSInteger)count {
    if (conversationId == 0) return nil;
    return [MessageTable getObjectsWhere:(
                                          GCMessage.isDelete == NO &&
                                          GCMessage.conversationId == conversationId &&
                                          GCMessage.conversationType == type &&
                                          GCMessage.latestMsgEnable == YES)
                                 orderBy:GCMessage.timestamp.order(WCTOrderedDescending)
                                   limit:count];
}

/// 获取所有需要标记已读的消息
+ (NSArray <GCMessage *> *)getAllNeedsMarkReadMsgs {
    return [MessageTable getObjectsWhere:(
                                          GCMessage.isRead == NO &&
                                          GCMessage.isDelete == NO &&
                                          GCMessage.isSender == NO &&
                                          GCMessage.badge == 0 &&
                                          GCMessage.conversationId > 0 &&
                                          GCMessage.conversationType == GCConversationTypeChat)
                                 orderBy:GCMessage.conversationId.order(WCTOrderedDescending)];
}

+ (NSArray <GCMessage *> *)getAllUnReadMsgs {
    return [MessageTable getObjectsWhere:(
                                          GCMessage.isRead == NO &&
                                          GCMessage.isDelete == NO &&
                                          GCMessage.isSender == NO &&
                                          GCMessage.conversationId > 0 &&
                                          GCMessage.conversationType == GCConversationTypeChat)
                                 orderBy:GCMessage.conversationId.order(WCTOrderedDescending)];
}

/// 获取所有需要重新发送的消息
+ (NSArray <GCMessage *> *)getAllNeedResendMsgs {
    return [MessageTable getObjectsWhere:(
                                          GCMessage.status == GCMessageStatusLoading &&
                                          GCMessage.isDelete == NO &&
                                          GCMessage.isSender == YES)
                                 orderBy:GCMessage.timestamp.order(WCTOrderedAscending)];
}

/// 根据会话获取所有可上传举报的消息记录
+ (NSArray <GCMessage *> *)getReportMsgsWithConversationId:(int64_t)conversationId type:(GCConversationType)type {
    int64_t timestamp = ServerTimestamp - 3600*1000*48;
    return [MessageTable getObjectsWhere:(
                                          GCMessage.timestamp > timestamp &&
                                          GCMessage.status == GCMessageStatusSuccess &&
                                          GCMessage.isDelete == NO &&
                                          GCMessage.conversationId == conversationId &&
                                          GCMessage.conversationType == type &&
                                          GCMessage.msgType.in(@[@(GCMessageType_Text), @(GCMessageType_Reply), @(GCMessageType_Image),
                                              @(GCMessageType_Image_fen),
                                              @(GCMessageType_Video),
                                              @(GCMessageType_Voice)])
                                          )
                                          orderBy:GCMessage.timestamp.order(WCTOrderedAscending)];
}

/// 获取举报消息的前后5条，共10条消息
+ (NSArray <GCMessage *> *)getMsgsBesideMsg:(GCMessage *)msg count:(int)count {
    if (!msg) return nil;
    NSArray *frontMsgs = [MessageTable getObjectsWhere:(
                                                        GCMessage.status == GCMessageStatusSuccess &&
                                                        GCMessage.conversationId == msg.conversationId &&
                                                        GCMessage.conversationType == msg.conversationType &&
                                                        GCMessage.isDelete == NO &&
                                                        GCMessage.latestMsgEnable == YES) &&
                                                        (GCMessage.timestamp <= msg.timestamp) &&
                                                        (GCMessage.msgId != msg.msgId)
                                               orderBy:GCMessage.timestamp.order(WCTOrderedDescending)
                                                 limit:count];
    NSArray *behindMsgs = [MessageTable getObjectsWhere:(
                                                        GCMessage.status == GCMessageStatusSuccess &&
                                                        GCMessage.conversationId == msg.conversationId &&
                                                        GCMessage.conversationType == msg.conversationType &&
                                                        GCMessage.isDelete == NO &&
                                                        GCMessage.latestMsgEnable == YES) &&
                                                        (GCMessage.timestamp >= msg.timestamp) &&
                                                        (GCMessage.msgId != msg.msgId)
                                               orderBy:GCMessage.timestamp.order(WCTOrderedAscending)
                                                    limit:count];
    NSMutableArray *result = NSMutableArray.array;
    if (frontMsgs.count) [result addObjectsFromArray:frontMsgs];
    [result addObject:msg];
    if (behindMsgs.count) [result addObjectsFromArray:behindMsgs];
    return result;
}

/// 从数据库获取会话的消息，取到的消息按时间排序
+ (void)getMessagesWithConversationId:(int64_t)conversationId conversationType:(GCConversationType)conversationType timestamp:(int64_t)timestamp direction:(GCSearchDirection)direction count:(int)count completion:(MWResponseBlock)completion {
    
    if (!completion) return;
    MWResponseModel *response = [MWResponseModel new];
    if (conversationId == 0) {
        response.code = GCResponseCodeInvalidConversation;
        dispatch_async(dispatch_get_main_queue(), ^{
            completion(response);
        });
        return;
    }
    NSLog(@"数据库--获取MessageTable-");
    response.data = [MessageTable getObjectsWhere:(
                                                   GCMessage.isDelete == NO &&
                                                   GCMessage.conversationId == conversationId &&
                                                   GCMessage.displayMsgEnable == YES &&
                                                   GCMessage.conversationType == conversationType &&
                                                   (direction == GCSearchDirectionTimeUp ? (GCMessage.timestamp > timestamp) : (GCMessage.timestamp < timestamp))
                                                   ) orderBy:GCMessage.timestamp.order(direction == GCSearchDirectionTimeUp ? WCTOrderedAscending : WCTOrderedDescending) limit:count];
    response.code = GCResponseCodeSuccess;
    completion(response);

}

/// 从数据库获取包含索引消息的会话消息，取到的消息按时间排序
+ (void)getMessagesWithIndexMsg:(GCMessage *)indexMsg completion:(MWResponseBlock)completion {
    
    if (!completion) return;
    
    int64_t conversationId = indexMsg.conversationId;
    GCConversationType conversationType = indexMsg.conversationType;
    
    
    MWResponseModel *response = [MWResponseModel new];
    if (conversationId == 0) {
        response.code = GCResponseCodeInvalidConversation;
        dispatch_async(dispatch_get_main_queue(), ^{
            completion(response);
        });
        return;
    }
    NSMutableArray *arrayData = [MessageTable getObjectsWhere:(
                                                               GCMessage.isDelete == NO &&
                                                               GCMessage.conversationId == conversationId &&
                                                               GCMessage.displayMsgEnable == YES &&
                                                               GCMessage.conversationType == conversationType &&
                                                               GCMessage.timestamp >= indexMsg.timestamp) orderBy:GCMessage.timestamp.order(WCTOrderedDescending)].mutableCopy;
    int addCount = 0;
    if (arrayData.count > 0) {
        addCount = 20 - arrayData.count % 20;
    }
    if (addCount > 0) {//不满一页
        NSArray *addData = [MessageTable getObjectsWhere:(
                                                          GCMessage.isDelete == NO &&
                                                          GCMessage.conversationId == conversationId &&
                                                          GCMessage.displayMsgEnable == YES &&
                                                          GCMessage.conversationType == conversationType &&
                                                          GCMessage.timestamp < indexMsg.timestamp)
                                                 orderBy:GCMessage.timestamp.order(WCTOrderedDescending)
                                                   limit:addCount];
        [arrayData addObjectsFromArray:addData];
    }
    
    response.data = arrayData.copy;
    response.code = GCResponseCodeSuccess;
    
    completion(response);
}


+ (MWResponseModel *)getMessagesWithKeyword:(NSString *)keyword {
    MWResponseModel *response = [MWResponseModel new];
    if (keyword.length <= 0) {
        response.code = GCResponseCodeInvalidUser;
        return response;
    }

    keyword = [NSString checkDataBaseHaveEscapeWithString:keyword];
    NSString *string = [NSString stringWithFormat:@"%@%@%@%@%@",@"",@"%",keyword,@"",@"%"];

    
    WCTSelect *select = [MessageTable prepareSelectObjectsOnResults:{GCMessage.timestamp,GCMessage.msgId,GCMessage.fromId,GCMessage.conversationType,GCMessage.conversationId,GCMessage.toId,GCMessage.msgType,GCMessage.content,GCMessage.displayContent,GCMessage.badge.count()}];///badge存搜索到groupBy的消息数
    
   response.data = [[[select where:GCMessage.conversationType == GCConversationTypeChat && GCMessage.isDelete == NO && (GCMessage.msgType == GCMessageType_Text || GCMessage.msgType == GCMessageType_Reply) && GCMessage.displayContent.like(string, @"/")] groupBy:{GCMessage.conversationId}] orderBy:GCMessage.timestamp.order(WCTOrderedDescending)].allObjects;
    
    
    response.code = GCResponseCodeSuccess;
    return response;
}

+ (void)getMessagesWithKeyword:(NSString *)keyword conversationId:(int64_t)conversationId conversationType:(GCConversationType)conversationType completion:(MWResponseBlock)completion {
   
    if (!completion) return;
    keyword = [NSString checkDataBaseHaveEscapeWithString:keyword];

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        
        MWResponseModel *response = [MWResponseModel new];
        if (keyword.length <= 0) {
            response.code = GCResponseCodeInvalidUser;
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(response);
            });
            return;
        }

        NSString *string = [NSString stringWithFormat:@"%@%@%@%@%@",@"",@"%",keyword,@"",@"%"];
        
        response.data = [MessageTable getObjectsWhere:GCMessage.conversationId == conversationId && GCMessage.conversationType == conversationType && GCMessage.isDelete == NO && (GCMessage.msgType == GCMessageType_Text || GCMessage.msgType == GCMessageType_Reply) && GCMessage.displayContent.like(string, @"/") orderBy:GCMessage.timestamp.order(WCTOrderedDescending)];
        
        response.code = GCResponseCodeSuccess;
        dispatch_async(dispatch_get_main_queue(), ^{
            completion(response);
        });
    });
}

+ (MWResponseModel *)getLastGiftMsgWithConversationId:(int64_t)conversationId conversationType:(GCConversationType)conversationType {
    MWResponseModel *response = [MWResponseModel new];
    
    GCMessage *msg = [MessageTable getOneObjectWhere:GCMessage.conversationId == conversationId && GCMessage.conversationType == conversationType && GCMessage.msgType == GCMessageType_Gift && GCMessage.isRead == NO && GCMessage.isDelete == NO orderBy:GCMessage.timestamp.order(WCTOrderedDescending)];
    response.data = msg;
    response.code = msg ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
    return response;
}

+ (MWResponseModel *)getRedPacketMsgWithID:(int64_t)redpacketId conversationId:(int64_t)conversationId conversationType:(GCConversationType)conversationType {
    MWResponseModel *response = [MWResponseModel new];
    
    NSString *keyword = [NSString stringWithFormat:@"%lld",redpacketId];
    keyword = [NSString checkDataBaseHaveEscapeWithString:keyword];
    NSString *string = [NSString stringWithFormat:@"%@%@%@%@%@",@"",@"%",keyword,@"",@"%"];

    NSArray *array = [MessageTable getObjectsWhere:{GCMessage.conversationId == conversationId && GCMessage.conversationType == conversationType && GCMessage.msgType == GCMessageType_Redpacket && GCMessage.isDelete == NO && GCMessage.content.like(string, @"/")} orderBy:GCMessage.timestamp.order(WCTOrderedDescending)];
    GCMessage *resMsg;
    
    for (GCMessage *msg in array) {
        GCRedPacketMessageContent *content = msg.content;
        if (content.rId == redpacketId) {
            resMsg = msg;
            break;
        }
    }
    response.data = resMsg;
    response.code = resMsg ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
    return response;
}


+ (MWResponseModel *)getTenMinQAMsgWithConversationId:(int64_t)conversationId conversationType:(GCConversationType)conversationType {
    MWResponseModel *response = [MWResponseModel new];
    

    NSMutableArray *array = [MessageTable getObjectsWhere:{GCMessage.conversationId == conversationId && GCMessage.conversationType == conversationType && GCMessage.msgType == GCMessageType_QuestionAnswer && GCMessage.timestamp > (ServerTimestamp - 10*60 *1000)} orderBy:GCMessage.timestamp.order(WCTOrderedDescending)].mutableCopy;

    
    for (GCMessage *msg in array.reverseObjectEnumerator) {
        GCQuestionAnswerMessageContent *content = msg.content;
        if (!content.isQuestion) {
            [array removeObject:msg];
        }
    }
    response.data = array;
    response.code = GCResponseCodeSuccess;
    return response;
}

//获取自动播放需要的语音
+ (GCMessage *)getVoiceMessageToContinuePlayWithMsg:(GCMessage *)nowMsg {
    if (!nowMsg) {
        return nil;
    }
    return [MessageTable getOneObjectWhere:(GCMessage.conversationId == nowMsg.conversationId &&
                                            GCMessage.msgType == nowMsg.msgType &&
                                            GCMessage.isSender == NO &&
                                            GCMessage.timestamp > nowMsg.timestamp &&
                                            GCMessage.isDelete == NO &&
                                            GCMessage.isBrowsed == NO )
                                   orderBy:GCMessage.timestamp.order(WCTOrderedAscending)];
}

///获取非速配音视频消息
+ (MWResponseModel *)getRtcMsgWithOutMatch {
    MWResponseModel *response = [MWResponseModel new];

    NSMutableArray *array = [MessageTable getObjectsWhere:{
        GCMessage.isDelete == NO &&
        (GCMessage.msgType == GCMessageType_RtcAudio || GCMessage.msgType == GCMessageType_RtcVideo || GCMessage.msgType == GCMessageType_AudioEnergy || GCMessage.msgType == GCMessageType_VideoEnergy)} orderBy:GCMessage.timestamp.order(WCTOrderedDescending)].mutableCopy;
    // 过滤速配消息
    for (GCMessage *msg in array.reverseObjectEnumerator) {
        GCRtcMessageContent *content = msg.content;
        if (content.callType == GCCallTypeAudioMatch || content.callType == GCCallTypeVideoMatch) {
            [array removeObject:msg];
        }
    }
    response.data = array;
    response.code = GCResponseCodeSuccess;
    return response;
}




///获取所有的通话记录
+ (MWResponseModel *)getRtcMsg {
    MWResponseModel *response = [MWResponseModel new];

    NSMutableArray *array = [MessageTable getObjectsWhere:{
        GCMessage.isDelete == NO &&
        (GCMessage.msgType == GCMessageType_RtcAudio || GCMessage.msgType == GCMessageType_RtcVideo || GCMessage.msgType == GCMessageType_AudioEnergy || GCMessage.msgType == GCMessageType_VideoEnergy)} orderBy:GCMessage.timestamp.order(WCTOrderedDescending)].mutableCopy;
    // 过滤速配消息
    /*
    for (GCMessage *msg in array.reverseObjectEnumerator) {
        GCRtcMessageContent *content = msg.content;
        if (content.callType == GCCallTypeAudioMatch || content.callType == GCCallTypeVideoMatch) {
            [array removeObject:msg];
        }
    }*/

    response.data = array;
    response.code = GCResponseCodeSuccess;
    return response;
}

/// 获取自己发送的消息是否满足当天同一个单聊会话发了三条，用于新用户男性的视频推荐弹窗的条件判断
+ (void)hasSendThreeMsgsTodayForConversation:(int64_t)conversationId completion:(void (^)(BOOL hasSend))completion {
    if (!completion) return;
    
        // 获取当前0点的时间戳
        int64_t timestamp = (int64_t)(ServerTimestamp/1000);
        int64_t minusTime = timestamp % (24*3600);
        timestamp -= minusTime;
        // 检查单个会话
        if (conversationId) {
            NSArray *msgs = [MessageTable getObjectsWhere:(GCMessage.conversationId == (conversationId) &&
                                                             GCMessage.conversationType == GCConversationTypeChat &&
                                                             GCMessage.isSender == YES &&
                                                             GCMessage.timestamp >= timestamp &&
                                                             GCMessage.isDelete == NO &&
                                                             GCMessage.displayMsgEnable == YES &&
                                                             GCMessage.status == GCMessageStatusSuccess)
                                           orderBy:GCMessage.conversationId.order(WCTOrderedAscending)];
            completion(msgs.count >= 3);
            return;
        }
        // 检查所有会话
        NSArray <GCMessage *> *msgs = [MessageTable getObjectsWhere:(
                                                         GCMessage.conversationType == GCConversationTypeChat &&
                                                         GCMessage.isSender == YES &&
                                                         GCMessage.timestamp >= timestamp &&
                                                         GCMessage.isDelete == NO &&
                                                         GCMessage.displayMsgEnable == YES &&
                                                         GCMessage.status == GCMessageStatusSuccess)
                                       orderBy:GCMessage.conversationId.order(WCTOrderedAscending)];
        if (msgs.count < 3) {
            completion(NO);
            return;
        }
        int count = 0;
        int64_t conId = msgs.firstObject.conversationId;
        int64_t maxTimestamp = msgs.firstObject.timestamp;// 记录当前会话最新时间戳
        int64_t conTimestamp = 0;// 记录最终会话时间戳
        for (GCMessage *msg in msgs) {
            count ++;
            if (msg.conversationId == conId) {
                // 更新当前会话最新时间
                if (maxTimestamp < msg.timestamp) maxTimestamp = msg.timestamp;
                if (count == 3) {
                    // 必须要星级团队
                    if (msg.remoteUser.isStar) {
                        // 如果当前会话大于上次会话的时间，更新当前用户未优先弹窗用户
                        if (maxTimestamp > conTimestamp) {
                            conTimestamp = maxTimestamp;
                            MWCache.videoRecommendAlerterUserId = msg.remoteUser.userId;
                        }
                    }
                }
            } else {
                conId = msg.conversationId;
                count = 1;
                maxTimestamp = msg.timestamp;
            }
        }
        completion(conTimestamp > 0);
    
}

+ (MWResponseModel *)insertMessage:(GCMessage *)message delayUpdateConversation:(float)delay {
    NSLog(@"数据库--写入insertMessage1");
    MWResponseModel *response = [MWResponseModel new];
    if (!message || message.msgId <= 0 || message.conversationId == 0) {
        response.code = GCResponseCodeInvalidMessage;
        return response;
    }
    GCMessage *localMsg = [self getMessageWithId:message.msgId fromId:message.fromId];
    if (localMsg && localMsg.conversationId == message.conversationId) {
        response.code = GCResponseCodeDataBaseInsertFailedAlreadExist;
        return response;
    }
    if (!message.shouldSaveToDatabase) {
        response.code = GCResponseCodeDataBaseInsertDisable;
        return response;
    }
    response.code = [MessageTable insertObject:message] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
    BOOL updateConversation = YES;
    if (updateConversation) {
        switch (message.conversationType) {
            case GCConversationTypeGroupChat:
                // 群聊非自己家族不更新
                if (message.conversationId != MWCache.user.family.familyId) updateConversation = NO;
                if (MWCache.globalConfig.hideFamily) updateConversation = NO;
                break;
            case GCConversationTypeChat:
                if (message.conversationId == MWCache.user.userId) updateConversation = NO;
                // 如果是自己发的单聊消息，检查推荐视频弹窗
                if (message.isSender && message.status == GCMessageStatusSuccess && message.displayMsgEnable) {
                }
                break;
            default:
                break;
        }
    }
    
    if (updateConversation && message.latestMsgEnable) {
        if (message.conversationType == GCConversationTypeGroupChat && (message.msgType == GCMessageType_Gift || message.msgType == GCMessageType_At || message.msgType == GCMessageType_Redpacket)) {
            GCConversation *conversation = [GCDatabase getConversationWithId:message.conversationId type:message.conversationType createIfNotExit:NO];
            conversation.hightMessage = nil;
            if (conversation) MWDS_Sync(conversation, hightMessage);

        }
        __block BOOL hasSame = NO;
        NSString *saveBadgeKey = [NSString stringWithFormat:@"%lld_%ld",message.conversationId,(long)message.conversationType];
        int badge = [[MWCache.delayUpdateConversationsBadge valueForKey:saveBadgeKey] intValue];
        badge += message.badge;
        [MWCache.delayUpdateConversationsBadge setValue:@(badge) forKey:saveBadgeKey];
        [MWCache.delayUpdateConversations enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(GCMessage * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if (obj.conversationId == message.conversationId && obj.conversationType == message.conversationType) {

                [MWCache.delayUpdateConversations replaceObjectAtIndex:idx withObject:message];
                hasSame = YES;
                *stop = YES;
            }
        }];
        if (!hasSame) {
            [MWCache.delayUpdateConversations addObject:message];
        }
        [self updateConversationBeforeInserMsg];
    }

    return response;
}


BOOL databaseUpdatingConversions = NO;
+ (void)updateConversationBeforeInserMsg {
    if (!MWCache.delayUpdateConversations.count || databaseUpdatingConversions) return;
    databaseUpdatingConversions = YES;
    
    NSArray *array = MWCache.delayUpdateConversations.copy;
    [MWCache.delayUpdateConversations removeAllObjects];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        __block int addBadge = 0;
        [array enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(GCMessage * _Nonnull message, NSUInteger idx, BOOL * _Nonnull stop) {
            // 更新会话相关信息
            GCConversation *conversation = [GCDatabase getConversationWithId:message.conversationId type:message.conversationType createIfNotExit:YES];
            NSString *saveBadgeKey = [NSString stringWithFormat:@"%lld_%ld",message.conversationId,(long)message.conversationType];
            int badge = [[MWCache.delayUpdateConversationsBadge valueForKey:saveBadgeKey] intValue];
            if (badge > 0) {
                conversation.unreadMessagesCount += badge;
                addBadge += badge;
                [MWCache.delayUpdateConversationsBadge setValue:@(0) forKey:saveBadgeKey];
            }
            if (conversation.timestamp < message.timestamp) {
                if (conversation.timestamp == 0) {
                    conversation.timestamp = message.timestamp;
                    if (NSThread.isMainThread) {
                        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_ConversationLatestMsgDidChange object:conversation];
                    } else {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_ConversationLatestMsgDidChange object:conversation];
                        });
                    }
                }
                conversation.timestamp = message.timestamp;
                MWDS_Sync(conversation, timestamp.unreadMessagesCount.latestMessage);
            } else {
                if (badge > 0) MWDS_Sync(conversation, unreadMessagesCount);
            }
        }];
        databaseUpdatingConversions = NO;
        [self updateConversationBeforeInserMsg];
    });
}

/// 插入一条消息，同步
+ (MWResponseModel *)insertMessage:(GCMessage *)message updateConversation:(BOOL)update {
    NSLog(@"数据库--写入insertMessage2");
    if (update && message.conversationType != GCConversationTypeChat) {
        return [self insertMessage:message delayUpdateConversation:.3];
    }
    MWResponseModel *response = [MWResponseModel new];
    if (!message || message.msgId <= 0 || message.conversationId == 0) {
        response.code = GCResponseCodeInvalidMessage;
        return response;
    }
    GCMessage *localMsg = [self getMessageWithId:message.msgId fromId:message.fromId];
    if (localMsg && localMsg.conversationId == message.conversationId) {
        response.code = GCResponseCodeDataBaseInsertFailedAlreadExist;
        return response;
    }
    if (!message.shouldSaveToDatabase) {
        response.code = GCResponseCodeDataBaseInsertDisable;
        return response;
    }
    NSLog(@"数据库--写入insertMessage2-%@",message.displayContent);
    response.code = [MessageTable insertObject:message] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
    
    BOOL updateConversation = update;
    if (updateConversation) {
        switch (message.conversationType) {
            case GCConversationTypeGroupChat:
                // 群聊非自己家族不更新
                if (message.conversationId != MWCache.user.family.familyId) updateConversation = NO;
                if (MWCache.globalConfig.hideFamily) updateConversation = NO;
                break;
            case GCConversationTypeChat:
                if (message.conversationId == MWCache.user.userId) updateConversation = NO;
                // 如果是自己发的单聊消息，检查推荐视频弹窗
                if (message.isSender && message.status == GCMessageStatusSuccess && message.displayMsgEnable) {
                    
                }
                break;
            default:
                break;
        }
    }
    
    if (updateConversation && message.latestMsgEnable) {
        // 更新会话相关信息
        GCConversation *conversation = [self getConversationWithId:message.conversationId type:message.conversationType createIfNotExit:YES];
        if (message.badge > 0) conversation.unreadMessagesCount += message.badge;
        if (conversation.timestamp < message.timestamp) {
            conversation.timestamp = message.timestamp;
            MWDS_Sync(conversation, timestamp.unreadMessagesCount.latestMessage);
        } else {
            if (message.badge > 0) MWDS_Sync(conversation, unreadMessagesCount);
        }
    }
    return response;
}

/// 插入一个会话多条消息，同步
+ (MWResponseModel *)insertConversationMessages:(NSArray <GCMessage *> *)messages {
    NSLog(@"数据库--写入insertMessage3");
    MWResponseModel *response = [MWResponseModel new];
    if (messages.count <= 0) {
        response.code = GCResponseCodeInvalidMessage;
        return response;
    }
    response.code = [MessageTable insertObjects:messages] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
    GCMessage *message = messages.lastObject;
    BOOL updateConversation = YES;
    if (updateConversation) {
        switch (message.conversationType) {
            case GCConversationTypeGroupChat:
                // 群聊非自己家族不更新
                if (message.conversationId != MWCache.user.family.familyId) updateConversation = NO;
                if (MWCache.globalConfig.hideFamily) updateConversation = NO;
                break;
            case GCConversationTypeChat:
                if (message.conversationId == MWCache.user.userId) updateConversation = NO;
                // 如果是单聊消息，检查推荐视频弹窗
                break;
            default:
                break;
        }
    }
    
    if (updateConversation) {
        // 更新会话相关信息
        GCConversation *conversation = [self getConversationWithId:message.conversationId type:message.conversationType createIfNotExit:YES];
        int badge = 0;
        for (GCMessage *subMsg in messages) {
            badge += subMsg.badge;
        }
        conversation.unreadMessagesCount += badge;
        if (conversation.timestamp < message.timestamp) {
            conversation.timestamp = message.timestamp;
            MWDS_Sync(conversation, timestamp.unreadMessagesCount.latestMessage);
        } else {
            if (badge > 0) MWDS_Sync(conversation, unreadMessagesCount);
        }
        GCLog(@"---badge add : %lld",badge);
        [GCBadgeService addBadge:badge];
    }
    return response;
}


/// 删除一条消息
/// @param msg 消息
/// @param real 是否真删除
/// @param update 是否更新会话
+ (MWResponseModel *)deleteMessage:(GCMessage *)msg real:(BOOL)real updateConversation:(BOOL)update {
    MWResponseModel *response = [MWResponseModel new];
    if (msg.msgId > 0) {
        if (real) {
            response.code = [MessageTable deleteObjectsWhere:GCMessage.msgId == msg.msgId] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
        } else {
            NSLog(@"数据库--更新updateMessage1");
            response.code = [MessageTable updateRowsOnProperty:GCMessage.isDelete withValue:@(YES) where:GCMessage.msgId == msg.msgId] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
        }
    } else {
        response.code = GCResponseCodeInvalidMessage;
        return response;
    }
    if (update && response.code == GCResponseCodeSuccess) {
        // 更新会话相关信息
        GCConversation *conversation = [self getConversationWithId:msg.conversationId type:msg.conversationType createIfNotExit:NO];
        if (!conversation) return response;
//        if (conversation.latestMessage) {
            // 删除消息后，本地还有消息，则更新时间--1.0.10改成没消息则为0
            conversation.timestamp = conversation.latestMessage ? conversation.latestMessage.timestamp : 0;
//        }
        if (msg.badge > 0) {
            // 如果被删除的消息角标大于0，需要更新会话角标
            conversation.unreadMessagesCount -= msg.badge;
            if (conversation.unreadMessagesCount <= 0) {
                conversation.hightMessage = nil;
            }
            if (msg.conversationType == GCConversationTypeChat) {
                GCLog(@"---badge min : %d",msg.badge);
                [GCBadgeService minusBadge:msg.badge];
            } else if (msg.conversationType == GCConversationTypeGroupChat) {
                // 如果家族未开启免打扰，则添加角标
                GCFamilyModel *family = MWCache.user.family;
                if (!family.notDisturb && msg.conversationId == family.familyId) {
                    [GCBadgeService minusBadge:msg.badge];
                    GCLog(@"---badge min : %d",msg.badge);
                }
            }
        }
        MWDS_Sync(conversation, timestamp.unreadMessagesCount.hightMessage.latestMessage);
    }
    // 如果删除的是音视频消息，需要更新通话列表
    if ([msg.content isKindOfClass:GCRtcMessageContent.class]) {
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_UpdateRtcCallList object:nil];
    }
    return response;
}

/// 删除一条消息，假删
+ (MWResponseModel *)deleteMessage:(GCMessage *)msg updateConversation:(BOOL)update {
    return [GCDatabase deleteMessage:msg real:NO updateConversation:update];
}

/// 删除一个会话的所有消息，假删
+ (void)deleteAllMessagesWithConversation:(int64_t)conversationId type:(GCConversationType)type completion:(MWResponseBlock)completion {
    [self deleteAllMessagesWithConversation:conversationId type:type real:NO completion:completion];
}

+ (void)deleteAllMessagesWithConversation:(int64_t)conversationId type:(GCConversationType)type real:(BOOL)real completion:(MWResponseBlock)completion {
    
        MWResponseModel *response = [MWResponseModel new];
        if (conversationId != 0) {
            if (real) {
                response.code = [MessageTable deleteObjectsWhere:GCMessage.conversationId == conversationId  && GCMessage.conversationType == type] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
            } else {
                NSLog(@"数据库--更新updateMessage2");
                response.code = [MessageTable updateRowsOnProperty:GCMessage.isDelete withValue:@(YES) where:GCMessage.conversationId == conversationId  && GCMessage.conversationType == type] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
            }
        } else {
            response.code = GCResponseCodeInvalidConversation;
        }
        GCConversation *conversation = [self getConversationWithId:conversationId type:type createIfNotExit:NO];
        if (conversation) {
            conversation.latestMessage = nil;
            conversation.unreadMessagesCount = 0;
            conversation.hightMessage = nil;
            // --1.0.10改成没消息则为0
            conversation.timestamp = 0;
            MWDS_Sync(conversation, timestamp.unreadMessagesCount.hightMessage.latestMessage);
        }
        if (completion) completion(response);
        if (type == GCConversationTypeChat) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_UpdateRtcCallList object:nil];
            });
        }
    
}


/// 删除同一个会话多条消息
/// @param msgs 消息数组
/// @param real 是否真删
/// @param update 是否更新会话
+ (MWResponseModel *)deleteConversationMessages:(NSArray <GCMessage *>*)msgs real:(BOOL)real updateConversation:(BOOL)update {
    MWResponseModel *response = [MWResponseModel new];
    if (msgs.count > 0) {
        NSMutableArray *ids = [NSMutableArray new];
        for (GCMessage *subMsg in msgs) {
            [ids addObject:@(subMsg.msgId)];
        }
        if (real) {
            response.code = [MessageTable deleteObjectsWhere:GCMessage.msgId.in(ids)] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
        } else {
            NSLog(@"数据库--更新updateMessage3");
            response.code = [MessageTable updateRowsOnProperty:GCMessage.isDelete withValue:@(YES) where:GCMessage.msgId.in(ids)] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
        }
    } else {
        response.code = GCResponseCodeInvalidMessage;
        return response;
    }
    if (update) {
        GCMessage *lastMsg = msgs.lastObject;
        // 更新会话相关信息
        GCConversation *conversation = [self getConversationWithId:lastMsg.conversationId type:lastMsg.conversationType createIfNotExit:NO];
        if (!conversation) return response;
//        if (conversation.latestMessage) {
            // 删除消息后，本地还有消息，则更新时间
            // --1.0.10改成没消息则为0

            conversation.timestamp =  conversation.latestMessage ? conversation.latestMessage.timestamp : 0;
//        }
        
        int badge = 0;
        BOOL hasRtc = NO;
        for (GCMessage *subMsg in msgs) {
            badge += subMsg.badge;
            if ([subMsg.content isKindOfClass:GCRtcMessageContent.class]) hasRtc = YES;
        }
        
        if (badge > 0) {
            // 如果被删除的消息角标大于0，需要更新会话角标
            conversation.unreadMessagesCount -= badge;
            if (conversation.unreadMessagesCount <= 0) {
                conversation.hightMessage = nil;
            }
            if (lastMsg.conversationType == GCConversationTypeChat) {
                GCLog(@"---badge min : %d",badge);
                [GCBadgeService minusBadge:badge];
            } else if (lastMsg.conversationType == GCConversationTypeGroupChat) {
                // 如果家族未开启免打扰，则添加角标
                GCFamilyModel *family = MWCache.user.family;
                if (!family.notDisturb && lastMsg.conversationId == family.familyId) {
                    [GCBadgeService minusBadge:badge];
                    GCLog(@"---badge min : %d",badge);
                }
            }
        }
        MWDS_Sync(conversation, timestamp.unreadMessagesCount.hightMessage.latestMessage);
        if (hasRtc) {
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_UpdateRtcCallList object:nil];
        }
    }
    // 如果删除的是音视频消息，需要更新通话列表
    return response;
}
/// 更新本地的消息
+ (MWResponseModel *)updateMessage:(GCMessage *)message {
    MWResponseModel *response = [MWResponseModel new];
    if (message.msgId <= 0 || message.conversationId == 0) {
        response.code = GCResponseCodeInvalidMessage;
    } else {
        NSLog(@"数据库--更新updateMessage4");
        response.code = [MessageTable updateRowsOnProperties:GCMessage.AllProperties withObject:message where:GCMessage.msgId == message.msgId]  ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
    }
//    GCConversation *conversation = [self getConversationWithId:message.conversationId type:message.conversationType createIfNotExit:NO];
//    if (conversation) {
//        conversation.latestMessage = message;
//        conversation.unreadMessagesCount = 0;
//        MWDS_Sync(conversation, latestMessage.unreadMessagesCount);
//        [self updateConversation:conversation];
//    }
    return response;
}

/// 更新消息的发送状态
+ (MWResponseModel *)updateMessageStatus:(GCMessage *)message {
    MWResponseModel *response = [MWResponseModel new];
    if (message.msgId <= 0 || message.conversationId == 0) {
        response.code = GCResponseCodeInvalidMessage;
    } else {
        NSLog(@"数据库--更新updateMessage5");
        response.code = [MessageTable updateRowsOnProperty:GCMessage.status withValue:@(message.status) where:GCMessage.msgId == message.msgId] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
    }
    return response;
}

/// 更新空投消息的空投状态
+ (MWResponseModel *)updateAirDropStatus:(GCAirDropMessageContent *)content {
    MWResponseModel *response = [MWResponseModel new];
    if (!content.contentId.length) {
        response.code = GCResponseCodeInvalidMessage;
    } else {
        NSLog(@"数据库--更新updateMessage6");
        response.code = [MessageTable updateRowsOnProperty:GCMessage.content withValue:content where:GCMessage.contentId == content.contentId && GCMessage.msgType == GCMessageType_AirDrop] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
    }
    return response;
}

/// 更新消息，更新指定字段
+ (MWResponseModel *)updateMessage:(GCMessage *)message property:(NSString *)property {
    NSLog(@"数据库--更新updateMessage7");
    MWResponseModel *response = [MWResponseModel new];
    if (message.msgId > 0) {
        if ([property isEqualToString:MWProperty(message, content)]) {
            response.code = [MessageTable updateRowsOnProperty:GCMessage.content withValue:message.content where:GCMessage.msgId == message.msgId] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
        } else if ([property isEqualToString:MWProperty(message, displayContent)]) {
            if (message.displayContent.length) {
                response.code = [MessageTable updateRowsOnProperty:GCMessage.displayContent withValue:message.displayContent where:GCMessage.msgId == message.msgId] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
            } else {
                response.code = GCResponseCodeInvalidMessage;
                response.msg = @"更新消息失败，消息displayContent不能为空";
            }
        } else if ([property isEqualToString:MWProperty(message, isBrowsed)]) {
            response.code = [MessageTable updateRowsOnProperty:GCMessage.isBrowsed withValue:@(message.isBrowsed) where:GCMessage.msgId == message.msgId] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
        } else if ([property isEqualToString:MWProperty(message, reviewStatus)]) {
            response.code = [MessageTable updateRowsOnProperty:GCMessage.reviewStatus withValue:@(message.reviewStatus) where:GCMessage.msgId == message.msgId] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
        } else if ([property isEqualToString:MWProperty(message, timestamp)]) {
            response.code = [MessageTable updateRowsOnProperty:GCMessage.timestamp withValue:@(message.timestamp) where:GCMessage.msgId == message.msgId] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
        } else if ([property isEqualToString:MWProperty(message, realPoint)]) {
            response.code = [MessageTable updateRowsOnProperty:GCMessage.realPoint withValue:message.realPoint where:GCMessage.msgId == message.msgId] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
        } else if ([property isEqualToString:MWProperty(message, expireTime)]) {
            response.code = [MessageTable updateRowsOnProperty:GCMessage.expireTime withValue:@(message.expireTime) where:GCMessage.msgId == message.msgId] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
        }
    } else {
        response.code = GCResponseCodeInvalidMessage;
        response.msg = @"更新消息失败，消息id不能为空";
    }
    return response;
}

/// 更新金币消息的过期时间状态
+ (MWResponseModel *)updatePointMessageIfExpired:(int64_t)conversationId {
    MWResponseModel *response = [MWResponseModel new];
    response.code = [MessageTable updateRowsOnProperty:GCMessage.realPoint withValue:@"0" where:GCMessage.conversationId == conversationId && GCMessage.realPoint.isNull() && GCMessage.isDelete == NO && GCMessage.pointNum2 > 0 && GCMessage.pointExpireTime < ServerTimestamp] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
    return response;
}

/// 将消息设置为已读
+ (MWResponseModel *)markMessagesAsRead:(NSArray <NSNumber *> *)msgIds {
    MWResponseModel *response = [MWResponseModel new];
    response.code = [MessageTable updateRowsOnProperty:GCMessage.isRead withValue:@(YES) where:GCMessage.msgId.in(msgIds)] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
    return response;
}

/// 将一个会话的所有未读消息设置为已读，异步
+ (void)markReceivedMessagesAsReadWithConversation:(GCConversation *)conversation completion:(MWResponseBlock)completion {
    
        MWResponseModel *response = [MWResponseModel new];
        if (conversation.conversationId != 0) {
            GCConversation *model = [ConversationTable getOneObjectWhere:GCConversation.conversationId == conversation.conversationId && GCConversation.type == conversation.type];
            if (!model) {
                response.code = GCResponseCodeDataBaseOperationFailed;
            } else {
                response.code = [MessageTable updateRowsOnProperty:GCMessage.isRead withValue:@(YES) where:GCMessage.conversationId == conversation.conversationId && GCMessage.conversationType == conversation.type && GCMessage.isSender == NO] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
                conversation.unreadMessagesCount = 0;
                conversation.hightMessage = nil;
                MWDS_Sync(conversation, unreadMessagesCount.hightMessage);
            }
        } else {
            response.code = GCResponseCodeInvalidConversation;
        }
        if (completion) completion(response);
    
}

/// 将一个会话的某个时间之前的发送的所有未读消息设置为已读（对方已读我发的消息，更新 msg.isRead 字段）
+ (void)markSendMessagesAsReadWithConversation:(GCConversation *)conversation timestamp:(int64_t)timestamp completion:(MWResponseBlock)completion {
    
        MWResponseModel *response = [MWResponseModel new];
        if (conversation.conversationId != 0) {
            response.code = [MessageTable updateRowsOnProperty:GCMessage.isRead withValue:@(YES) where:GCMessage.conversationId == conversation.conversationId && GCMessage.conversationType == conversation.type && GCMessage.isSender == YES && GCMessage.timestamp <= timestamp && GCMessage.isRead == NO] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
        } else {
            response.code = GCResponseCodeInvalidConversation;
        }
        if (completion) completion(response);
    
}

/// 将一个会话的角标清空（更新 msg.badge 字段）
+ (void)clearBadgeForConversation:(GCConversation *)conversation completion:(MWResponseBlock)completion {
    
        MWResponseModel *response = [MWResponseModel new];
        if (conversation.conversationId != 0) {
            GCConversation *model = [ConversationTable getOneObjectWhere:GCConversation.conversationId == conversation.conversationId && GCConversation.type == conversation.type];
            if (!model) {
                response.code = GCResponseCodeDataBaseOperationFailed;
            } else {
                response.code = [MessageTable updateRowsOnProperty:GCMessage.badge withValue:@(0) where:GCMessage.conversationId == conversation.conversationId && GCMessage.conversationType == conversation.type] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
                conversation.unreadMessagesCount = 0;
                conversation.hightMessage = nil;
                MWDS_Sync(conversation, unreadMessagesCount.hightMessage);
            }
        } else {
            response.code = GCResponseCodeInvalidConversation;
        }
        if (completion) completion(response);
    
}

+ (void)setHeartBeatMessageIsBrowserForConversation:(GCConversation *)conversation {
    if (!conversation.conversationId) return;
    [MessageTable updateRowsOnProperty:GCMessage.isBrowsed withValue:@(YES) where:GCMessage.conversationId == conversation.conversationId && GCMessage.conversationType == conversation.type && (GCMessage.contentType == GCSystemContentType_HeartBeat || GCMessage.contentType == GCSystemContentType_Cupid) && GCMessage.isBrowsed == NO];
}

#pragma mark - 用户表
/// 获取一个用户
+ (GCUserModel *)getUserWithId:(int64_t)userId {
    return [UserTable getOneObjectWhere:GCUserModel.userId == userId];
}

/// 获取一批用户
+ (NSArray <GCUserModel *>*)getUsersWithIds:(NSArray *)userIds {
    return [UserTable getObjectsWhere:GCUserModel.userId.in(userIds)];
}


+ (MWResponseModel *)getUsersWithNameKeyword:(NSString *)keyword {
    MWResponseModel *response = [MWResponseModel new];
    if (keyword.length <= 0) {
        response.code = GCResponseCodeInvalidUser;
        return response;
    }

    keyword = [NSString checkDataBaseHaveEscapeWithString:keyword];
    NSString *string = [NSString stringWithFormat:@"%@%@%@%@%@",@"",@"%",keyword,@"",@"%"];
    response.data = [UserTable getObjectsWhere:GCUserModel.isAttention == YES && GCUserModel.isFans == YES && (GCUserModel.remarkName.like(string, @"/") || GCUserModel.nickname.like(string, @"/"))];
    
    response.code = GCResponseCodeSuccess;
    return response;
}

/// 插入一个用户，同步
+ (MWResponseModel *)insertUser:(GCUserModel *)user {
    MWResponseModel *response = [MWResponseModel new];
    if (user.userId <= 0) {
        response.code = GCResponseCodeInvalidUser;
        return response;
    }
    GCUserModel *localUser = [self getUserWithId:user.userId];
    if (localUser) {
        response.code = GCResponseCodeDataBaseInsertFailedAlreadExist;
        response.data = localUser;
        return response;
    }
    response.code = [UserTable insertObject:user] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
    return response;
}

/// 删除一个用户
+ (MWResponseModel *)deleteUser:(int64_t)userId {
    MWResponseModel *response = [MWResponseModel new];
    if (userId > 0) {
        response.code = [UserTable deleteObjectsWhere:GCUserModel.userId == userId] ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
    } else {
        response.code = GCResponseCodeInvalidUser;
    }
    return response;
}

/// 更新用户信息，同步
+ (MWResponseModel *)updateUser:(GCUserModel *)user properties:(NSArray <NSString *>*)properties option:(MWDataSyncOption)option {
    
    MWResponseModel *response = [MWResponseModel new];
    if (user.userId <= 0) {
        response.code = GCResponseCodeInvalidUser;
        return response;
    }
    if ([UserTable insertObject:user]) {
        // 插入数据库的时候更新等级时间
        response.code = GCResponseCodeSuccess;
        return response;
    };
    WCTPropertyList propertyList = [GCUserModel propertyListWithProperties:properties option:option];
    response.code = [UserTable updateRowsOnProperties:propertyList withObject:user where:GCUserModel.userId == user.userId]  ? GCResponseCodeSuccess : GCResponseCodeDataBaseOperationFailed;
    return response;
}

@end


