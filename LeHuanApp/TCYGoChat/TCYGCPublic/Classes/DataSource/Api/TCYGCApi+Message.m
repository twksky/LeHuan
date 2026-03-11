//
//  GCApi+Message.m
//  GCPublic
//
//  Created by alfie on 2022/2/16.
//


#import "GCApi+Message.h"
#import "GCDatabase.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCOssModel.h>
#import <GCPublic/GCApi+Public.h>
#import "QX9_GCFileTool_MY7.h"
#import "GCMsgQuestionModel.h"
#import <GCPublic/MWCache+MemoryAndDisk.h>
#import <GCPublic/MWCache+Disk.h>
#import "GCSocketClient.h"




@implementation TCYGCApi (Message)


#pragma mark - 离线
- (void)getOfflineConversationsWithTimestamp:(int64_t)timestamp size:(int)size {

    NSDictionary *param = @{
        @"pos" : @(timestamp),
//        @"size" : @(size),
    };
    [[[self makeReqOp:(GCReqOp_GetOfflineConversations)] makeParameters:param] SOCKET];
}


/// 拉取指定会话的历史消息，离线消息实际是通过历史消息获取
- (void)getHistoryMessagesWithConversationId:(int64_t)conversationId
                            conversationType:(GCConversationType)conversationType
                                   timestamp:(int64_t)timestamp
                                       count:(int)count {

    return;
    
    int64_t endPos = ServerTimestamp;
    if (endPos <= timestamp) {
        endPos = timestamp + 10000000000;
    }
    NSMutableDictionary *param = [NSMutableDictionary dictionaryWithDictionary:@{
        @"startPos" : @(timestamp),
        @"endPos" : @(endPos),
        @"size" : @(count),
        @"order" : @(GCSearchDirectionTimeUp)
    }];
    GCReqOp op = GCReqOp_GetChatHistory;
    switch (conversationType) {
            // 单聊
        case GCConversationTypeChat: {
            param[@"targetId"] = @(conversationId);
        }
            break;

            // 群聊（家族、聊天室）
        case GCConversationTypeGroupChat: {
            param[@"groupId"] = @(conversationId);
            op = GCReqOp_GetGroupHistory;
        }
            break;


            // 家族语聊房
        case GCConversationTypeAudioRoom: {
            op = GCReqOp_GetAudioRoomHistoryMsg;
            param = (NSMutableDictionary *)@{@"roomId" : @(conversationId)};
        }
            break;

            // 娱乐语聊房
        case GCConversationTypePlayAudioRoom: {
            op = GCReqOp_AudioPlayRoom_GetHistoryMsg;
            param = (NSMutableDictionary *)@{@"roomId" : @(conversationId)};
        }
            break;


            // 系统通知消息
        case GCConversationTypeSystem: {
            op = GCReqOp_GetSystemHistory;
        }
            break;


        default:
            break;
    }
    [[[self makeReqOp:(op)] makeParameters:param] SOCKET];
}




///获取问答列表
- (void)getMessageQuestionList {

    GCMsgQuestionModelList *modelList = MWCache.msgQuestionModelList;
    if ([NSDate isToday:modelList.timestamp] && modelList.questions.count) {
        return;
    }

    [[[[self makeDataClass:GCMsgQuestionModelList.class] makeWillSuccessHandler:^(MWResponseModel *response) {
        GCMsgQuestionModelList *modelList = response.data;
        modelList.timestamp = [[NSDate date] timeIntervalSince1970];
        MWCache.msgQuestionModelList = modelList;
    }] makeReqOp:GCReqOp_MessageQuestList] SOCKET];
}


- (void)getIceBreakList {


    [[self makeReqOp:GCReqOp_IceBreakList] SOCKET];


}


#pragma mark - 发送消息


