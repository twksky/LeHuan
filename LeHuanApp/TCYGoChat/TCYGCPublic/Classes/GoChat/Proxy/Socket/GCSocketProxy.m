//
//  GCSocketProxy.m
//  GCPublic
//
//  Created by alfie on 2022/1/18.
//

#import "GCSocketProxy.h"
#import "GCPublic.h"
#import "GCDataSource.h"
#import "GCApi+Login.h"
#import "GCApi+Public.h"
#import "GCOssModel.h"
#import "GCDatabase.h"
#import "GCModuleService.h"
#import "GCApi+Gift.h"
#import "GoChat.h"
#import "NSDate+Extension.h"
#import "GCGiftModel.h"


@implementation GCSocketProxy

#pragma mark - Getter
/// 单例
+ (instancetype)shareProxy {
    static GCSocketProxy *_proxy;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _proxy = GCSocketProxy.new;
        _proxy.msgProxy = GCMessageProxy.new;
    });
    return _proxy;
}


#pragma mark - ☀️☀️☀️GCSocketClientDelegate
#pragma mark - 🌺🌺🌺连接状态变化
- (void)connectionStateDidChange:(GCConnectionState)state {
    
    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_SocketConnectionStateDidChange object:@(state)];

    switch (state) {
            // 连接成功
        case GCConnectionStateConnected: {
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_SocketDidConnected object:nil];
            [GCApi eventReportPresetProperties];
        }
            break;

            // 登录认证成功，开始拉取离线会话 或 同步会话消息
        case GCConnectionStateLoggedIn: {
            MWCache.isReconnect = YES;
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_SocketLoggedIn object:nil];
            // 获取Oss配置
            if (!MWCache.ossConfig.isUpdateSuccess) {
                [GCApi.new getOssConfig];
            }
            // 获取全局配置
            if (!MWCache.globalConfig.isUpdateSuccess) {
                [[[GCApi.new makeDataClass:GCGlobalConfigModel.class] makeSuccessHandler:^(MWResponseModel *response) {
//                    if (MWCache.globalConfig.helper) {
//                        [GCDatabase getConversationWithId:MWCache.globalConfig.helper.userId type:GCConversationTypeChat createIfNotExit:YES];
//                    }
//                    if (MWCache.globalConfig.secretary) {
//                        [GCDatabase getConversationWithId:MWCache.globalConfig.secretary.userId type:GCConversationTypeChat createIfNotExit:YES];
//                    }
                    [GCApi.new getAssistantMessageList];

                }] getGlobalConfig];
            } else {
                [GCApi.new getAssistantMessageList];
            }
            // 电视墙信息下载（需求更改，由H5自己下载，客户端下载传输H5接收资源很慢，可能是文件数据量大吧）
//            [GCApi.new downloadTVWallResourceCompletionHandler:^(NSMutableArray<GCHomeTVFileModel *> *filesArr) {
//                // 通知
//                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_TVWallDownloadSuccess object:nil];
//            }];
            // 获取用户信息
            if (!MWCache.user.isUpdateSuccess) {
                [GCApi.new getUserInfoDetailWithUserId:MWCache.user.userId access:NO];
            }
            //获取好友
            [GCApi getFriendLoginSuccess];
            // 获取用户设置
            [GCApi.new getUserSetting];
            // 拉取离线会话
            [GoChat.offlineService fetchOfflineConversations];
            
            // 从服务端获取rtc时间
            [GoChat.offlineService fetchRtcCalltime];
            
            [GoChat.timerService startReportCupidMatch];
            // 检查设备指纹
            [GoChat.globalService authDeviceToken];
        }
            break;
        case GCConnectionStateDisconnected : {
            [GoChat.timerService stopReportCupidMatch];
        }

        default:
            break;
    }
}


#pragma mark - 🌺🌺🌺登录相关
/// 收到需要重新登录通知
- (void)didReceivedNeedsLoginResponse {
    // 切换页面，注意判断当前页面，不要重复跳转到登录页
    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_NeedsLogin object:nil];
    MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"登录失效" msg:@"请重新登录" leftTitle:nil leftAction:nil rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
        [GCModuleService logout];
    } hideWhenTouchOutside:NO];
    
    maker.alerterId = GCAlerterId_NeedsLogin;
    maker.level = GCAlerterLevel_NeedsLogin;
    [MWAlerter alertMaker:maker];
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
    [[[UIApplication sharedApplication] keyWindow] endEditing:YES];// 关闭键盘
    MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"其他设备登录" msg:[NSString stringWithFormat:@"你的账号已于 %@ 在另一台设备登录。",loginTimeStr] leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
        [GCModuleService logout];
    } hideWhenTouchOutside:NO];
    
    maker.alerterId = GCAlerterId_NeedsLogin;
    maker.level = GCAlerterLevel_NeedsLogin;
    [MWAlerter alertMaker:maker];
}



