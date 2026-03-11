//
//  GCMessage.m
//  GCPublic
//
//  Created by alfie on 2022/1/17.
//

#import "TCYGCMessage.h"
#import "Model+WCDB.h"
#import "MWCache+MemoryAndDisk.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "GCDataBase.h"
#import "GCMessage+Logic.h"

@implementation TCYGCMessage

-(int64_t)expireTime{
    if (_expireTime == 0) {
        if ([self.content isKindOfClass:GCImagefenMessageContent.class]) {
            return ((GCImagefenMessageContent *)self.content).expireTime;
        }
    }
    return _expireTime;
}

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"fromId" : @"from",
        @"toId" : @"to",
        @"timestamp" : @"sendTime",
    };
}

+ (NSArray<NSString *> *)modelPropertyBlacklist {
    return @[@"style"];
}


#pragma mark - 构造消息
/// 构造消息实例方法
- (instancetype)initWithConversationType:(GCConversationType)conversationType
                          conversationId:(int64_t)conversationId
                                    from:(int64_t)from
                                      to:(int64_t)to
                                 content:(GCMessageContent *)content {
    
    if (self = [super init]) {
        _conversationType = conversationType;
        _conversationId = conversationId;
        _fromId = from;
        _toId = to;
        _content = content;
        _msgType = content.msgType;
        _contentId = content.contentId;
        if ([content respondsToSelector:@selector(type)]) {
            _contentType = [(GCSystemMessageContent *)content type];
        }
        [self _init];
    }
    return self;
}

/// 构造消息：基础方法
+ (instancetype)messageWithConversationType:(GCConversationType)conversationType conversationId:(int64_t)conversationId from:(int64_t)from to:(int64_t)to content:(GCMessageContent *)content {
    return [[self alloc] initWithConversationType:conversationType conversationId:conversationId from:from to:to content:content];
}

/// 构造消息：发送消息方法
+ (instancetype)sendMessageWithConversationType:(GCConversationType)conversationType conversationId:(int64_t)conversationId content:(GCMessageContent *)content {
    return [self messageWithConversationType:conversationType conversationId:conversationId from:MWCache.user.userId to:conversationId content:content];
}

/// 构造消息：将服务端返回的数据转成GCMessage
+ (instancetype)messageFromServiceData:(id)data {
    NSDictionary *dic = [NSDictionary dictionaryWithJson:data deleteSpecialChar:NO];
    GCMessage *msg = [GCMessage yy_modelWithJSON:dic];
    if (!msg.ext) {
        NSDictionary *ext = [NSDictionary dictionaryWithJson:dic[@"ext"] deleteSpecialChar:NO];
        msg.ext = [GCMessageExt yy_modelWithJSON:ext];
    }
    if (!msg.content) {
        // 解析content
        NSDictionary *content = [NSDictionary dictionaryWithJson:dic[@"content"] deleteSpecialChar:NO];
        GCSystemContentType contentType = (GCSystemContentType)([content[@"type"] intValue]);
        Class contentClass = [GCMessageContent contentClassForMsgType:msg.msgType contentType:contentType];
        msg.contentType = contentType;
        if (msg.msgType == GCMessageType_AudioRoom) {
            if ([NSStringFromClass(contentClass) isEqualToString:@"GCTVMessageContent"]) {
                GCTVMessageContent *tvContent = [contentClass yy_modelWithJSON:content[@"payload"]];
                msg.content = tvContent;
            } else {
                // 解析房间消息的content
                GCRoomMessageContent *roomContent = [contentClass yy_modelWithJSON:content[@"payload"]];
                roomContent.type = contentType;
                msg.content = roomContent ?: [GCRoomMessageContent new];
            }
        } else {
            // 非房间消息的content
            msg.content = [contentClass yy_modelWithJSON:content];
    //        msg.content.msgType = msg.msgType;
            msg.contentId = msg.content.contentId;
            if ([msg.content isKindOfClass:GCSystemMessageContent.class]) {
                GCSystemMessageContent *systemContent = msg.content;
                if (!systemContent.payload) {
                    id payload = [content valueForKey:@"payload"];
                    if ([payload isKindOfClass:NSString.class]) {
                        systemContent.payload = [NSDictionary dictionaryWithJson:payload deleteSpecialChar:NO];
                    } else {
                       systemContent.payload = content;
                    }
                }
            }
            // 卡片信息
            
            /*
            else if([msg.content isKindOfClass:GCMomentCardInfoMessageContent.class]){
                GCSystemMessageContent *systemContent = msg.content;
                if (!systemContent.payload) {
                    id payload = [content valueForKey:@"payload"];
                    if ([payload isKindOfClass:NSString.class]) {
                        systemContent.payload = [NSDictionary dictionaryWithJson:payload deleteSpecialChar:NO];
                    } else {
                       systemContent.payload = content;
                    }
                }
            }
             */
        }
    }
    [msg _init];
    return msg;
}