/// 发送一条消息，带附件
- (void)sendMessage:(GCMessage *)message progress:(GCProgressBlock)progress completion:(MWResponseBlock)completion {
    // 已经注销toast
    if (message.remoteUser.revoked == GCAccountRevokedStatusRevoked) {
        MWToast.showMsg(GCKey_AccountRevokedTip);
        return;
    }

    // 消息检查...
    if (message.conversationId == MWCache.user.family.familyId && MWCache.user.family.muteStatus == GCFamilyMemberMuteTypeMute && MWCache.user.family.rmMuteTime > ServerTimestamp) {
        MWToast.showMsg(@"你已被禁言，暂不可发言");
        return;
    }
    
    // 附件处理
    GCOssBucketType bucketType = GCOssBucketType_Common; // 附件bucket类型
    GCFileType fileType = GCFileTypeFile; // 文件类型
    BOOL hasAttachment = YES; // 是否包含附件
    switch (message.msgType) {
        case GCMessageType_Image:
            bucketType = GCOssBucketType_Image;
            fileType = GCFileTypeImage;
            break;
        case GCMessageType_Image_fen:
            bucketType = GCOssBucketType_Image_fen;
            fileType = GCFileTypeImage;
            break;


        case GCMessageType_Video:
            bucketType = GCOssBucketType_Video;
            fileType = GCFileTypeVideo;
            break;


        case GCMessageType_Voice:
            bucketType = GCOssBucketType_Audio;
            fileType = GCFileTypeVoice;
            break;

        default:
            hasAttachment = NO;
            break;
    }


    // 修改消息状态为发送中，这里使用KVO自动更新UI
    message.status = GCMessageStatusLoading;
    MWDS_Sync(message, status);

    BOOL updateConversation = message.conversationType == GCConversationTypeChat;

    if (message.conversationType == GCConversationTypeChat && message.conversationId == MWCache.user.userId) {
        updateConversation = NO;
    }
    
    // 插入数据库
    if (message.shouldSaveToDatabase) [GCDatabase insertMessage:message updateConversation:updateConversation];


    // 有消息附件，先上传
    if (hasAttachment) {
        GCFileMessageContent * fileContent = message.content;
        if (fileContent.remoteUrl.length) {
            // 有远端文件路径，直接发送消息
            [self sendMessage:message completion:completion];
            return;
        }
        
        if (bucketType == GCOssBucketType_Image_fen) {
            
            GCFileMessageContent *content = message.content;
            [GCApi uploadFileWithSecret:message.secret Data:nil filePath:content.localUrl fileType:fileType bucketType:(bucketType) progress:progress completion:^(MWResponseModel *response) {
                // 上传成功，发送消息
                if (response.isSuccess) {
                    content.remoteUrl = response.data;
                    [self sendMessage:message completion:completion];
                } else {
                    message.status = GCMessageStatusFailed;
                    MWDS_Sync(message, status);
                    [GCDatabase updateMessageStatus:message];
                    if (completion) completion(response);
                }
            }];
            
        }else if (bucketType == GCOssBucketType_Video) {
            // 上传视频附件
            GCVideoMessageContent *content =  message.content;
            [GCApi uploadVideoWithPath:content.localUrl coverImagePath:content.localCoverUrl bucketType:(bucketType) progress:progress completion:^(MWResponseModel *response) {
                if (response.isSuccess) {
                    // 上传成功，发送消息
                    content.remoteUrl = [response.data firstObject];
                    content.remoteCoverUrl = [response.data lastObject];
                    [self sendMessage:message completion:completion];
                } else {
                    // 上传失败，更新消息状态为失败，这里使用KVO自动更新UI
                    message.status = GCMessageStatusFailed;
                    MWDS_Sync(message, status);
                    [GCDatabase updateMessageStatus:message];
                    if (completion) completion(response);
                }
            }];

        } else {
            GCFileMessageContent *content = message.content;
            [GCApi uploadFileWithData:nil filePath:content.localUrl fileType:fileType bucketType:(bucketType) progress:progress completion:^(MWResponseModel *response) {
                // 上传成功，发送消息
                if (response.isSuccess) {
                    content.remoteUrl = response.data;
                    [self sendMessage:message completion:completion];
                } else {
                    message.status = GCMessageStatusFailed;
                    MWDS_Sync(message, status);
                    [GCDatabase updateMessageStatus:message];
                    if (completion) completion(response);
                }
            }];
        }
    } else {
        // 没有附件，直接发送消息
        [self sendMessage:message completion:completion];
    }
}


