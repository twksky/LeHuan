//
//  GCMessageProxy.m
//  GCPublic
//
//  Created by apple on 2022/2/16.
//

#import "GCMessageProxy.h"
#import "GCPublic.h"
#import "GCDataSource.h"
#import "GCApi+Public.h"
#import "GCDatabase.h"

#import "GCUnreadService.h"

@implementation GCMessageProxy

#pragma mark - 🌺🌺收到聊天消息
- (void)didReceivedChatMessage:(GCMessage *)msg isOffline:(BOOL)isOffline {
 
    switch (msg.msgType) {
        
            // 视频消息，需要审核
        case GCMessageType_Video: {
            if (!msg.isSender) msg.reviewStatus = GCMessageReviewStatusReviewing;
        }
            break;
            // 系统消息
        case GCMessageType_System:
        case GCMessageType_System1000: {
            [self dealReceivedChatSystemMessage:msg isOffline:isOffline];
        }
            break;
        case GCMessageType_System10001:{
            LHLog(@"GCMessageType_System10001 来了");
           // [self dealReceivedChatSystemMessage:msg isOffline:isOffline];
        }
        
        default:
            break;
    }
    
    if (!isOffline && msg.displayMsgEnable) {
        // 发送收到在线消息的通知
        dispatch_main_async_safe(^{
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedChatMessage object:msg];
        });
    }
}


#pragma mark - 🌺🌺收到系统消息处理
- (void)dealReceivedChatSystemMessage:(GCMessage *)msg isOffline:(BOOL)isOffline {
    
}


#pragma mark - 🌺🌺收到对方撤回消息的回调
- (void)didReceivedRecallMessage:(GCMessage *)message {
   
}


#pragma mark - 🌺🌺收到对方已读消息的回调
- (void)didReceivedMessageRead:(GCMessage *)msg {
    
}


#pragma mark - 🌺🌺收到亲密度变化
- (void)didReceivedMessageUpdateIntimacy:(GCMessage *)msg {
   
}


#pragma mark - 🌺🌺收到动态相关通知
- (void)didReceivedMomentMessage:(GCMessage *)msg isOffline:(BOOL)isOffline {
    
    switch (msg.contentType) {
            // 收到动态新消息通知
        case GCSystemContentType_MomentMsg:  {
            [[NSNotificationCenter defaultCenter] postNotificationName:GCNotification_RecieveMomentNotify object:nil];
        }
            break;
            
            // 收到动态关注小红点通知
        case GCSystemContentType_MomentAttentionRedDot: {
            [[NSNotificationCenter defaultCenter] postNotificationName:GCNotification_RecieveAttentionMomentNew object:nil];
        }
            break;
            
        default:
            break;
    }
}




#pragma mark - 🌺🌺收到看过我的红点相关通知
- (void)didReceivedMineLookMeMessage:(GCMessage *)msg isOffline:(BOOL)isOffline {
    // 更新我的页面红点
    if (!isOffline) {
        [GCUnreadService.shareInstance updateWithBusinessType:GCUnreadBusinessTypeMineVisitMeAttention badgeType:GCBadgeTypeRedDot num:0];
    }
    // 获取谁看过我的会话
    GCConversation *conversation = [GCDatabase getConversationWithId:GoChat.visitorId type:GCConversationTypeChat createIfNotExit:YES];
    if (conversation.latestMessage.fromId && conversation.latestMessage.fromId == msg.fromId) return;
    conversation.latestMessage = msg;
    msg.badge = 1;
    MWResponseModel *response = [GCDatabase insertMessage:msg updateConversation:NO];
    if (response.code == GCResponseCodeDataBaseInsertFailedAlreadExist) return;
    // 更新会话
    conversation.unreadMessagesCount ++;
    if (conversation.timestamp < msg.timestamp) {
        conversation.timestamp = msg.timestamp;
    }
    MWDS_Sync(conversation, timestamp.unreadMessagesCount.latestMessage);
    if (!isOffline) {
        [GCBadgeService addBadge:1];
    }
}


#pragma mark - 🌺🌺收到消息审核通过
- (void)didReceivedMsgReviewApprove:(GCMessage *)msg isOffline:(BOOL)isOffline {
    GCSystemMessageContent *content = msg.content;
    GCMessage *message = [GCDatabase getMessageWithId:content.relationMsgId];
    if (!message) return;
    message.reviewStatus = GCMessageReviewStatusApproved;
    [GCDatabase updateMessage:message property:MWProperty(message, reviewStatus)];
    MWDS_Sync(message, reviewStatus);
}


#pragma mark - 🌺🌺收到消息审核不通过
- (void)didReceivedMsgReviewDisapprove:(GCMessage *)msg isOffline:(BOOL)isOffline {
    GCSystemMessageContent *content = msg.content;
    GCMessage *message = [GCDatabase getMessageWithId:content.relationMsgId];
    if (!message) return;
    message.reviewStatus = GCMessageReviewStatusDisapproved; 
    [GCDatabase updateMessage:message property:MWProperty(message, reviewStatus)];
    MWDS_Sync(message, reviewStatus);
}

#pragma mark - 🌺🌺收到回复金币消息的收益通知
- (void)didReceivedReplyCoinMessageIncomeMsg:(GCMessage *)msg isOffline:(BOOL)isOffline {
    GCSystemMessageContent *content = msg.content;
    NSArray *items = content.payload[@"item"];
    for (NSDictionary *item in items) {
        int64_t msgId = [item[@"msgId"] longLongValue];
        // 根据消息Id从数据库中拿到需要更新的消息
        GCMessage *msg = [GCDatabase getMessageNotDeleteWithId:msgId];
        if (!msg) continue;
        // 更新实际获取的积分
        msg.realPoint = item[@"realPoint"];
        MWDS_Sync(msg, realPoint);
        [GCDatabase updateMessage:msg property:MWProperty(msg, realPoint)];
    }
}

@end