//// 系统在线通告
+ (instancetype)onlineSystemMessageFromServiceData:(id)data
{
    NSDictionary *dic = [NSDictionary dictionaryWithJson:data deleteSpecialChar:NO];
    GCMessage *msg = [GCMessage yy_modelWithJSON:dic];
    
    if (!msg.content){
        NSDictionary *content = [NSDictionary dictionaryWithJson:dic[@"content"] deleteSpecialChar:NO];
        GCSystemOnlineNoticeMessageContent *msgContent =  [GCSystemOnlineNoticeMessageContent yy_modelWithJSON:content];
        msg.content = msgContent;
        GCLog(@"onlineSystemMessageFromServiceData :%@",msgContent.content)
    }
    return msg;
}


// 解析滚动聊天消息
+ (instancetype)rollChatMessageServiceData:(id)data
{
    NSDictionary *dic = [NSDictionary dictionaryWithJson:data deleteSpecialChar:NO];
    GCMessage *msg = [GCMessage yy_modelWithJSON:dic];
    if (!msg.content){
        NSDictionary *content = [NSDictionary dictionaryWithJson:dic[@"content"] deleteSpecialChar:NO];
        GCUserRollChatModel *chatModel =  [GCUserRollChatModel yy_modelWithJSON:content];
        msg.content = chatModel;
    }
    
    return msg;
}

// 支付成功通知消息
+ (instancetype)nativePaySuccessMessageServiceData:(id)data
{
    NSDictionary *dic = [NSDictionary dictionaryWithJson:data deleteSpecialChar:NO];
    GCMessage *msg = [GCMessage yy_modelWithJSON:dic];
    
    if (!msg.content){
       // NSDictionary *content = [NSDictionary dictionaryWithJson:dic[@"content"] deleteSpecialChar:NO];
        //GCUserRollChatModel *chatModel =  [GCUserRollChatModel yy_modelWithJSON:content];
        //msg.content = chatModel;
    }
    
    return msg;
}

+ (instancetype)rtcCallTimeMessageData:(id)data
{
    NSDictionary *dic = [NSDictionary dictionaryWithJson:data deleteSpecialChar:NO];
    GCMessage *msg = [GCMessage yy_modelWithJSON:dic];



    NSString *dicContent = dic[@"content"];
    if (dicContent) {
        NSDictionary *content = [NSDictionary dictionaryWithJsonNew:dicContent deleteSpecialChar:NO];
        GCRtcCallTimeMessageContent *model =  [GCRtcCallTimeMessageContent yy_modelWithJSON:content];
        msg.content = model;
    }

    return msg;
}




+ (instancetype)rtcMessageFromCache:(id)data
{
    NSDictionary *dic = [NSDictionary dictionaryWithJson:data deleteSpecialChar:NO];
    GCMessage *msg = [GCMessage yy_modelWithJSON:dic];



    NSString *dicContent = dic[@"content"];
    if (dicContent) {
        NSDictionary *content = [NSDictionary dictionaryWithJsonNew:dicContent deleteSpecialChar:NO];
        GCRtcMessageContent *model =  [GCRtcMessageContent yy_modelWithJSON:content];
        msg.content = model;
    }

    return msg;
}

/// previous 需要的字段
- (NSDictionary *)previousNeedParam {
    if (!self.previous) {
        return nil;
    }
    NSMutableDictionary *dic = self.previous.yy_modelToJSONObject;
    NSArray *param = @[@"msgType",@"msgId",@"sendTime",@"source",@"from"];
    for (NSString *key in dic.allKeys.reverseObjectEnumerator) {
        if (![param containsObject:key]) {
            [dic removeObjectForKey:key];
        }
    }
    return dic.copy;
}


