//
//  GCMessageProxy.m
//  GCPublic
//
//  Created by alfie on 2022/2/16.
//

#import "TCYGCMessageProxy.h"
#import "GCPublic.h"
#import "GCDataSource.h"
#import "GCApi+Public.h"
#import "GCDatabase.h"
#import "GCFamilyDetailModel.h"
#import <GCPublic/GCUnreadService.h>
#import "QX9_GCIntimacyRemindAlertView_MY7.h"
#import "QX9_GCWeChatIntimacyAlertView_MY7.h"

@implementation TCYGCMessageProxy

#pragma mark - 🌺🌺收到聊天消息
- (void)didReceivedChatMessage:(GCMessage *)msg isOffline:(BOOL)isOffline {
 
    switch (msg.msgType) {
        
            // 视频消息，需要审核
        case GCMessageType_Video: {
            if (!msg.isSender) msg.reviewStatus = GCMessageReviewStatusReviewing;
        }
            break;
            
//            // 问答消息
//        case GCMessageType_QuestionAnswer: {
//            GCQuestionAnswerMessageContent *content = msg.content;
//            if (!content.isQuestion && content.answerToMsgId > 0) {//离线由旧到新
//                GCMessage *questionMsg = [GCDatabase getMessageWithId:content.answerToMsgId];
//                GCQuestionAnswerMessageContent *questionContent = questionMsg.content;
//                questionContent.answerToMsgId = content.answerToMsgId;
//                questionContent.answerIndex = content.answerIndex;
//                [GCDatabase updateMessage:questionMsg property:@"content"];
//                MWSafePerformOnMainThead(^{
//                    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedMessageChange object:questionMsg];
//                });
//            }
//        }
//            break;
//
            // 红包消息
        case GCMessageType_Redpacket: {

            if (!msg.isSender && msg.conversationType == GCConversationTypeChat) {
//                GCRedPacketMessageContent *content = msg.content;
                GCMessageContent *contentSys = [GCSystemMessageContent contentWithTipText:@"未领取的红包，将于24小时后退还至对方账户" contentType:GCSystemContentType_Default relationMsgId:0];
                GCMessage *messageSys = [GCMessage sendMessageWithConversationType:msg.conversationType conversationId:msg.conversationId content:contentSys];
                messageSys.msgId = msg.msgId+10;
                messageSys.timestamp = msg.timestamp + 100;
                messageSys.status = GCMessageStatusSuccess;
                MWSafePerformOnMainThead(^{
                    [GCDatabase insertMessage:messageSys updateConversation:YES];
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedChatMessage object:messageSys];
                    });
                });
            }
        }
            break;
            
            // 系统消息
        case GCMessageType_System:
        case GCMessageType_System1000: {
            [self dealReceivedChatSystemMessage:msg isOffline:isOffline];
        }
            break;
        case GCMessageType_System10001:{
            GCLog(@"GCMessageType_System10001 来了");
           // [self dealReceivedChatSystemMessage:msg isOffline:isOffline];
        }
        
        default:
            break;
    }
    
    if (!isOffline && msg.displayMsgEnable) {
        // 发送收到在线消息的通知
        MWSafePerformOnMainThead(^{
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedChatMessage object:msg];
        });
    }
}


