//
//  GCSocketProxy.m
//  GCPublic
//
//  Created by apple on 2022/1/18.
//

#import "GCSocketProxy.h"
#import "GCPublic.h"
#import "GCDataSource.h"

#import "GCApi+Public.h"
#import "GCOssModel.h"
#import "GCDatabase.h"

#import "GCApi+Gift.h"
#import "GoChat.h"
#import "NSDate+Ext.h"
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

#pragma mark - 🌺🌺🌺连接状态变化
- (void)connectionStateDidChange:(int)state {
    
}


#pragma mark - 🌺🌺🌺登录相关
/// 收到需要重新登录通知
- (void)didReceivedNeedsLoginResponse {
    
}

/*!
 * @brief 需要重新登录（抢登）
 */
- (void)didReceivedOtherLoginResponse:(NSDictionary *)bodyDic{
    
}

- (void)layOutAct{
    
}


#pragma mark - 🌺🌺🌺收到消息（线上和离线），进行消息事件分发，消息部分由MessageProxy处理
/// 返回是否在聊天页面展示消息（需要过滤重复消息以及部分不需要展示的通知消息）
- (BOOL)didReceivedMessage:(GCMessage *)msg isOffline:(BOOL)isOffline {
    msg.status = GCMessageStatusSuccess;
    if (msg.shouldSaveToDatabase) {
        // 音视频通话这里不用插入数据库
        switch (msg.msgType) {
            case GCMessageType_RtcAudio:
            case GCMessageType_RtcVideo:
                break;
            case GCMessageType_GiftNew: {
                GCGiftMessageContent *content = msg.content;
                GCGiftModel *sendGift = [GCGiftModel yy_modelWithJSON:content.gift];
                int timeAppend = 0;
                for (GCGiftMicUser *micUser in content.micUsers) {
                    timeAppend ++;
//                    if (sendGift.type == GCGiftTypeBindBox) {
//                        sendGift.realGift = micUser.gift;
//                    }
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
                LHLog(@"---badge add : %d",msg.badge);
                [GCBadgeService addBadge:msg.badge];
            }
        }
        // 在线消息，发送本地推送或应用内推送
      
    }
    
    switch (msg.msgType) {
        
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
           
            break;
        }
            
    
            
            // 音视频异常通知
        case GCMessageType_RtcNotify: {
            dispatch_async(dispatch_get_main_queue(), ^{
                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedRtcException object:msg];
            });
        }
            break;
            
            // 收到音视频消息 80200、80201、80231、80232 ,需要处理消息回执
        case GCMessageType_RtcAudio:
        case GCMessageType_RtcVideo:
        case GCMessageType_AudioMatch:
        case GCMessageType_VideoMatch:
        case GCMessageType_NewMatchMsg:
        case GCMessageType_TerminaMatchMsg:
//        case GCMessageType_ReceivedGroupCreated :
//        case GCMessageType_ReceivedGroupMemberAdd :
//        case GCMessageType_ReceivedGroupMemberRem :
//        case GCMessageType_ReceivedGroupDissovle  :
//        case GCMessageType_ReceivedGroupOwnerChange:
//        case GCMessageType_ReceivedGroupMemberExit  :
//        case GCMessageType_ReceivedGroupMemberJoin :
//        case GCMessageType_ReceivedGroupTouristsJoin :
//        case GCMessageType_ReceivedGroupTouristsExit : {
//            dispatch_async(dispatch_get_main_queue(), ^{
//                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedMemberChange object:msg];
//            });
//            return NO;
//        }   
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
            // 魅力排行榜发生变化
            
            // 消息审核通过
        case GCSystemContentType_MsgReviewApprove:
            [self.msgProxy didReceivedMsgReviewApprove:msg isOffline:isOffline];
            break;
            
            // 消息审核不通过
        case GCSystemContentType_MsgReviewDisapprove:
            [self.msgProxy didReceivedMsgReviewDisapprove:msg isOffline:isOffline];
            break;
            
            // 任务完成红包弹窗
        case GCSystemContentType_TaskComplete: {
            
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

@end

