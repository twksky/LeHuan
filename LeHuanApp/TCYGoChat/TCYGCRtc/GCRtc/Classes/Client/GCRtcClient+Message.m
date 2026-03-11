//
//  GCRtcClient+Message.m
//  GCRtc
//
//  Created by alfie on 2022/2/21.
//


#import "GCRtcClient+Message.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCDatabase.h>
#import "GCRtcClient+Extension.h"
#import "GCRtcClient+Match.h"
#import "QX9_GCDataUtils_MY7.h"
#import "GCRtcClient+ReportEvent.h"


@implementation GCRtcClient (Message)


- (NSMutableArray <GCMessage *> *)msgs {
    if (!_msgs) {
        _msgs = NSMutableArray.array;
    }
    return _msgs;
}




#pragma mark - 🌺🌺🌺发送消息
/// 发送消息给当前的通话对象
- (void)sendMessageWithEvent:(GCRtcEvent)event  {


    GCRtcMessageContent *content = [GCMessageContent contentWithRtcCallType:self.vm.callType event:event room:self.vm.channel.roomId token:self.vm.channel.remoteToken callTime:self.vm.callTime callerId:self.vm.callerId cameraEnable:self.vm.local.cameraEnable];
    content.entrance = self.vm.entrance;
    if(self.vm.intimacy){
        content.intimacy = self.vm.intimacy;
    }
    if(self.vm.point){
        content.point = self.vm.point;
    }

    GCMessage *msg = [GCMessage sendMessageWithConversationType:(GCConversationTypeChat) conversationId:self.vm.remote.user.userId content:content];
    if (event < GCRtcEventHangup || [GCDatabase getMessageWithContentId:self.vm.channel.roomId msgType:msg.msgType]) {
        // 不是结束事件 || 本地存在相同通话的消息，则不插入数据库
        msg.shouldSaveToDatabase = NO;
    } else {
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedChatMessage object:msg];
    }

    //结束的时候发了一个"msgType": 80201，content里面有个type是100/////不知道为什么

    [GCApi.new sendMessage:msg progress:nil completion:^(MWResponseModel *response) {

    }];
//    MWLogCategory(MOLogCategoryRtc, @"发送消息【%@】：param = %@\nvm：%@", [self displayEvent:type], param, [self yy_modelToJSONObject]);
}

/// 回复消息给 当前收到消息的发送方（如忙线中回复）
- (void)replyMessageWithEvent:(GCRtcEvent)event receivedMsg:(GCMessage *)receivedMsg {
    GCRtcMessageContent *model = receivedMsg.content;
    GCRtcMessageContent *content = [GCMessageContent contentWithRtcCallType:model.callType event:event room:model.roomId token:model.token callTime:model.callTime callerId:model.callerId cameraEnable:self.vm.local.cameraEnable];
    content.entrance = model.entrance;
    GCMessage *msg = [GCMessage sendMessageWithConversationType:(GCConversationTypeChat) conversationId:receivedMsg.fromId content:content];
    if (event < GCRtcEventHangup || [GCDatabase getMessageWithContentId:model.roomId msgType:msg.msgType]) {
        // 不是结束事件 || 本地存在相同通话的消息，则不插入数据库
        msg.shouldSaveToDatabase = NO;
    } else {
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedChatMessage object:msg];
    }
    [GCApi.new sendMessage:msg progress:nil completion:^(MWResponseModel *response) {

    }];
//    MWLogCategory(MOLogCategoryRtc, @"回复消息【%@】：param = %@\nvm：%@", [self displayEvent:type], param, [self yy_modelToJSONObject]);
}


#pragma mark 消息回执处理
- (BOOL)isReceiptMessage:(GCMessage *)msg
{
    BOOL isReceipt = (msg.msgType == GCMessageType_RtcAudio ||
                      msg.msgType == GCMessageType_RtcVideo ||
                      msg.msgType == GCMessageType_AudioMatch ||
                      msg.msgType == GCMessageType_VideoMatch);

    return isReceipt;
}


