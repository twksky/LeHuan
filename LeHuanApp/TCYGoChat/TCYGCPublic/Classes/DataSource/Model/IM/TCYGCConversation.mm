//
//  GCConversation.m
//  GCPublic
//
//  Created by alfie on 2022/1/18.
//

#import "TCYGCConversation.h"
#import "Model+WCDB.h"
#import <GCPublic/GCDataBase.h>
#import <GCPublic/GCDataSource.h>
#import <YYModel/YYModel.h>
#import "GCApi+Mine.h"
#import "QX9_GCPlistInfo_MY7.h"
#import "QX9_GCConversationViewController_MY7.h"

@implementation TCYGCConversation

#pragma mark - 构造方法
+ (instancetype)conversationWithId:(int64_t)conversationId type:(GCConversationType)type {
    
    GCConversation *conversation = [GCDatabase getConversationWithId:conversationId type:type createIfNotExit:NO];
    if (!conversation) {
        conversation = [[GCConversation alloc] init];
        conversation.type = type;
        conversation.conversationId = conversationId;
    }
    return conversation;
}

/// 构造会话，将服务端返回的数据转成GCConversation
+ (instancetype)conversationFromServiceData:(NSDictionary *)data {
    GCConversation *conversation = [GCConversation conversationWithId:[data[@"targetId"] longLongValue] type:(GCConversationType)([data[@"type"] intValue])];
    // 这里不能使用服务端的badge，服务端计算的是有问题的，等本地拉完离线后自己计算
//    conversation.unreadMessagesCount = [data[@"badge"] longLongValue];
    conversation.latestMessage = [GCMessage messageFromServiceData:data[@"latestMsg"]];
    return conversation;
}


/// 构造会话，单聊
/// @param user 用户
+ (instancetype)conversationWithUser:(GCUserModel *)user {
    GCConversation *conversation = [GCDatabase getConversationWithId:user.userId type:GCConversationTypeChat createIfNotExit:NO];
    if (!conversation) {
        conversation = [GCConversation new];
        conversation.conversationId = user.userId;
        conversation.type = GCConversationTypeChat;
    }
    conversation.user = user;

    return conversation;
}


- (BOOL)isSystemConversation
{
    if (self.conversationId == GCConversationId_SecretaryId ||
        self.conversationId == GCConversationId_HelperId||
        self.conversationId == MWCache.globalConfig.helper.userId ||
        self.conversationId == MWCache.globalConfig.secretary.userId
        ) {
        
        
        return YES;
    }
    
    return NO;
}

#pragma mark - Getter
/// 最新一条消息
- (GCMessage *)latestMessage {
    if (!_latestMessage) {
        _latestMessage = [GCDatabase getLatestMessageWithConversationId:self.conversationId type:self.type];
        if (!_latestMessage.isRead && _latestMessage.isSender) {
            [NSNotificationCenter.defaultCenter addObserver:_latestMessage selector:@selector(didReceivedMessageReadNotification:) name:GCNotification_DidReceivedReadMessage object:nil];
        }
        if (_latestMessage && self.timestamp < _latestMessage.timestamp) {
            MWSafePerformOnMainThead(^{
                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_ConversationLatestMsgDidChange object:self];
            });
        }
    }
    return _latestMessage;
}