#pragma mark - setter
#ifdef DEBUG
- (void)setIsBrowsed:(BOOL)isBrowsed {
    _isBrowsed = isBrowsed;
    if (isBrowsed) {

        MWLog(@"-------------------------- 设置已浏览：%lld --------------------------", self.msgId);
    }
}
#endif
/// 添加数据同步
- (void)setMsgId:(int64_t)msgId {
    if (_msgId != msgId) {
        [MWDataSync removeSyncObject:self];
        _msgId = msgId;
        [MWDataSync addSyncObject:self];
    }
}

/// 监听content变化
- (void)setContent:(GCMessageContent *)content {
    if (_content != content) {
        if (content) {
            NSDictionary *contentDic = content.yy_modelToJSONObject;
            Class contentClass = [GCMessageContent contentClassForMsgType:self.msgType contentType:(GCSystemContentType)([contentDic[@"type"] intValue])];
            if (![content isKindOfClass:contentClass] && [content isKindOfClass:GCSystemMessageContent.class]) {
                //低版本升级高版本，systemcontent -> 最新content
                content = [contentClass yy_modelWithJSON:contentDic[@"payload"]];
                [self updateOldVersionMsgContent:content];
            } else {
                [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(messageContentDidChangeNotification:) name:GCNotification_MessageContentDidChange object:content];
            }
        } else {
            [NSNotificationCenter.defaultCenter removeObserver:self name:GCNotification_MessageContentDidChange object:_content];
        }
        _content = content;
    }
}

//-(void)setExpireTime:(int64_t)expireTime{
//    _expireTime = expireTime;
//    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(messageDidChangeNotification:) name:GCNotification_MessageDidChange object:nil];
//}

-(void)setMsgType:(GCMessageType)msgType{
    _msgType = msgType;
    if (msgType == GCMessageType_Image_fen) {
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(messageDidChangeNotification:) name:GCNotification_MessageDidChange object:nil];
    }
}


///低版本升级高版本，systemcontent -> 最新content ,放 logic
- (void)updateOldVersionMsgContent:(GCMessageContent *)content {

    if (self.msgType == GCMessageType_GiftNew) {
        GCGiftMessageContent *giftContent = (GCGiftMessageContent *)content;
        GCGiftModel *sendGift = [GCGiftModel yy_modelWithJSON:giftContent.gift];
        int timeAppend = 0;
        for (GCGiftMicUser *micUser in giftContent.micUsers) {
            timeAppend ++;
            if (sendGift.type == GCGiftTypeBindBox) {
                sendGift.realGift = micUser.gift;
            }
            GCGiftMessageContent *contentSub = (GCGiftMessageContent *)[GCMessageContent contentWithGiftModel:sendGift count:giftContent.num rank:giftContent.rank userId:micUser.userId comment:giftContent.comment combo:giftContent.combo];
            contentSub.ids = giftContent.ids;
            contentSub.micUsers = giftContent.micUsers;
            GCMessage *message = [GCMessage messageWithConversationType:self.conversationType conversationId:self.conversationId from:self.fromId to:self.toId content:contentSub];
            message.timestamp = self.timestamp + timeAppend;
            [GCDatabase insertMessage:message updateConversation:YES];
            dispatch_async(dispatch_get_main_queue(), ^{
                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedChatMessage object:message];
            });
        }
        [GCDatabase deleteMessage:self updateConversation:NO];
    } else {
        self.displayContent = nil;
        [self displayContent];///刷新display
        [GCDatabase updateMessage:self property:@"displayContent"];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(messageContentDidChangeNotification:) name:GCNotification_MessageContentDidChange object:content];
    }
}


/*
- (void)setPointExpireTime:(int64_t)pointExpireTime
{
    
}*/


#pragma mark - Getter
/// 获取消息发送方
- (GCUserModel *)sender {
    if (!_sender) {
        if (self.isSender) {
            _sender = MWCache.user;
        } else {
            if (self.fromId == MWCache.globalConfig.helper.userId) {
                _sender = MWCache.globalConfig.helper;
            } else if (self.fromId == MWCache.globalConfig.secretary.userId) {
                _sender = MWCache.globalConfig.secretary;
            } else {
                _sender = [GCDatabase getUserWithId:self.fromId];
            }
            if (!_sender) {
                // 如果本地数据库也没有，则新建一个模型，然后发起请求，请求结束后通过 MWDS 进行自动更新
                _sender = [GCUserModel new];
                _sender.userId = self.fromId;
                [[GCApi new] getUserInfoDetailWithUserId:self.fromId access:NO];
            }
        }
    }
    return _sender;
}