// 发送消息回执
- (void)send19MessageReceipt:(GCMessage *)msg isOffline:(BOOL)isOffline
{
    // 离线消息返回
    if (isOffline) {
        return;
    }

    BOOL isReceipt = [self isReceiptMessage:msg];

    if (!isReceipt) {
        return;
    }

    int32_t kind = 0;

    if ([msg.content isKindOfClass:[GCSystemMessageContent class]]) {
        GCSystemMessageContent *sContent = (GCSystemMessageContent *)msg.content;
        kind = (int32_t)sContent.type;
    }else if([msg.content isKindOfClass:[GCRtcMessageContent class]]){
        GCRtcMessageContent *rtcContent = (GCRtcMessageContent *)msg.content;
        kind = (int32_t)rtcContent.event;
    }



    [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
    }]send19MessageReceipt:(int32_t)msg.msgType msgId:msg.msgId fromId:msg.fromId type:kind] ;


}


- (BOOL)handlerDuplicateRtcMsg:(GCMessage *)msg isOffline:(BOOL)isOffline
{
    // 离线消息返回
    if (isOffline) {
        return YES;
    }

    BOOL isReceipt = [self isReceiptMessage:msg];

    if(!isReceipt) return YES;

    if (GCRtcClient.defaultClient.latestResponseMsgId == msg.msgId) {
        // 消息重复
        return NO;
    }

    // 保存最新的消息
    GCRtcClient.defaultClient.latestResponseMsgId  = msg.msgId;

    return YES;

}


#pragma mark - 🌺🌺🌺收到消息
/// 收到消息处理
- (BOOL)didReceivedRtcMessage:(GCMessage *)msg isOffline:(BOOL)isOffline {


    // 过滤自己的非挂断消息
    if (msg.isSender) {
        // 挂断消息不过滤，因为目前离线消息有可能返回另一台设备收到的邀请消息，所以需要通过离线的挂断消息来过滤之前的邀请消息
        GCRtcMessageContent *model = msg.content;
        if (model.event < GCRtcEventHangup) return NO;
    }
    // 过滤不支持类型的通话  群聊通话
    if (msg.conversationType != GCConversationTypeChat) {
        MWLog(@"收到不支持类型的通话：%@", [msg yy_modelToJSONObject]);
        [self sendMessageWithEvent:(GCRtcEventUnsupported)];
        return NO;
    }

    //处理消息回执行
    [self send19MessageReceipt:msg isOffline:isOffline];

    // 语音速配消息
    if (msg.msgType == GCMessageType_AudioMatch ||
        msg.msgType == GCMessageType_VideoMatch) {
        
        // 防止重复的消息
        BOOL canNext = [self handlerDuplicateRtcMsg:msg isOffline:isOffline];
        if (!canNext) {
            return NO;
        }

        QX9_GCRtcViewModel_MY7 *vm = QX9_GCRtcViewModel_MY7.new;
        vm.callType = (msg.msgType == GCMessageType_AudioMatch) ? GCCallTypeAudioMatch: GCCallTypeVideoMatch;
        vm.entrance =  (msg.msgType == GCMessageType_AudioMatch) ? GCRtcEntranceAudioMatch : GCRtcEntranceVideoMatch;
        vm.matchStatus = GCRtcMatchStatusMatching;

        self.vm = vm;

        [self didReceivedMatchMsg:msg];

        return NO;
    }

    if (msg.msgType == GCMessageType_NewMatchMsg) {
        [self didReceiveNewMathcMsg:msg];
        return NO;
    }

    if(msg.msgType == GCMessageType_TerminaMatchMsg){
        [self didReceiveTerminaMathcMsg:msg];
        return NO;
    }

    // 过滤无效消息
    GCRtcMessageContent *model = msg.content;
    switch (msg.msgType) {
        case GCMessageType_RtcAudio:
        case GCMessageType_AudioMatch:
            model.callType = GCCallTypeAudio;
            break;
        case GCMessageType_AudioEnergy:
            model.callType = GCCallTypeAudioEnergy;
            break;
        case GCMessageType_VideoEnergy:
            model.callType = GCCallTypeVideoEnergy;
            break;
        default:
            if ((model.entrance == GCRtcEntranceVideoRecommend) || model.entrance == GCRtcEntranceVideoRecommendSecretly) {
                model.callType = GCCallTypeVideoRecommend;
            } else {
                model.callType = GCCallTypeVideo;
            }
            break;
    }
    if (!model.roomId.length ) {
        MWLog(@"-------------------------- 收到无效的Rtc消息：%@ --------------------------", model.yy_modelToJSONObject);
        return NO;
    }
    // 消息分发处理
    [self onReceivedRtcMessage:msg isOffline:isOffline];
    return NO;
}