//- (void)didReceivedKickedOffResponse:(NSDictionary *)bodyDic
//{
//    NSString *content = nil;
//    if (bodyDic[@"content"]) {
//        content = bodyDic[@"content"];
//    }
//    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_NeedsLogin object:nil];
//    [[[UIApplication sharedApplication] keyWindow] endEditing:YES];// 关闭键盘
//    MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"登录失效" msg:content ?:@"您的设备在其他地方登录" leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
//        [GCModuleService logout];
//    } hideWhenTouchOutside:NO];
//    maker.alerterId = GCAlerterId_NeedsLoginKickedOff;
//    maker.level = GCAlerterLevel_NeedsLoginKickedOff;
//    [MWAlerter alertMaker:maker];
//}


#pragma mark - 🌺🌺🌺收到消息（线上和离线），进行消息事件分发，消息部分由MessageProxy处理
/// 返回是否在聊天页面展示消息（需要过滤重复消息以及部分不需要展示的通知消息）
- (BOOL)didReceivedMessage:(GCMessage *)msg isOffline:(BOOL)isOffline {
    msg.status = GCMessageStatusSuccess;
    if (msg.shouldSaveToDatabase) {
        if (msg.contentType == GCSystemContentType_JoinFamily) {
            GCSystemMessageContent *content = msg.content;
            GCUserModel * joinUser = [GCUserModel yy_modelWithJSON:content.payload];
            if (joinUser.userId == MWCache.user.userId) {
                return NO;
            }
        }
        // 音视频通话这里不用插入数据库
        switch (msg.msgType) {
            case GCMessageType_RtcAudio:
            case GCMessageType_RtcVideo:
            case GCMessageType_AudioEnergy:
            case GCMessageType_VideoEnergy:
                break;
            case GCMessageType_GiftNew: {
                GCGiftMessageContent *content = msg.content;
                GCGiftModel *sendGift = [GCGiftModel yy_modelWithJSON:content.gift];
                int timeAppend = 0;
                for (GCGiftMicUser *micUser in content.micUsers) {
                    timeAppend ++;
                    if (sendGift.type == GCGiftTypeBindBox) {
                        sendGift.realGift = micUser.gift;
                    }
                    GCGiftMessageContent *contentSub = (GCGiftMessageContent *)[GCMessageContent contentWithGiftModel:sendGift count:content.num rank:content.rank userId:micUser.userId comment:content.comment combo:content.combo];
                    contentSub.ids = content.ids;
                    contentSub.micUsers = content.micUsers;
                    GCMessage *message = [GCMessage messageWithConversationType:msg.conversationType conversationId:msg.conversationId from:msg.fromId to:msg.toId content:contentSub];
                    message.timestamp = msg.timestamp + timeAppend;
                    [self didReceivedMessage:message isOffline:isOffline];
                }
            }
                return NO;
            case GCMessageType_Assistant: {
                GCAssistantMessageContent *content = msg.content;
                if (content.status == GCAssistantStatus_Recall) {
                    GCMessage *msgDb = [GCDatabase getMessageWithContentId:content.contentId msgType:GCMessageType_Assistant];
                    if (msgDb) [GCDatabase deleteMessage:msgDb real:YES updateConversation:YES];
                    return NO;
                } else {
                    MWResponseModel *response = [GCDatabase insertMessage:msg updateConversation:!isOffline];
                    if (response.code == GCResponseCodeDataBaseInsertFailedAlreadExist) return NO;
                }
            }
                break;
            default: {
                MWResponseModel *response = [GCDatabase insertMessage:msg updateConversation:!isOffline];
                if (response.code == GCResponseCodeDataBaseInsertFailedAlreadExist) return NO;
            }
                break;
        }
    }
    
    // 离线消息&&不是自己发的
    if (!isOffline && !msg.isSender) {
        // 更新角标
        if (msg.badge > 0) {
            if (msg.conversationType == GCConversationTypeChat) {
                GCLog(@"---badge add : %d",msg.badge);
                [GCBadgeService addBadge:msg.badge];
            } else if (msg.conversationType == GCConversationTypeGroupChat) {
                // 如果家族未开启免打扰，则添加角标
                GCFamilyModel *family = MWCache.user.family;
                if (!family.notDisturb && msg.conversationId == family.familyId) {
                    [GCBadgeService addBadge:msg.badge];
                    GCLog(@"---badge add : %d",msg.badge);
                }
            }
        }
        // 在线消息，发送本地推送或应用内推送
        dispatch_async(dispatch_get_main_queue(), ^{
            [GoChat.pushProxy pushLocalNotificationWithReceivedMsg:msg];
        });
    }
    
    switch (msg.msgType) {
            
            // 拉黑通知
        case GCMessageType_ReceivedBlackListOperation: {
            [self.msgProxy didReceivedBlockNotify:msg];
        }
            break;

            // 收到对方撤回消息
        case GCMessageType_ReceivedRecallMessage: {
            if (msg.isSender) return NO;
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.msgProxy didReceivedRecallMessage:msg];
            });
        }
            break;

            // 收到对方已读消息
        case GCMessageType_ReceivedMessageRead: {
            [self.msgProxy didReceivedMessageRead:msg];
            break;
        }
        
            // 1000系统消息（小助手、小秘书）
        case GCMessageType_System1000: {
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.msgProxy didReceivedChatMessage:msg isOffline:isOffline];
            });
        }
            break;

            // 亲密度变化通知
        case GCMessageType_ReceivedIntimacyUpdate: {
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.msgProxy didReceivedMessageUpdateIntimacy:msg];
            });
            break;
        }
            
            
            // 10000系统消息（不展示UI的系统通知）
        case GCMessageType_System10000: {
            dispatch_async(dispatch_get_main_queue(), ^{
                [self didReceivedSystem10000Message:msg isOffline:isOffline];
            });
            break;
        }
            
        case GCMessageType_System10002:{
            dispatch_async(dispatch_get_main_queue(), ^{
//                [self.msgProxy didReceivedMessageUpdateIntimacy:msg];
                [self didReceivedSystem10002Message:msg isOffline:isOffline];
                
            });
            break;
        }
            
    
            
            // 音视频异常通知
        case GCMessageType_RtcNotify: {
            dispatch_async(dispatch_get_main_queue(), ^{
                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedRtcException object:msg];
            });
        }
            break;
            
            // 收到音视频消息
        case GCMessageType_RtcAudio:
        case GCMessageType_RtcVideo:
        case GCMessageType_AudioMatch:
        case GCMessageType_VideoMatch:
        case GCMessageType_AudioEnergy:
        case GCMessageType_VideoEnergy:
        case GCMessageType_NewMatchMsg:
        {
            dispatch_async(dispatch_get_main_queue(), ^{
                [GCRtcModuleService didReceivedRtcMessage:msg isOffline:isOffline];
            });
            break;
        }
        case GCMessageType_TerminaMatchMsg:
        {
            dispatch_async(dispatch_get_main_queue(), ^{
                [GCRtcModuleService didReceivedRtcMessage:msg isOffline:isOffline];
                GCRtcMessageContent *model = msg.content;
                MWToast.showMsg(model.message);
            });
            break;
        }
            
        case GCMessageType_ReceivedGroupCreated :
        case GCMessageType_ReceivedGroupMemberAdd :
        case GCMessageType_ReceivedGroupMemberRem :
        case GCMessageType_ReceivedGroupDissovle  :
        case GCMessageType_ReceivedGroupOwnerChange:
        case GCMessageType_ReceivedGroupMemberExit  :
        case GCMessageType_ReceivedGroupMemberJoin :
        case GCMessageType_ReceivedGroupTouristsJoin :
        case GCMessageType_ReceivedGroupTouristsExit : {
            dispatch_async(dispatch_get_main_queue(), ^{
                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedMemberChange object:msg];
            });
            return NO;
        }

            // 红包、礼物请求接口后端会发送，会重复
        case GCMessageType_Redpacket:
//            if (msg.isSender) return NO;
            
            // 礼物消息
        case GCMessageType_Gift:
            if (msg.conversationType == GCConversationTypeChat && msg.isSender) return NO;

            // 收到聊天消息、包括无法识别的消息
        default: {
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.msgProxy didReceivedChatMessage:msg isOffline:isOffline];
            });

        }
            break;
    }
    return msg.displayMsgEnable;
}


#pragma mark - 🌺🌺🌺系统通知相关
/// 收到10000系统通知
- (void)didReceivedSystem10000Message:(GCMessage *)msg isOffline:(BOOL)isOffline {
    switch (msg.contentType) {
        case GCSystemContentType_imagefen_read:
        {
            GCMessage *oldmsg = [GCDatabase getMessageWithId:msg.content.msgId];
            if ([oldmsg.content isKindOfClass:GCImagefenMessageContent.class]) {
                ((GCImagefenMessageContent *)oldmsg.content).remoteUrl = @"";
            }
            [GCDatabase updateMessage:oldmsg];
            
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_NeedsUpdateExpiredStatus object:oldmsg];
        }
            break;
            // 魅力排行榜发生变化
        case GCSystemContentType_CharmRankingListChange:
            [self.msgProxy didReceivedCharmRankingListChangeMessage:msg isOffline:isOffline];
            break;
            
            // 消息审核通过
        case GCSystemContentType_MsgReviewApprove:
            [self.msgProxy didReceivedMsgReviewApprove:msg isOffline:isOffline];
            break;
            
            // 消息审核不通过
        case GCSystemContentType_MsgReviewDisapprove:
            [self.msgProxy didReceivedMsgReviewDisapprove:msg isOffline:isOffline];
            break;
            
            // 游客禁言通知
        case GCSystemContentType_VisortMuteChange:
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedMessageFamilyChange object:msg];
            break;
            
            // 任务完成红包弹窗
        case GCSystemContentType_TaskComplete: {
            GCSystemMessageContent *content = msg.content;
            NSDictionary * dic = content.payload;
            [MWAlerter taskRedPackageAlertWithTaskName:dic[@"taskName"] reward:dic[@"reward"] finishTime:[dic[@"finishTime"] longLongValue]];
        }
            break;
            
            // 空投被领完通知
        case GCSystemContentType_AirDropDone: {
            [self.msgProxy didReceivedAirDropDone:msg isOffline:isOffline];
        }
            break;
            
            // 飘屏通知
        case GCSystemContentType_ActivityGlobalNotice: {
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedGlobalNoticeMsg object:msg];
        }
            break;
            
            // 回复金币消息的收益通知
        case GCSystemContentType_ReplyCoinMessageIncomeNotification: {
            [self.msgProxy didReceivedReplyCoinMessageIncomeMsg:msg isOffline:isOffline];
        }
            break;

        default:
            break;
    }
}