#pragma mark - 🌺🌺收到系统消息处理
- (void)dealReceivedChatSystemMessage:(GCMessage *)msg isOffline:(BOOL)isOffline {
    
    switch (msg.contentType) {
        case GCSystemContentType_RedpacketByRecive: {
            GCServiceTipMessageContent * content = msg.content;
            int64_t rid = [[content.payload valueForKey:@"id"] longLongValue];
            GCRedPacketStatus status = [[content.payload valueForKey:@"status"] integerValue];
            GCMessage *dbMsg =  [GCDatabase getRedPacketMsgWithID:rid conversationId:msg.conversationId conversationType:msg.conversationType].data;
            if (dbMsg) {
                GCRedPacketMessageContent *dbContent = dbMsg.content;
                if (dbContent.status == GCRedPacketStatus_None || dbContent.status == GCRedPacketStatus_Normal) {
                    dbContent.status = status;
                    MWDS_Sync(dbContent, status);
                    [GCDatabase updateMessage:dbMsg property:@"content"];
                }
//                MWSafePerformOnMainThead(^{
//                    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedMessageChange object:dbMsg];
//                });
            }
        }
            break;
        case GCSystemContentType_FamilyMute:
        case GCSystemContentType_FamilyDisMute: {
            
            GCServiceTipMessageContent *content = msg.content;
            
            if (msg.conversationId == MWCache.user.family.familyId) {
                MWCache.user.family.muteStatus = (msg.contentType == GCSystemContentType_FamilyMute ? GCFamilyMemberMuteTypeMute : GCFamilyMemberMuteTypeNormal);
                int64_t rmMuteTime = [[content.payload valueForKey:@"rmMuteTime"] longLongValue];
                MWCache.user.family.rmMuteTime = (msg.contentType == GCSystemContentType_FamilyMute ? rmMuteTime : 0);
                
            }
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedMessageFamilyChange object:msg];
        }
            break;
        case GCSystemContentType_FamilyJobRev:
        case GCSystemContentType_FamilyJobSet:
        {
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedMessageFamilyChange object:msg];
            
            [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
                NSArray *array = [response.data valueForKey:@"members"];
                for (NSDictionary *dic in array) {
                    GCFamilyMemberModel *member = [GCFamilyMemberModel yy_modelWithJSON:dic];
                    if (member.info.userId == MWCache.user.userId) {
                        MWCache.user.family.role = member.role;
                        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedFamilyUpdate object:MWCache.user.family];
                    }
                }
            }] getGroupMemberWithFamilyId:msg.toId memberIds:@[@(MWCache.user.userId)]];

        }
            break;
        case GCSystemContentType_FamilyDiss:
        case GCSystemContentType_FamilyOut:
        case GCSystemContentType_VisitorOutFamily:{
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedMessageBeOutFamily object:msg];

            
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedMessageFamilyChange object:msg];
            if (msg.contentType != GCSystemContentType_VisitorOutFamily) {
                MWCache.user.family = nil;
                MWCache.user = MWCache.user;
            }
            GCSystemMessageContent *content = msg.content;
            
            int64_t outFamilyId = [[content.payload valueForKey:@"familyId"] longLongValue];
            
            GCConversation *conversatrion = [GCDatabase getConversationWithId:outFamilyId type:GCConversationTypeGroupChat createIfNotExit:NO];
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedDeleteConversation object:conversatrion];
            [GCDatabase deleteConversation:outFamilyId type:GCConversationTypeGroupChat isDeleteMessages:YES];
        }
            break;
        case GCSystemContentType_ExitFamily: {
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedMemberChange object:msg];
        }
            break;
        case GCSystemContentType_JoinFamily: {
            GCSystemMessageContent *content = msg.content;
            GCUserModel *user = [GCUserModel yy_modelWithJSON:content.payload];
            if (user.userId == MWCache.user.userId) {
                GCFamilyModel *family = GCFamilyModel.new;
                family.familyId = msg.conversationId;
                MWCache.user.family = family;
                MWCache.user = MWCache.user;
                [[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
                    [GCDatabase getConversationWithId:MWCache.user.family.familyId type:GCConversationTypeGroupChat createIfNotExit:YES];
                }] getFamilyInfoWithFamilyId:msg.conversationId];
            }
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedMemberChange object:msg];

        }
            break;
        case GCSystemContentType_AccountBanned: {
            if (!isOffline) {
                GCSystemMessageContent * content = msg.content;
                GCAccountStatus status = [[content.payload valueForKey:@"status"] longLongValue];
                MWCache.user.status = status;
                MWDS_Sync(MWCache.user, status);
                
                MWSafePerformOnMainThead(^{
                    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_AccountBanned object:@(status)];
                    
                    if (MWCache.user.status == GCAccountStatusActiveAllBan) {
                        NSString *uaccount = MWCache.user.account;
                        [GCReportModuleService requestUserAccount:uaccount appealStatusComplete:^(GCAccountStatus status ,id model, BOOL isCancel,NSString *account) {
                            if (status == GCAccountStatusActiveAllBan) {
                                if (isCancel) {
                                    [GCModuleService logout];
                                } else {
                                    [GCReportModuleService showAppealViewControllerWithModel:model targetAccount:account];
                                }
                            } else {
                                
                            }

                        }];
                    }
                });
            }
        }
            break;
        case GCSystemContentType_VideoRecommendAgree: {
            if (!isOffline) {
                [[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
                    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedVideoRecommendAgreeMsg object:nil];
                }] getVideoRecommendInfoWithUserId:MWCache.user.userId useCache:NO];
            }
        }
            break;
        default:
            break;
    }
}