#pragma mark - 拉取完离线，开始处理队列里的消息
- (void)didFinishedFetchOfflineMsgs {
    // 将队列里的消息按时间进行重新排序，保证优先处理先收到的消息
    NSArray *msgArray = [self.msgs sortedArrayUsingComparator:^NSComparisonResult(GCMessage *obj1, GCMessage *obj2) {
        return obj1.timestamp > obj2.timestamp ? NSOrderedDescending : NSOrderedAscending;
    }];
    // 遍历消息进行分发处理
    for (GCMessage *msg in msgArray) {
        GCRtcMessageContent *model = msg.content;
        // 判断当前消息所对应的通话是否已结束
        if (![GCDatabase getMessageWithContentId:model.contentId msgType:msg.msgType]) {
            // 未结束，则对消息进行处理
            [self onReceivedRtcMessage:msg isOffline:YES];
        }
    }
    // 移除队列消息
    [self.msgs removeAllObjects];
}




#pragma mark - 消息分发处理
- (void)onReceivedRtcMessage:(GCMessage *)msg isOffline:(BOOL)isOffline {

    GCRtcMessageContent *model = msg.content;
    switch (model.event) {
            // 收到邀请信息
        case GCRtcEventInvite: {
            [self didReceivedInviteMsg:msg];
        }
            break;

            // 收到邀请回执
        case GCRtcEventResponseInvite: {
            [self didReceivedResponseInviteMsg:msg];
        }
            break;

            // 对方接听
        case GCRtcEventAnswer: {
            [self didReceivedAnswerMsg:msg];
        }
            break;

            // 对方成功加入房间
        case GCRtcEventJoinedRoom: {
            [self didReceivedJoinedRoomMsg:msg];
        }
            break;

            // 对方摄像头状态变化
        case GCRtcEventCameraStatus: {
            [self didReceivedCameraStatusMsg:msg];
        }
            break;



            // 对方结束通话
        default:
            // contentId就是RoomId，每次发起通话都是唯一的，所以用contentId作为每个通话的唯一挂断标识，防止重复插入挂断消息
            if (![GCDatabase getMessageWithContentId:model.contentId msgType:msg.msgType]) {
                [GCDatabase insertMessage:msg updateConversation:!isOffline];
                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedChatMessage object:msg];
                [self didReceivedEndCallMsg:msg];
            }
            break;
    }
}




#pragma mark - 收到通话邀请
- (void)didReceivedInviteMsg:(GCMessage *)msg {
    
    if (self.vm.status == GCCallStatusDefault || self.vm.status == GCCallStatusFinished){
        
    }else{
        return;
    }
    
    // 过滤消息
    if ([self isTimeoutMsg:msg]) return;
    if (![self isCurrentRtcMsg:msg replayEndIfNotCurrent:YES]) return;

    MWLog(@"-------------------------- 收到音视频通话邀请 --------------------------");

    GCRtcMessageContent *content = msg.content;
    if (content.callType == GCCallTypeNone) {
        MWToast.showMsg(@"收到通话邀请异常，请联系技术排查问题");
        return;
    }
    
    //    MWLogCategory(MOLogCategoryRtc, @"收到语音通话邀请：%@", [model yy_modelToJSONObject]);
    QX9_GCRtcViewModel_MY7 *vm = [QX9_GCRtcViewModel_MY7 calleeModelWithReceivedMsg:msg];
    // 发送回执消息
    [self replyMessageWithEvent:(GCRtcEventResponseInvite) receivedMsg:msg];
    // 启动通话
    [self startCall:vm completion:nil];
}




#pragma mark - 收到通话邀请回执
- (void)didReceivedResponseInviteMsg:(GCMessage *)msg {
    // 过滤掉无效的消息
    if ([self isTimeoutMsg:msg]) return;
    if (![self isCurrentRtcMsg:msg replayEndIfNotCurrent:YES]) return;
    MWLog(@"-------------------------- 收到通话邀请回执消息 --------------------------");
//    MWLogCategory(MOLogCategoryRtc, @"收到回执消息：%@", [model yy_modelToJSONObject]);
    if (self.vm.status == GCCallStatusDialing) {
        self.vm.status = GCCallStatusInviting;
    }
}