/// 收到其他系统通知
- (BOOL)didReceivedSystemMessage:(GCMessage *)msg isOffline:(BOOL)isOffline {
    switch (msg.msgType) {
            // 动态相关通知
        case GCMessageType_MomentNotify: {
            [self.msgProxy didReceivedMomentMessage:msg isOffline:isOffline];
        }
            break;
            // 谁看过我通知
        case GCMessageType_MineLookMe: {
            // 谁看过我先关闭，不在列表显示
           // [self.msgProxy didReceivedMineLookMeMessage:msg isOffline:isOffline];
        }
            break;
        default:
            break;
    }
    return NO;
}


///亲密度弹窗消息
- (void)didReceivedSystem10002Message:(GCMessage *)msg isOffline:(BOOL)isOffline{
    [self.msgProxy didReceivedSystem10002Message:msg isOffline:isOffline];
}

#pragma mark - 🌺🌺🌺 群聊天通知相关
/// 收到群变化通知
- (BOOL)didReceivedGroupMessage:(GCMessage *)message isOffline:(BOOL)isOffline {

    return NO;
}


#pragma mark - 支付成功通知

- (void)didReceivedNativePaySuccess:(GCMessage *)message
{
    switch (message.msgType) {
        case GCMessageType_RechargeSuccess:
        {
            [[NSNotificationCenter defaultCenter] postNotificationName:GCNotification_MessageRechrgeSuccess object:message];
        }
            break;
            
        case GCMessageType_PurchaseVipSuccess:
        {
            [[NSNotificationCenter defaultCenter] postNotificationName:GCNotification_MessagePurchaseVipSuccess object:message];
        }
            
            break;
            
        default:
            break;
    }
}

#pragma mark - 通话计时时间处理
- (void)didReceivedRtcTimeMessage:(GCMessage *)message
{
    if (message.msgType == 1000) {
        [[NSNotificationCenter defaultCenter] postNotificationName:GCNotification_MessageNotifyCallTime object:message];
    }
    
}





@end