/// 用户数据
- (GCUserModel *)user {
    if (!_user) {
        if (self.type == GCConversationTypeChat) {
            if (self.conversationId == MWCache.globalConfig.helper.userId) {
                _user = MWCache.globalConfig.helper;
            } else if (self.conversationId == MWCache.globalConfig.secretary.userId) {
                _user = MWCache.globalConfig.secretary;
            } else {
                _user = [GCDatabase getUserWithId:self.conversationId];
            }
            if (_user) {
                [userModel153Map setValue:_user forKey:[@(self.conversationId) stringValue]];
            }
            
            if (!_user) {
                
                NSNumber *timekey = [user153Map valueForKey:[@(self.conversationId) stringValue]];
                NSTimeInterval timeValue = [timekey intValue];
                NSTimeInterval currentTimestamp = [[NSDate date] timeIntervalSince1970];
                if (timeValue == 0) {
                    NSLog(@"153-无人");
                    [user153Map setValue:[NSNumber numberWithInt:currentTimestamp] forKey:[@(self.conversationId) stringValue]];
                    
                }else if (currentTimestamp - timeValue >= 60) {
                    NSLog(@"153-超过一分钟，%f",(currentTimestamp - timeValue));
                    [user153Map setValue:[NSNumber numberWithInt:currentTimestamp] forKey:[@(self.conversationId) stringValue]];
                    
                }else {
                    NSLog(@"153-太频繁不能请求");
                    
                    for (NSNumber *obj in user153Map.allKeys) {
                        if (self.conversationId == [obj intValue]) {
                            _user = [userModel153Map valueForKey:[@(self.conversationId) stringValue]];
                            return _user;
                        }
                    }
                }
                // 如果本地数据库也没有，则新建一个模型，然后发起请求，请求结束后通过 MWDS 进行自动更新
                _user = [GCUserModel new];
                _user.userId = self.conversationId;
                [[GCApi new] getUserInfoDetailWithUserId:_user.userId access:NO];
            }
        }
    }
    if (_user) {
        [userModel153Map setValue:_user forKey:[@(self.conversationId) stringValue]];
    }
    return _user;
}

- (GCFamilyModel *)family {
    if (!_family) {
        if (self.type == GCConversationTypeGroupChat) {
            if (self.conversationId == MWCache.user.family.familyId) {
                _family = MWCache.user.family;
            } else {
                _family = [GCFamilyModel new];
                _family.familyId = self.conversationId;
                [[GCApi new] getFamilyInfoWithFamilyId:self.conversationId];
            }
        }
    }
    return _family;
}

/// 主键
- (int64_t)primaryKeyId {
    if (_primaryKeyId == 0) {
        _primaryKeyId = [NSString stringWithFormat:@"%lld%lu", self.conversationId, (unsigned long)self.type].longLongValue;
    }
    return _primaryKeyId;
}


//- (NSURL *)avatarUrl {
//    switch (self.type) {
//        case GCConversationTypeChat: {
//            if (self.user && self.user.avatar.length) {
//                return [NSURL URLWithString:self.user.avatar];
//            }
//        }
//            break;
//        case GCConversationTypeGroupChat: {
//            if (self.family && self.family.avatar.length) {
//                return [NSURL URLWithString:self.user.avatar];
//            }
//        }
//            break;
//        default:
//            break;
//    }
//    return nil;
//}