/// 发送消息
- (void)sendMessage:(GCMessage *)msg completion:(MWResponseBlock)completion {


    // 构造参数
    NSMutableDictionary *param = @{
        @"msgType" : @(msg.msgType),
        @"msgId" : @(msg.msgId),
        @"sendTime" : @(msg.timestamp),
        @"from" : @(msg.fromId),
        @"to" : @(msg.toId),
        @"conversationType" : @(msg.conversationType),
        @"content" : NoneNullString(msg.content.modelToDto),
        @"ext" : NoneNullString(msg.ext.yy_modelToJSONString),
        @"source" : @(msg.source),
    }.mutableCopy;
    if (msg.previous) {
        [param setValue:[msg previousNeedParam] forKey:@"previous"];
    }

    // 根据消息类型构造对应的OP
    GCReqOp op;
    switch (msg.conversationType) {
            // 群聊（家族、聊天室）
        case GCConversationTypeGroupChat: {
            op = msg.content.top ? GCReqOp_SendFamilyTopMsg : GCReqOp_SendGroupMsg;
        }
            break;
            // 家族语聊房
        case GCConversationTypeAudioRoom: {
            op = GCReqOp_SendAudioRoomMsg;
        }
            break;
            // 娱乐语聊房
        case GCConversationTypePlayAudioRoom: {
            op = GCReqOp_AudioPlayRoom_SendMsg;
        }
            break;
            // 单聊
        default:
            op = GCReqOp_SendMsg;
            break;
    }

    // 发送消息
    [[[[[[self makeParameters:@{@"msg" : param}] makeReqOp:(op)] makeDidSuccessHandler:^(MWResponseModel *response) {
        // 发送成功，更新消息的状态
        msg.status = GCMessageStatusSuccess;
        MWDS_Sync(msg, status);
        [GCDatabase updateMessage:msg];
        // 单聊
        if (msg.conversationType == GCConversationTypeChat) {
            // 更新金币消息过期状态
            if (msg.pointReplyValid) {
                [GoChat.globalService updatePointExpiredStatus:msg.conversationId];
            }
        }

    }] makeDidFailureHandler:^(MWResponseModel *response) {
        // 发送失败，更新消息的状态
        if (response.code == GCResponseCodeFailedSendMsg_Block ||
            response.code == GCResponseCodeFailedSendMsg_901) {
            [GCApi createAndSendLocalNormalSystemMessageWithText:response.msg conversationId:msg.conversationId conversationType:msg.conversationType];
        } else if (response.code == GCResponseCodeFailedLackCoin ||
                   response.code == GCResponseCodeFailedLackCoinTotal) {
            NSString *frontPage = @"";
            if (msg.conversationType == GCConversationTypeChat && msg.msgType == GCMessageType_Text) {
                frontPage = @"单聊文本消息";
            }
            if (op == GCReqOp_SendFamilyTopMsg) {
                frontPage = @"置顶消息";
            }
            [MWAlerter alertBalanceNotEnoughWithFrontPage:frontPage isFake:response.code == GCResponseCodeFailedLackCoinTotal];
        } else if (response.code == GCResponseCodeFailedSendMsg_FamilyFreed) {
            if (MWCache.user.family.familyId == msg.conversationId && MWCache.user.family.role == GCFamilyMemberRoleTypeLeader) {
                [GCReportModuleService requestFamilyFreedStatus:MWCache.user.family.account familyId:MWCache.user.family.familyId showAlert:YES appealStatusComplete:^(GCFamilyStatus status, id model, NSString *account) {

                }];

            } else {
                MWToast.showMsg(@"家族暂被冻结，请联系族长申请");
            }
        }else if(response.code == GCSystemContentType_RiskViolation ||
                 response.code == GCSystemContentType_RiskCivilized ||
                 response.code == GCSystemContentType_ADVERTISE){

            [GCApi createAndSendLocalRiskSystemMessageWithconversationId:msg.conversationId conversationType:msg.conversationType systemContentType:response.code];

        }
//        else if (response.code == GCResponseCodeFailedSendMsg_UnAuth) {
//            ///原型未出
//        }
        else {
            [GCSocketClient.defaultClient connect];
            MWToast.showMsg(response.msg);
        }

        if (response.code == GCResponseCodeFailedSendMsg_Sensitive) {
            msg.status = GCMessageStatusForbid;
        } else {
            msg.status = GCMessageStatusFailed;
        }
        MWDS_Sync(msg, status);
        [GCDatabase updateMessage:msg];
    }] makeCompletionHandler:completion] SOCKET];
}