/// 单聊中对方的用户信息，从User数据库中懒加载获取
- (GCUserModel *)remoteUser {
    if (self.conversationType != GCConversationTypeChat) return nil;
    if (!self.isSender) return self.sender;
    if (!_remoteUser) {
        if (self.toId == MWCache.globalConfig.helper.userId) {
            _remoteUser = MWCache.globalConfig.helper;
        } else if (self.toId == MWCache.globalConfig.secretary.userId) {
            _remoteUser = MWCache.globalConfig.secretary;
        } else {
            _remoteUser = [GCDatabase getUserWithId:self.toId];
        }
        if (!_remoteUser) {
            // 如果本地数据库也没有，则新建一个模型，然后发起请求，请求结束后通过 MWDS 进行自动更新
            _remoteUser = [GCUserModel new];
            _remoteUser.userId = self.toId;
            [[GCApi new] getUserInfoDetailWithUserId:self.toId access:NO];
        }
    }
    return _remoteUser;
}

/// Cell的UI样式
- (GCMessageStyle *)style {
    if (!_style) {
        _style = [GCMessageStyle styleWithMsg:self];
    }
    return _style;
}

/// 消息时间
- (int64_t)timestamp {
    if (_timestamp == 0) {
        _timestamp = ServerTimestamp;
    }
    return _timestamp;
}

/// 拼接id
- (int)append_id {
    static int append_id = 0;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        if (append_id == 0) {
           append_id = (arc4random() % 8999) + 1000;
        }
    });
    append_id ++;
    if (append_id > 9999) append_id = 1000;
    return append_id;
}

/// 消息id
- (int64_t)msgId {
    if (_msgId <= 0) {
        _msgId = [[NSString stringWithFormat:@"%lld%d", self.timestamp, self.append_id] longLongValue];
    }
    return _msgId;
}

/// 会话Id
- (int64_t)conversationId {
    if (_conversationId == 0) {
        if (self.isSender) {
            _conversationId = self.toId;
        } else {
            _conversationId = (_conversationType == GCConversationTypeChat) ? _fromId : _toId;
        }
    }
    return _conversationId;
}

/// 主键
- (int64_t)primaryKeyId {
    if (_primaryKeyId == 0) {
        if (self.msgId < 9999999999999) {
            _primaryKeyId = [[NSString stringWithFormat:@"%lld%d", self.msgId, self.append_id] longLongValue];
        } else {
            _primaryKeyId =  self.msgId;
        }
    }
    return _primaryKeyId;
}

/// 消息是否能撤回
- (BOOL)recallEnable {
    if (!self.isSender) return NO;
    if (self.conversationType != GCConversationTypeChat)return NO;
    if (self.status != GCMessageStatusSuccess) return NO;
    return ServerTimestamp - self.timestamp <= GCKey_RecallEnableDuration; // 2分钟可撤回
}

/// 当前消息类型回复后能否获得金币
- (BOOL)pointReplyValid {
    if (!self.isSender) return NO;
    return self.msgType == GCMessageType_Text || self.msgType == GCMessageType_Image || self.msgType == GCMessageType_Image_fen || self.msgType == GCMessageType_Voice || self.msgType == GCMessageType_Video;
}