/// 消息展示
- (NSMutableAttributedString *)displayAttributeText {
    if (!self.latestMessage) return nil;
    
    NSString *displayContent = self.latestMessage.displayContent;
    
    if (!displayContent) displayContent = @"";
    
    if (self.latestMessage.conversationType == GCConversationTypeGroupChat && self.latestMessage.msgType != GCMessageType_System) {
        // 拼接昵称
        if (self.latestMessage.sender.disPlayName.length) {
            displayContent = [NSString stringWithFormat:@"%@：%@",self.latestMessage.sender.disPlayName,displayContent];
        }
    }
    
    NSMutableAttributedString *attributeText = [[NSMutableAttributedString alloc] initWithString:displayContent attributes:@{NSForegroundColorAttributeName : GCColor_Text4, NSFontAttributeName: GCFont_Regular(12)}];
    
    GCMessage *msg = self.hightMessage;

    if (msg) {
        if (msg.atIds.length) {
            NSAttributedString *insertStr = [[NSAttributedString alloc] initWithString:@"[有人@你] " attributes:@{NSForegroundColorAttributeName : GCColor_Red, NSFontAttributeName: GCFont_Regular(12)}];
            [attributeText insertAttributedString:insertStr atIndex:0];
            return attributeText;
        }
        ///以下改成非最后一条不展示红色高亮
//        if (msg.contentType == GCSystemContentType_HeartBeat ||
//            msg.contentType == GCSystemContentType_Cupid) {
////            if (msg.displayContent.length) {
////                displayContent = msg.displayContent;
////                attributeText = [[NSMutableAttributedString alloc] initWithString:displayContent attributes:@{NSForegroundColorAttributeName : GCColor_Text4, NSFontAttributeName: GCFont_Regular(12)}];
////            }
//            if (msg.msgId == self.latestMessage.msgId) {
//                NSRange range = NSMakeRange(0, displayContent.length);
//                if (range.location == 0 && range.length > 0) {
//                    [attributeText setAttributes:@{NSForegroundColorAttributeName : GCColor_Red} range:range];
//                }
//                return attributeText;
//            }
//        }

        switch (msg.msgType) {
            case GCMessageType_Gift: {
                NSAttributedString *insertStr = [[NSAttributedString alloc] initWithString:@"[收到礼物] " attributes:@{NSForegroundColorAttributeName : GCColor_Red, NSFontAttributeName: GCFont_Regular(12)}];
                [attributeText insertAttributedString:insertStr atIndex:0];
                return attributeText;
            }
                break;
            default:
                break;
        }
    }
    
   
   
    
    
    
    
    if ((/*self.latestMessage.contentType == GCSystemContentType_HeartBeat ||*/
        self.latestMessage.contentType == GCSystemContentType_Cupid) && self.latestMessage.isBrowsed == NO && !self.latestMessage.isSender && msg) {//&& msg 同步已读browser
        NSRange range = NSMakeRange(0, displayContent.length);
        if (range.location == 0 && range.length > 0) {
            [attributeText setAttributes:@{NSForegroundColorAttributeName : GCColor_Red} range:range];
        }
        return attributeText;
    }
    
    if ((/*self.latestMessage.contentType == GCSystemContentType_HeartBeat ||*/
        self.latestMessage.source == GCMessageSource_Cupid) && msg) {//&& msg 同步已读browser
        /*
        NSRange range = NSMakeRange(0, displayContent.length);
        if (range.location == 0 && range.length > 0) {
            [attributeText setAttributes:@{NSForegroundColorAttributeName : GCColor_Red} range:range];
        }*/
            
        NSAttributedString *insertStr = [[NSAttributedString alloc] initWithString:@"[爱神牵线]" attributes:@{NSForegroundColorAttributeName : GCColor_Red, NSFontAttributeName: GCFont_Regular(12)}];
        [attributeText insertAttributedString:insertStr atIndex:0];
        return attributeText;
    }


    // 添加搭讪消息
    // 男性用户
    if ((self.latestMessage.source == GCMessageSource_Accost) && !self.latestMessage.isSender) {//&& msg
        NSString *taString = MWCache.user.isMale ? @"她" : @"他";
        NSString *insertS = [NSString stringWithFormat:@"❤[%@搭讪了你]",taString];
        NSAttributedString *insertStr = [[NSAttributedString alloc] initWithString:insertS attributes:@{NSForegroundColorAttributeName : GCColor_Red, NSFontAttributeName: GCFont_Regular(12)}];
        [attributeText insertAttributedString:insertStr atIndex:0];
        return attributeText;
    }
    
    if (MWCache.user.isFemale &&
        !self.latestMessage.isSender &&
        self.latestMessage.style.showBottom &&
        MWCache.userSetting.common.showPoint) {
        
        // 消息还没回复，也没过期，展示红色
        if (!self.latestMessage.realPoint || self.latestMessage.realPoint.length <= 0) {
            NSString *insertS = @"🧧[回复消息赚取积分]";
            NSAttributedString *insertStr = [[NSAttributedString alloc] initWithString:insertS attributes:@{NSForegroundColorAttributeName : GCColor_Red, NSFontAttributeName: GCFont_Regular(12)}];
            [attributeText insertAttributedString:insertStr atIndex:0];
            return attributeText;
        }
        
        // 过期了展示灰色
        if (self.latestMessage.realPoint.floatValue <= 0) {
            NSString *insertS = @"🧧[回复消息赚取积分]";
            NSAttributedString *insertStr = [[NSAttributedString alloc] initWithString:insertS attributes:@{NSForegroundColorAttributeName : GCColor_Text4, NSFontAttributeName: GCFont_Regular(12)}];
            [attributeText insertAttributedString:insertStr atIndex:0];
            return attributeText;
        }
        
        
    }
    
    switch (self.latestMessage.msgType) {
            
            // 音视频消息
        case GCMessageType_RtcVideo:
        case GCMessageType_RtcAudio:
        case GCMessageType_AudioEnergy:
        case GCMessageType_VideoEnergy:
        case GCMessageType_AudioMatch:
        case GCMessageType_VideoMatch:
            return attributeText;
        case GCMessageType_Redpacket: {
            if (self.latestMessage.badge > 0 && !self.latestMessage.isSender && msg) {
                
                NSString *redPacketString = [NSString stringWithFormat:@"[%@红包] ",kAppName];
                NSAttributedString *insertStr = [[NSAttributedString alloc] initWithString:redPacketString attributes:@{NSForegroundColorAttributeName : GCColor_Red, NSFontAttributeName: GCFont_Regular(12)}];
                [attributeText insertAttributedString:insertStr atIndex:0];
                return attributeText;
            }
        }
            break;
        case GCMessageType_Gift: {
            GCGiftMessageContent *content = self.latestMessage.content;
            if (self.latestMessage.conversationType == GCConversationTypeGroupChat && (content.userId == MWCache.user.userId || [content.ids containsObject:@(MWCache.user.userId)]) && self.latestMessage.badge > 0 && !self.latestMessage.isSender && msg) {
                NSAttributedString *insertStr = [[NSAttributedString alloc] initWithString:@"[收到礼物] " attributes:@{NSForegroundColorAttributeName : GCColor_Red, NSFontAttributeName: GCFont_Regular(12)}];
                [attributeText insertAttributedString:insertStr atIndex:0];
            }
        }
            break;
        default: {
            if (self.type == GCConversationTypeChat) {
                if (self.latestMessage.isSender && self.latestMessage.isRead && self.latestMessage.msgType != GCMessageType_System) {
                    NSAttributedString *insertStr = [[NSAttributedString alloc] initWithString:@"[已读] " attributes:@{NSForegroundColorAttributeName : GCColor_Text4, NSFontAttributeName: GCFont_Regular(12)}];
                    [attributeText insertAttributedString:insertStr atIndex:0];
                    return attributeText;
                }
                
            }
            if (self.latestMessage.isSender && self.latestMessage.status == GCMessageStatusFailed) {
                NSAttributedString *insertStr = [[NSAttributedString alloc] initWithString:@"[重发] " attributes:@{NSForegroundColorAttributeName : GCColor_Red, NSFontAttributeName: GCFont_Regular(12)}];
                [attributeText insertAttributedString:insertStr atIndex:0];
                return attributeText;
            }
        }
            break;
    }
    
    
    return attributeText;
}