#pragma mark - 对方接听
- (void)didReceivedAnswerMsg:(GCMessage *)msg {


    // 过滤掉无效的消息
    if ([self isTimeoutMsg:msg]) return;
    if (![self isCurrentRtcMsg:msg replayEndIfNotCurrent:YES]) return;
    MWLog(@"-------------------------- 收到对方接听消息 --------------------------");
    //        MWLogCategory(MOLogCategoryRtc, @"收到接听消息：%@", [model yy_modelToJSONObject]);
    if (self.vm.status != GCCallStatusInviting && self.vm.status != GCCallStatusDialing) return;
    self.vm.status = GCCallStatusConnecting;
    [self.player answerAction];
    // 加入房间
    [self.engine joinRoom:self.vm.channel.roomId token:self.vm.channel.token userId:self.vm.local.user.userId remoteView:self.vm.isAudio ? nil : self.callVc.callView.remoteView];
}




#pragma mark - 对方加入房间
- (void)didReceivedJoinedRoomMsg:(GCMessage *)msg {


    // 过滤掉无效的消息
    if ([self isTimeoutMsg:msg]) return;
    if (![self isCurrentRtcMsg:msg replayEndIfNotCurrent:YES]) return;
    MWLog(@"-------------------------- 收到对方加入房间消息 --------------------------");
//        MWLogCategory(MOLogCategoryRtc, @"收到对方加入房间消息：%@", [model yy_modelToJSONObject]);
    if (msg.timestamp/1000.0 > self.vm.startTime && (ServerTimestamp > msg.timestamp)) self.vm.startTime = (int64_t)(ServerTimestamp/1000.0);
    self.vm.remote.isJoinRoom = YES;
    [self joinedRoomSuccess];
    // 成功接听
    [self reportAcceptSuccessEvent];
}




#pragma mark - 对方摄像头状态变化
- (void)didReceivedCameraStatusMsg:(GCMessage *)msg {


    // 过滤掉无效的消息
    if ([self isTimeoutMsg:msg]) return;
    if (![self isCurrentRtcMsg:msg replayEndIfNotCurrent:YES]) return;
    MWLog(@"-------------------------- 收到摄像头状态变化消息 --------------------------");
//        MWLogCategory(MOLogCategoryRtc, @"收到对方加入房间消息：%@", [model yy_modelToJSONObject]);
    GCRtcMessageContent *model = msg.content;
    self.vm.remote.cameraEnable = model.cameraEnable;
}




#pragma mark - 对方结束通话
- (void)didReceivedEndCallMsg:(GCMessage *)msg {
    if ([self isTimeoutMsg:msg]) return;
    GCRtcMessageContent *model = msg.content;
    if (msg.isSender) {
        MWLog(@"-------------------------- 收到自己结束通话的消息：%@ --------------------------", model.contentId);
    } else {
        MWLog(@"-------------------------- 收到对方结束通话的消息：%@ --------------------------", model.contentId);
    }
    //    MWLogCategory(MOLogCategoryRtc, @"收到对方结束通话的消息：%@", [model yy_modelToJSONObject]);
    if ([self isCurrentRtcMsg:msg replayEndIfNotCurrent:NO]) {
        self.vm.endTime = msg.timestamp;
        // toast提示
        if (self.vm.local.isCaller) {
            if (model.event == GCRtcEventBusy) {
                // 视频推荐弹窗，不toast，有弹窗提示了
                if ((model.entrance != GCRtcEntranceVideoRecommend || model.entrance != GCRtcEntranceVideoRecommendSecretly)) {
//                    [self toastMsg:@"对方忙线中" priority:(MWToastPriorityMedium)];
                    [self toastMsg:@"对方网络不佳，请稍后再试" priority:(MWToastPriorityMedium)];
                }
            } else if (model.event == GCRtcEventReject) {
                [self reportRemoteRejectEvent];
                [self toastMsg:@"对方已拒绝" priority:(MWToastPriorityMedium)];
//                [self toastMsg:@"对方网络不佳，请稍后再试" priority:(MWToastPriorityMedium)];
            }
        }
        [self endCall:model.event isEndder:msg.isSender];
    }
}

+ (void)reportRejectCall
{
    
}



#pragma mark - 🌺🌺🌺过滤消息
/// 过滤超时消息
- (BOOL)isTimeoutMsg:(GCMessage *)msg {
    if (ServerTimestamp - msg.timestamp >= 60000) {
        MWLog(@"-------------------------- 收到过期的通话消息:%@ --------------------------", msg.yy_modelToJSONObject);
//        MWLogCategory(MOLogCategoryRtc, @"收到过期的语音通话邀请：%@", [model yy_modelToJSONObject]);
        return YES;
    }
    return NO;
}