/// 内容展示
- (NSString *)displayContent {
    if (!_displayContent) {
        switch (self.msgType) {
                
                // 文本消息
            case GCMessageType_Text:{
                GCTextMessageContent *body = self.content;
                _displayContent = body.text;//展示一行，超出 ...
            }
                break;
                
                // 图片
            case GCMessageType_Image: {
                _displayContent = @"[图片]";
            }
                break;
            case GCMessageType_Image_fen: {
                _displayContent = @"[图片]";
            }
                break;
            case GCMessageType_wish: {
                _displayContent = @"[心愿单]";
            }
                break;
                
            case GCMessageType_levelup: {
                _displayContent = @"[亲密度升级]";
            }
                break;
                
                // 语音
            case GCMessageType_Voice: {
                _displayContent = @"[语音]";
            }
                break;
                
                // 视频
            case GCMessageType_Video: {
                _displayContent = @"[小视频]";
            }
                break;
                
                // @ 消息
            case GCMessageType_At: {
                GCATMessageContent *content = self.content;
                _displayContent = content.text;
            }
                break;
                // 回复消息
            case GCMessageType_Reply: {
                GCReplyMessageContent *body = self.content;
                if (body.replyType == GCMessageType_Text ||
                    body.replyType == GCMessageType_At) {
                    GCTextMessageContent *bodyShow = [GCTextMessageContent yy_modelWithJSON:body.replyContent];
                    _displayContent = bodyShow.text;
                } else {
                    _displayContent = @"";
                }
            }
                break;
                
                // 红包消息
            case GCMessageType_Redpacket: {
                GCRedPacketMessageContent *body = self.content;
                if (self.isSender) {
                    _displayContent = @"[送出了一个红包]";
                } else {
                    _displayContent = [NSString stringWithFormat:@"%@",body.attach];
                }
            }
                break;
                
                // 礼物消息
            case GCMessageType_Gift: {
                GCGiftMessageContent *content = self.content;
                GCGiftModel *giftModel = [GCGiftModel yy_modelWithJSON:content.gift];

                if (self.conversationType == GCConversationTypeChat) {
                    _displayContent = self.isSender ? [NSString stringWithFormat:@"送出了[%@]",giftModel.name] : @"[对方发来礼物]";
                } else {
                    _displayContent = [NSString stringWithFormat:@"送出了[%@]",giftModel.name];
                }
            }
                break;
                
                // 问答消息
            case GCMessageType_QuestionAnswer: {
                GCQuestionAnswerMessageContent *body = self.content;
//                if (body.isQuestion) {
//                    _displayContent = body.desc;
//                } else {
//                    _displayContent = body.answerString;
//                }
                _displayContent = body.desc;
                if (!_displayContent)  _displayContent = @"";

            }
                break;
                
                // 语音通话消息
            case GCMessageType_RtcAudio:
            case GCMessageType_AudioEnergy:
                _displayContent = @"[语音通话]";
                break;
                
                // 视频通话消息
            case GCMessageType_RtcVideo:
            case GCMessageType_VideoEnergy:
                _displayContent = @"[视频通话]";
                break;
                
                // 音视频通话邀请消息
            case GCMessageType_RtcInvite: {
                GCRtcInviteMessageContent *content = self.content;
                _displayContent = content.callType == GCCallTypeVideo ? @"邀请你视频通话" : @"邀请你语音通话";
            }
                break;
                // 邀请家族消息
            case GCMessageType_FamilyInvite: {
                GCFamilyInviteMessageContent *content = self.content;
                _displayContent = [NSString stringWithFormat:@"邀请你加入家族：%@", content.name];
            }
                break;
                
               // 家族语聊房邀请消息
            case GCMessageType_InviteFriendJoinRoom: {
                GCAudioRoomInviteMessageContent *content = self.content;
                _displayContent = [NSString stringWithFormat:@"邀请你加入语聊房：%@", content.name];
            }
                break;
                
                // 娱乐语聊房邀请消息
            case GCMessageType_InviteFriendJoinPlayRoom: {
                GCAudioRoomInviteMessageContent *content = self.content;
                _displayContent = content.mode == GCRoomModeAuction ? [NSString stringWithFormat:@"邀请你加入关系拍拍:%@",content.name] : [NSString stringWithFormat:@"邀请你加入心动交友:%@",content.name];
            }
                break;

                // 动态私信消息
            case GCMessageType_Moment: {
                GCMomentMessageContent *content = self.content;
                _displayContent = content.text;
            }
                break;
                
                // 赠送贵族消息
            case GCMessageType_PresentNobel: {
                GCPresentNobelMessageContent *content = self.content;
                _displayContent = content.title;
            }
                break;
                
                // 空投消息
            case GCMessageType_AirDrop:
//                if (self.isSender) {
//                    _displayContent = [NSString stringWithFormat:@"%@：我召唤了空投", self.sender.disPlayName];
//                } else {
                    _displayContent = @"我召唤了空投";
//                }
                break;
            case GCMessageType_Dice:
                _displayContent = @"[骰子]";
                break;
            case GCMessageType_FingerGuessing:
                _displayContent = @"[猜拳]";
                break;
                
                // 系统消息
            case GCMessageType_System:
            case GCMessageType_System1000:
            case GCMessageType_System10001:
            {
                GCSystemMessageContent *content = self.content;
//                if (content.type == GCSystemContentType_HeartBeat && !self.isSender) {
//                    _displayContent = @"[对方向你搭讪]";
//                } else
                
                if (content.type == GCSystemContentType_Cupid && !self.isSender) {
                    if (MWCache.user.gender == GCGenderTypeMale) {
                        _displayContent = @"[爱神牵线]";
                    } else {
                        _displayContent = @"[回消息得红包]";
                    }
                } else {
                    _displayContent = content.text;
                }
                
            }
                break;
            case GCMessageType_Assistant: {
                GCAssistantMessageContent *content = self.content;
                if ([content.title containsString:@"[nickname]"]) {
                    _displayContent = nil;
                } else {
                    _displayContent = content.title;
                }
            }
                break;
                // 谁看过我
            case GCMessageType_MineLookMe: {
                GCSystemMessageContent *content = self.content;
                NSString *city = content.payload[@"city"];
                if (city.length) {
                    city = [NSString stringWithFormat:@"%@|",city];
                }else{
                    city = @"";
                }
                NSString *age = content.payload[@"age"] ?: @"";
                _displayContent = [NSString stringWithFormat:@"最近一人，%@%@", city, age];
            }
                break;
                
            case GCMessageType_ReceivedMessageRead: {
                _displayContent = @"收到一条系统消息";
                break;
            }
            default:
                _displayContent = GCKey_UnsupportMsg;
                break;
        }
    }
    return _displayContent;
}