/// 是否官方会话
- (BOOL)isOfficial {
    return self.conversationId < GCConversationId_Visitor;
}


#pragma mark - Setter
- (void)setConversationId:(int64_t)conversationId {
    if (_conversationId != conversationId) {
        [MWDataSync removeSyncObject:self];
        _conversationId = conversationId;
        [MWDataSync addSyncObject:self];
    }
}

- (void)setType:(GCConversationType)type {
    if (_type != type) {
        [MWDataSync removeSyncObject:self];
        _type = type;
        [MWDataSync addSyncObject:self];
    }
}

//- (int64_t)timestamp {
//    if (_timestamp == 0) {
//        _timestamp = self.latestMessage.timestamp;
//    }
//    return _timestamp;
//}

- (GCMessage *)hightMessage {
    if (!_hightMessage && self.highLMsgId > 0) {
        _hightMessage = [GCDatabase getMessageWithId:self.highLMsgId];
    }
    if (!_hightMessage && _unreadMessagesCount > 0) {
        _hightMessage = [GCDatabase getLastNeedHightLightInConversationListWithConversationId:self.conversationId type:self.type];
    }
    return _hightMessage;
}


- (void)setLatestMessage:(GCMessage *)latestMessage {
    if (_latestMessage.msgId != latestMessage.msgId) {
        _latestMessage = latestMessage;
        if (latestMessage && self.timestamp > latestMessage.timestamp) {
            // 当前时间大于最新消息时间，说明是删除消息，此时才需要更新
            // 如果是新增的消息，在数据库插入消息时已经更新过会话了，这里就不用再更新
            self.timestamp = latestMessage.timestamp;
            MWDS_Sync(self, timestamp);
        }
        
        if (NSThread.isMainThread) {
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_ConversationLatestMsgDidChange object:self];
        } else {
            dispatch_async(dispatch_get_main_queue(), ^{
                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_ConversationLatestMsgDidChange object:self];
            });
        }
    }
}