/// 过滤非当前通话
- (BOOL)isCurrentRtcMsg:(GCMessage *)msg replayEndIfNotCurrent:(BOOL)reply {
    GCRtcMessageContent *model = msg.content;
    // 收到异常状态的通话消息（本地的通话状态已结束，但对方状态还未结束），告诉对方该通话已结束
    if (self.vm && ![model.roomId isEqualToString:self.vm.channel.roomId]) {
        // 速配通话
        if (self.vm.isMatch) {
            // 后台匹配，可以接听电话，并结束匹配
            if (self.vm.matchStatus == GCRtcMatchStatusBackgroundMatching) {
                [self endMatch];


                return YES;
            }
        }
//        MWLogCategory(MOLogCategoryRtc, @"收到异常的接听消息：%@", [model yy_modelToJSONObject]);
        if (reply)  [self replyMessageWithEvent:(GCRtcEventBusy) receivedMsg:msg];
        return NO;
    }
    return YES;
}




#pragma mark - 🌺🌺收到速配消息
- (void)didReceivedMatchMsg:(GCMessage *)msg {


    GCSystemMessageContent *content = msg.content;
    switch (content.type) {
            // 匹配成功通知
        case GCSystemContentType_MatchSuccess: {
                // 如果已退出匹配，则忽略
                if (self.vm.matchStatus == GCRtcMatchStatusNone || self.vm.matchStatus == GCRtcMatchStatusSuccess) {
                    MWLog(@"-------------------------- 匹配异常：%lld , matchStatus:%lu--------------------------", msg.conversationId, self.vm.matchStatus);
                    return;
                }
                MWLog(@"-------------------------- 匹配成功：%lld --------------------------", msg.conversationId);
                [self.vm matchWithReceivedMsg:msg];
                self.engine = nil;


                // 弹出控制器
                [self showCallVc];
            if (self.vm.isAudio) {
                // 语音通话，直接加入房间，视频通话需要等初始化本地相机后再加入，否则会引起死锁问题
                [self.engine joinRoom:self.vm.channel.roomId token:self.vm.channel.token userId:self.vm.local.user.userId remoteView:self.vm.isAudio ? nil : self.callVc.callView.remoteView];
            }else{
                // 视频需要打点
                [QX9_GCDataUtils_MY7 reportEvent:UEvent_Match_Video_Click targetId:self.vm.remote.user.userId];
            }
            
            
        }
            break;

            // 匹配超时通知
        case GCSystemContentType_MatchTimeout: {
            if (self.vm.matchStatus == GCRtcMatchStatusMatching) {
                // 如果仍然停留在速配页面，则重新发起速配
                [self startMatching];
            } else {
                // 如果处于后台等待中，则超时直接结束匹配
                self.vm.matchStatus = GCRtcMatchStatusNone;
                self.vm = nil;
               
            }
        }
            break;

        default:
            break;
    }
}




// 新速配通知  content ：房间号
- (void)didReceiveNewMathcMsg:(GCMessage *)msg{
    
    if (self.vm.status == GCCallStatusDefault || self.vm.status == GCCallStatusFinished){
        
    }else{
        return;
    }

    if ([self isTimeoutMsg:msg]) return;

    // 没有roomId，会闪退
   // if (![self isCurrentRtcMsg:msg replayEndIfNotCurrent:YES]) return;
    MWLog(@"-------------------------- 收到视频速配消息 --------------------------");
    //    MWLogCategory(MOLogCategoryRtc, @"收到语音通话邀请：%@", [model yy_modelToJSONObject]);
   // GCMatchMessageContent *content = msg.content;
    QX9_GCRtcViewModel_MY7 *vm = [QX9_GCRtcViewModel_MY7 makeFakeChatVmWithMsg:msg];

    // 启动通话
   // [self startCall:vm completion:nil];
    [self startMatchCallVc:vm completion:nil];

}




- (void)didReceiveTerminaMathcMsg:(GCMessage *)msg{

    // 女的关闭弹窗， 男的关闭速配状态
    GCMatchMessageContent *content = msg.content;

    [[NSNotificationCenter defaultCenter] postNotificationName:GCNotification_DidReceivedTerminationMatch object:nil];
    NSString *message = content.message;
    if(message){
        MWToast.showMsg(message);
    }

    
}


@end