- (NSString *)atIds {
    if (!_atIds) {
        switch (self.msgType) {
            case GCMessageType_At: {
                GCATMessageContent *content = self.content;
                _atIds = content.memberId;
            }
                break;
            case GCMessageType_Reply: {
                GCReplyMessageContent *content = self.content;
                if (content.replyType == GCMessageType_At) {
                    _atIds = content.atId;
                }
            }
                break;
                
            default:
                break;
        }
    }
    return _atIds;
}

/// 房间消息展示富文本
- (NSMutableAttributedString *)displayRoomContent {
    if (!_displayRoomContent) {
        _displayRoomContent = self.makeRoomAttributeString;
    }
    return _displayRoomContent;
}

#pragma mark - 通知
/// 收到消息已读通知
- (void)didReceivedMessageReadNotification:(NSNotification *)notification {
    GCMessage *msg = notification.object;
    if (!self.isRead && self.conversationId == msg.conversationId && self.conversationType == msg.conversationType) {
        GCReadMessageContent *content = msg.content;
        if (self.timestamp <= content.timestamp) {
            dispatch_async(dispatch_get_main_queue(), ^{
                self.isRead = YES;
            });
        }
    }
}

/// content变化通知
- (void)messageContentDidChangeNotification:(NSNotification *)notification {
    GCMessageContent *content = notification.object;
    if (self.content == content) {
        self.content = content;
        [GCDatabase updateMessage:self property:@"content"];
    }
    //刷新
//    GCNotification_MessagereloadTableView
    dispatch_async(dispatch_get_main_queue(), ^{
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_MessagereloadTableView object:self];
    });
}
/// msg变化通知
- (void)messageDidChangeNotification:(NSNotification *)notification {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        GCMessage *msg = notification.object;
        msg.showCellTime = self.showCellTime;
        if (self.msgId == msg.msgId) {
            self.expireTime = msg.expireTime;
            MWDS_Sync(msg, expireTime);
            [GCDatabase updateMessage:self property:@"expireTime"];
            //刷新
            NSLog(@"XXXXXXXexpireTime-%lld",msg.expireTime);
        //    GCNotification_MessagereloadTableView
            dispatch_async(dispatch_get_main_queue(), ^{
                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_MessagereloadTableView object:self];
            });
        }
    });
}


#pragma mark - 数据库
WCDB_IMPLEMENTATION(GCMessage)
WCDB_PRIMARY(GCMessage, primaryKeyId)