- (void)setUnreadMessagesCount:(int64_t)unreadMessagesCount {
    if (_unreadMessagesCount != unreadMessagesCount) {
        _unreadMessagesCount = unreadMessagesCount;
#ifdef DEBUG
        if (unreadMessagesCount == 0) {
            NSLog(@"-------------------------- 设置未读0：%@ --------------------------", self.user.nickname);
        }
#endif
    }
    if (unreadMessagesCount == 0 && _highLMsgId > 0) {//清除
        GCMessage *msg = [GCDatabase getMessageWithId:_highLMsgId];
        NSLog(@"-------------------------- 清除highlMsg：%lld, %@ --------------------------", _highLMsgId, msg.content.yy_modelToJSONString);
        _highLMsgId = 0;
        [GCDatabase updateConversation:self properties:@[@"highLMsgId"] option:MWDataSyncOption_Whitelist];
    }
}


/// 判断是否满足未读消息
- (BOOL)satisfyUnreadMsg
{
    // 不需要加入折叠消息
    if(self.conversationId <0 ){
        
        return NO;
    }
    if(self.type != GCConversationTypeChat) {
        
        return NO;
    }
    if(self.isTop) {
        return NO;
    }
    if(self.user.isAttention) {
        
        return NO; // 我关注了对方
    }
    if(self.user.intiLevel.exp > MWCache.globalConfig.showIntimacyN) {
        
        return NO;
    }
    
    if(self.latestMessage == nil) {
        
        return NO;
    }
    
    // 最新一条消息是我发的 ：回复了消息
    if(_latestMessage.fromId == MWCache.user.userId) {
        
        return NO;
    }
   // if(self.latestMessage.isRead) return NO;
    int32_t spaceTime = 12*60*60;
    
//#ifdef DEBUG
//      spaceTime = 5*60;
//#else
//#endif
   
    
    int64_t timestamp = self.timestamp > 9999999999 ? self.timestamp/1000.0 : self.timestamp;
    
    int64_t leftTime = ServerTimestamp/1000 - timestamp;
    
    if(leftTime >spaceTime) {
        
        return YES;
    }
    
    return NO;
}