+ (void)createAndSendLocalNormalSystemMessageWithText:(NSString *)text conversationId:(int64_t)conversationId conversationType:(GCConversationType)conversationType {
    if (!text.length || conversationId == 0) {
        return;
    }
    GCMessageContent *contentSys = [GCSystemMessageContent contentWithTipText:text contentType:GCSystemContentType_Default relationMsgId:0];
    GCMessage *messageSys = [GCMessage sendMessageWithConversationType:conversationType conversationId:conversationId content:contentSys];
    messageSys.status = GCMessageStatusSuccess;
    [GCDatabase insertMessage:messageSys updateConversation:YES];
    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedChatMessage object:messageSys];
}






+ (void)createWelcome {

    return;

    if (MWCache.sendedWelcome || MWCache.user.gender != GCGenderTypeMale) {
        return;
    }
    if (MWCache.globalConfig.secretary.userId == 0) {
        return;
    }

    MWCache.sendedWelcome = YES;

    NSString *str1 = [NSString stringWithFormat:@"0{2:0{2:牵手寻爱，孤独不再\n|2|%ld{2:0{2:搭讪附近|2|0{2:0{2:，秒连同城美女\n|2|%ld{2:0{2:速配语音|2|0{2:0{2:，嗨聊不停\n|2|%ld{2:0{2:完善资料|2|0{2:0{2:，交友成功率提高300%@",GCSystemContentLinkType_ToHome,GCSystemContentLinkType_ToVoicePair,GCSystemContentLinkType_ToCompleteDetail,@"%"];
    if (GoChat.isAppReviewing) {
        str1 = [NSString stringWithFormat:@"0{2:0{2:牵手寻爱，孤独不再\n|2|%ld{2:0{2:搭讪附近|2|0{2:0{2:，秒连同城美女\n|2|%ld{2:0{2:完善资料|2|0{2:0{2:，交友成功率提高300%@",GCSystemContentLinkType_ToHome,GCSystemContentLinkType_ToCompleteDetail,@"%"];
    }


    GCSystem1000TipMessageContent *content = [GCSystem1000TipMessageContent content1000WithTipsTextArray:@[str1]];
    GCMessage *messageSys = [GCMessage messageWithConversationType:GCConversationTypeChat conversationId:MWCache.globalConfig.secretary.userId from:MWCache.globalConfig.secretary.userId to:MWCache.globalConfig.secretary.userId content:content];
    messageSys.msgType = GCMessageType_System1000;
    messageSys.status = GCMessageStatusSuccess;
    [messageSys msgId];
    [GCDatabase insertMessage:messageSys updateConversation:YES];
    [GCBadgeService addBadge:1];///创建消息后角标未增加，手动添加
    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedChatMessage object:messageSys];
}




#pragma mark - 撤回消息
- (void)recallMessage:(GCMessage *)message {
    NSDictionary *param = @{
        @"to" : @(message.toId),
        @"msgId" : @(message.msgId),
    };

    [[[self makeParameters:param] makeReqOp:(GCReqOp_RecallMessage)] SOCKET];
}




#pragma mark - 消息已读
- (void)markMsgAsReadWithConversationId:(int64_t)conversationId type:(GCConversationType)type msgIds:(NSArray <NSNumber *> *)msgIds {

    NSDictionary *param = @{
        @"type" : @(type),
        @"targetId" : @(conversationId),
        @"msgIds" : msgIds ?: @[],
        @"ackAll" : [NSNumber numberWithBool:NO],
    };
    [[[[self makeReqOp:(GCReqOp_MarkMsgAsRead)] makeParameters:param] makeWillSuccessHandler:^(MWResponseModel *response) {

        if (response.isSuccess) {
            // 标记成功后，需要更新本地字段，不然下次还会触发标记
            [GCDatabase markMessagesAsRead:msgIds];
        }

    }] SOCKET];
}






// 创建一条本地风控消息
+ (void)createAndSendLocalRiskSystemMessageWithconversationId:(int64_t)conversationId conversationType:(GCConversationType)conversationType systemContentType:(GCSystemContentType)contentType {

    if (conversationId == 0) {
        return ;
    }


    NSArray *tipsArray = [self systemMessageTipsArray:contentType];

    GCServiceTipMessageContent *contentSys = [GCServiceTipMessageContent new];
    contentSys.type = contentType;
    contentSys.tipsArray = @[tipsArray];

    //GCMessageContent *contentSys = [GCSystemMessageContent contentWithTipText:text contentType:contentType relationMsgId:0];

    GCMessage *messageSys = [GCMessage sendMessageWithConversationType:conversationType conversationId:conversationId content:contentSys];
    messageSys.status = GCMessageStatusSuccess;
    [GCDatabase insertMessage:messageSys updateConversation:YES];

    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedChatMessage object:messageSys];
}