WCDB_SYNTHESIZE(GCMessage, primaryKeyId);
WCDB_SYNTHESIZE(GCMessage, msgId);
WCDB_SYNTHESIZE(GCMessage, contentId);
WCDB_SYNTHESIZE(GCMessage, timestamp);
WCDB_SYNTHESIZE(GCMessage, msgType);
WCDB_SYNTHESIZE(GCMessage, fromId);
WCDB_SYNTHESIZE(GCMessage, toId);
WCDB_SYNTHESIZE(GCMessage, conversationId);
WCDB_SYNTHESIZE(GCMessage, conversationType);
WCDB_SYNTHESIZE(GCMessage, badge);
WCDB_SYNTHESIZE(GCMessage, isRead);
WCDB_SYNTHESIZE(GCMessage, status);
WCDB_SYNTHESIZE(GCMessage, reviewStatus);
WCDB_SYNTHESIZE(GCMessage, coinStatus);
WCDB_SYNTHESIZE(GCMessage, coinNum);
WCDB_SYNTHESIZE(GCMessage, pointNum);
WCDB_SYNTHESIZE(GCMessage, pointNum2);
WCDB_SYNTHESIZE(GCMessage, realPoint);
WCDB_SYNTHESIZE(GCMessage, pointExpireTime);
WCDB_SYNTHESIZE(GCMessage, expireTime);
WCDB_SYNTHESIZE(GCMessage, isSender);
WCDB_SYNTHESIZE(GCMessage, isDelete);
WCDB_SYNTHESIZE(GCMessage, latestMsgEnable);
WCDB_SYNTHESIZE(GCMessage, displayMsgEnable);
WCDB_SYNTHESIZE(GCMessage, content);
WCDB_SYNTHESIZE(GCMessage, contentType);
WCDB_SYNTHESIZE(GCMessage, displayContent);
WCDB_SYNTHESIZE(GCMessage, isBrowsed);
WCDB_SYNTHESIZE(GCMessage, atIds);
WCDB_SYNTHESIZE(GCMessage, source);



WCDB_INDEX(GCMessage, "_index", msgId);
WCDB_INDEX(GCMessage, "_indexContentId", contentId);
WCDB_INDEX(GCMessage, "_indexTimestamp", timestamp);
WCDB_INDEX(GCMessage, "_indexMsgType", msgType);
WCDB_INDEX(GCMessage, "_indexFromId", fromId);
WCDB_INDEX(GCMessage, "_indexToId", toId);
WCDB_INDEX(GCMessage, "_indexConversationId", conversationId);
WCDB_INDEX(GCMessage, "_indexConversationType", conversationType);
WCDB_INDEX(GCMessage, "_indexBadge", badge);
WCDB_INDEX(GCMessage, "_indexIsRead", isRead);
WCDB_INDEX(GCMessage, "_indexStatus", status);
WCDB_INDEX(GCMessage, "_indexReviewStatus", reviewStatus);
WCDB_INDEX(GCMessage, "_indexIsSender", isSender);
WCDB_INDEX(GCMessage, "_indexIsDelete", isDelete);
WCDB_INDEX(GCMessage, "_indexIsLatestMsgEnable", latestMsgEnable);
WCDB_INDEX(GCMessage, "_indexDisplayMsgEnable", displayMsgEnable);
WCDB_INDEX(GCMessage, "_indexCoinStatus", coinStatus);
WCDB_INDEX(GCMessage, "_indexPointNum2", pointNum2);
WCDB_INDEX(GCMessage, "_indexRealPoint", realPoint);
WCDB_INDEX(GCMessage, "_indexPointExpireTime", pointExpireTime);
WCDB_INDEX(GCMessage, "_indexExpireTime", expireTime);

WCDB_INDEX(GCMessage, "_indexLastMessage", conversationId);
WCDB_INDEX(GCMessage, "_indexLastMessage", conversationType);
WCDB_INDEX(GCMessage, "_indexLastMessage", isDelete);
WCDB_INDEX(GCMessage, "_indexLastMessage", latestMsgEnable);
WCDB_INDEX_DESC(GCMessage, "_indexLastMessage", timestamp);

WCDB_INDEX(GCMessage, "_indexGetMsgAndFrom", msgId);
WCDB_INDEX(GCMessage, "_indexGetMsgAndFrom", fromId);


@end