/// 清密度超过三天没有变化从数据库移除
- (BOOL)needClearLowIntimacyConversion
{
    GCUserLevelModel *intiLevel = self.user.intiLevel;
    if (intiLevel == nil) {
        return NO;
    }
    
    if (self.type != GCConversationTypeChat || [self isOfficial]) {
        return NO;
    }
    
    if (intiLevel.level > 1 || intiLevel.exp >50) {
        return NO;
    }
    int32_t spaceTime = 3*24*60*60;
    #ifdef DEBUG
          spaceTime = 5*60;
    #else
    #endif
    
    if (intiLevel.exp < 50 && intiLevel.clientUpdateTime >0) {
        int64_t spactime =  [NSDate timeInterval] - intiLevel.clientUpdateTime;
        if (spactime > spaceTime*1000) {
            return YES;
        }
        return NO;
    }
    
    return NO;
}


// 是否需要自动置顶
- (BOOL)needAutoTop
{
    //之前没有手动取消过置顶
    // 之前没有置顶过
    // 亲密度等级 > 10
    GCUserLevelModel *intiLevel = self.user.intiLevel;
    if (intiLevel == nil) {
        return NO;
    }
    
    if (!self.manualCancelTop && !self.isTop && intiLevel.level >= 10) {
        
        int32_t spaceTime = 3*24*60*60;
    #ifdef DEBUG
          spaceTime = 2*60;
    #else
    #endif
        // 是否在规定时间内亲密度有无变化
        if (intiLevel.clientUpdateTime > 0) {
            int64_t difftime =  [NSDate timeInterval] -intiLevel.clientUpdateTime;
            if (difftime > spaceTime*1000) {
                return NO;
            }
            return YES;
        }
        
        return YES;
    }
    return NO;
}

// 取消自动置顶
- (BOOL)cancelAutoTop
{
    if (self.type != GCConversationTypeChat || [self isOfficial]) {
        return NO;
    }
    //
    if (self.isTop <= 0) {
        return NO;
    }
    
    GCUserLevelModel *intiLevel = self.user.intiLevel;
    if (intiLevel == nil) {
        return NO;
    }
    
    
    int32_t spaceTime = 3*24*60*60;
#ifdef DEBUG
      spaceTime = 2*60;
#else
#endif
    // 72小时无亲密度增长
    if (intiLevel.clientUpdateTime > 0) {
        int64_t difftime =  [NSDate timeInterval] -intiLevel.clientUpdateTime;
        
        if (difftime > spaceTime*1000) {
            return YES;
        }
        return NO;
    }
    
    return NO;
}

#pragma mark - 数据库

WCDB_IMPLEMENTATION(GCConversation)
WCDB_PRIMARY(GCConversation, primaryKeyId)

WCDB_SYNTHESIZE(GCConversation, primaryKeyId);
WCDB_SYNTHESIZE(GCConversation, conversationId);
WCDB_SYNTHESIZE(GCConversation, type);
WCDB_SYNTHESIZE(GCConversation, unreadMessagesCount);
WCDB_SYNTHESIZE(GCConversation, timestamp);
WCDB_SYNTHESIZE(GCConversation, fetchOfflineTime);
WCDB_SYNTHESIZE(GCConversation, isTop);
WCDB_SYNTHESIZE(GCConversation, highLMsgId);
WCDB_SYNTHESIZE(GCConversation, manualCancelTop);
WCDB_SYNTHESIZE(GCConversation, autoTop);
WCDB_SYNTHESIZE(GCConversation, chatRound);

WCDB_INDEX(GCConversation, "_index", conversationId);
WCDB_INDEX(GCConversation, "_indexType", type)
WCDB_INDEX(GCConversation, "_indexTimestamp", timestamp)
WCDB_INDEX(GCConversation, "_indexFetchOfflineTime", fetchOfflineTime)
WCDB_INDEX(GCConversation, "_indexUnreadMessagesCount", unreadMessagesCount)


WCDB_INDEX(GCConversation, "_indexGetConversation", conversationId)
WCDB_INDEX(GCConversation, "_indexGetConversation", type)


@end