+ (NSArray *)systemMessageTipsArray:(GCSystemContentType)contentType
{
    NSMutableArray *sendArray1 = NSMutableArray.new;
    if(contentType == GCSystemContentType_ADVERTISE){
        GCServiceTipMessageModel *model11 = [GCServiceTipMessageModel modelWithText:@"温馨提醒：⚠️⚠️⚠️频繁恶意留外部联系方式、引流、广告等，账号将被系统封禁。\n\n" linkType:GCSystemContentLinkType_None color:nil targetId:0];
        [sendArray1 addObject:model11];

        GCServiceTipMessageModel *model12 = [GCServiceTipMessageModel modelWithText:@"凡涉及转账均为诈骗，切勿相信，若对方要求转账，请立即举报。\n\n" linkType:GCSystemContentLinkType_None color:nil targetId:0];
        [sendArray1 addObject:model12];

        GCServiceTipMessageModel *model13 = [GCServiceTipMessageModel modelWithText:@"《防诈骗指南》" linkType:GCSystemContentLinkType_FraudGuidelines color:nil targetId:0];
        [sendArray1 addObject:model13];

    }else if(contentType == GCSystemContentType_RiskViolation){
        GCServiceTipMessageModel *model11 = [GCServiceTipMessageModel modelWithText:@"温馨提醒：您的消息可能包含色情、涉政敏感人物、暴恐、违禁、广告等违规信息，请合理发送常规消息。\n\n" linkType:GCSystemContentLinkType_None color:nil targetId:0];
        [sendArray1 addObject:model11];

        GCServiceTipMessageModel *model12 = [GCServiceTipMessageModel modelWithText:@"聊天过程中不要私加联系方式进行外部聊天或者脱离平台进行打赏，以免上当受骗导致钱款损失，凡涉及转账均为诈骗，切勿相信，如果对方有以上违规操作，请点击右上角进行举报。\n\n" linkType:GCSystemContentLinkType_None color:nil targetId:0];
        [sendArray1 addObject:model12];

        GCServiceTipMessageModel *model13 = [GCServiceTipMessageModel modelWithText:@"《防诈骗指南》" linkType:GCSystemContentLinkType_FraudGuidelines color:nil targetId:0];
        [sendArray1 addObject:model13];
    }else{
        GCServiceTipMessageModel *model11 = [GCServiceTipMessageModel modelWithText:@"温馨提醒：您的消息可能包含不文明用语、灌水信息等，为维护平台绿色环境，请合理发送常规消息。" linkType:GCSystemContentLinkType_None color:nil targetId:0];
        [sendArray1 addObject:model11];
    }

    return sendArray1;
}






// 发送消息回执
- (void)send19MessageReceipt:(int32_t)msgType
                       msgId:(int64_t)msgId
                      fromId:(int64_t)fromId
                        type:(int32_t)type
{
    NSDictionary *param = @{
        @"msgType" : @(msgType),
        @"msgId" : @(msgId),
        @"sendUid" : @(fromId),
        @"msgKind": @(type)
    };


    [[[self makeParameters:param] makeReqOp:(GCReqOp_MessageReceipt)] SOCKET];


}


//    SendArriveArg {
//      int64 msgid = 1;
//      int64 sender = 2;  // 发送的用户编号
//      int32 status = 3;  // 1 已收到并保存
//    }
// 发送消息回执
- (void)send20MessageReceipt:(int64_t)sender
                       msgId:(int64_t)msgId
                      msgids:(NSArray<NSNumber *> *)msgids
{
    NSDictionary *param = @{};
    
    if (sender == 0) {
        param = @{
            @"sysids" : msgids
        };
    }else if (msgId>0 && (msgids.count==0)) {
        param = @{
    //        @"msgid" : @(msgId),
            @"sender" : @(sender),
            @"status" : @(1),
            @"msgids" : @[@(msgId)]
        };
    }else{
        param = @{
    //        @"msgid" : @(msgId),
            @"sender" : @(sender),
            @"status" : @(1),
            @"msgids" : msgids
        };
    }

    [[[self makeParameters:param] makeReqOp:(GCReqOp_ReceivedMsgArrOK)] SOCKET];


}
@end