#pragma mark - 🌺🌺收到对方撤回消息的回调
- (void)didReceivedRecallMessage:(GCMessage *)message {
    GCSystemMessageContent *content = message.content;
    int64_t recallMsgId = [content.payload[@"msgId"] longLongValue];
    // 获取被撤回的消息
    GCMessage *recallMsg = [GCDatabase getMessageNotDeleteWithId:recallMsgId];
    if (!recallMsg) return;
    // 插入撤回消息的提示
    GCRecallMessageContent *recallContent = [GCSystemMessageContent recallContentWithRelationMsgId:recallMsgId isSender:NO editEnable:NO recallTimestamp:0]; 
    GCMessage *msg = [GCMessage messageWithConversationType:message.conversationType conversationId:message.conversationId from:message.fromId to:message.toId content:recallContent];
    msg.timestamp = recallMsg.timestamp;
    [GCDatabase insertMessage:msg updateConversation:NO];
    // 删除被撤回的消息
    MWSafePerformOnMainThead(^{
        [GCDatabase deleteMessage:recallMsg updateConversation:YES];
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedRecallMessage object:msg];
    });
}


#pragma mark - 🌺🌺收到对方已读消息的回调
- (void)didReceivedMessageRead:(GCMessage *)msg {
    GCReadMessageContent *content = msg.content;
    GCConversation *conversation = [GCConversation conversationWithId:msg.conversationId type:msg.conversationType];
    [GCDatabase markSendMessagesAsReadWithConversation:conversation timestamp:content.timestamp completion:^(MWResponseModel *response) {
        if (!response.isSuccess) return;
        dispatch_async(dispatch_get_main_queue(), ^{
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedReadMessage object:msg];
        });
    }];
}


#pragma mark - 🌺🌺收到亲密度变化
- (void)didReceivedMessageUpdateIntimacy:(GCMessage *)msg {
    GCUserModel *user = [GCDatabase getUserWithId:msg.conversationId];
    if (!user) {
        return;
    }
    GCSystemMessageContent *systemContent = msg.content;
    GCUserLevelModel *intiLevel = [GCUserLevelModel yy_modelWithJSON:systemContent.payload];
    user.intiLevel = intiLevel;
    MWDS_Sync(user, intiLevel);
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


#pragma mark - 🌺🌺收到魅力排行榜发生变化
- (void)didReceivedCharmRankingListChangeMessage:(GCMessage *)msg isOffline:(BOOL)isOffline {
    [[NSNotificationCenter defaultCenter] postNotificationName:GCNotification_FamilyRankChange object:msg];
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


#pragma mark - 🌺🌺收到空投被领取完的通知
- (void)didReceivedAirDropDone:(GCMessage *)msg isOffline:(BOOL)isOffline {
    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedAirDropDone object:msg];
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


#pragma mark - 🌺🌺收到被拉黑的通知
- (void)didReceivedBlockNotify:(GCMessage *)msg {
    
}


#pragma mark - 收到请密度弹窗
- (void)didReceivedSystem10002Message:(GCMessage *)msg isOffline:(BOOL)isOffline{
    
    GCSystemMessageContent *systemContent = msg.content;
    
    GCLog(@"System10002:%@",systemContent.payload)
    if (systemContent.type == GCSystemContentType_WeChatMale_Intimacy ||
        systemContent.type == GCSystemContentType_WeChatFemale_Intimacy) {
        [QX9_GCWeChatIntimacyAlertView_MY7 showWeChatIntimacyAlert:systemContent];
        
    }else{
        QX9_GCIntimacyRemindItem_MY7 *item = [QX9_GCIntimacyRemindItem_MY7 yy_modelWithJSON:systemContent.payload];
        item.type = (int32_t)systemContent.type;
        
        [QX9_GCIntimacyRemindAlertView_MY7 showRemindIntimacyView:item];
    }
    

    
}
@end
