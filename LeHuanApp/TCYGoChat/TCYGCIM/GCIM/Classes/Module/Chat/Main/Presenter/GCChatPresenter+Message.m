//
//  GCChatPresenter+Message.m
//  GCIM
//
//  Created by alfie on 2022/1/18.
//
//  处理消息业务逻辑

#import "GCChatPresenter+Message.h"
#import "GCChatPresenter+Cell.h"
#import "GCChatPresenter+AirDrop.h"
#import <GCPublic/GCGiftModel.h>
#import <GCPublic/GoChat.h>
#import <GCPublic/GCCommonDatabase.h>
#import <GCPublic/GCGiftVapView.h>
#import <GCGift/QX9_GCRedPacket_MY7.h>
#import <GCPublic/GCMsgQuestionModel.h>
#import <GCPublic/GCMessage+Logic.h>
#import <GCPublic/QX9_GCEventUploadUtil_MY7.h>
#import "GCSocketClient.h"
#import "GCShitiGiftReceiveTostView.h"
#import "GCShitiGiftReceiveTostViewQueueManager.h"
#import "QX9_GCDataUtils_MY7.h"
#import "QX9_GCChatViewController_MY7.h"
#import "GCApplicationProxy.h"

@implementation GCChatPresenter (Message)

#pragma mark - 消息时间配置
- (void)configMessageShowWithMessage:(GCMessage *)message preMessage:(GCMessage *)preMessage {
    [message observePointExpiredIfNeeded];
//    [message observeExpiredIfNeeded];
    if (!preMessage) {
        message.showCellTime = YES;
    } else if (llabs(message.timestamp - preMessage.timestamp) > 60*1000) {
        message.showCellTime = YES;
    } else {
        message.showCellTime = NO;
    }
}

- (void)configMessagePrevious:(GCMessage *)message {
    if (self.chatVm.conversation.type != GCConversationTypeChat) {
        return;
    }
    for (GCMessage *msg in self.chatVm.data.reverseObjectEnumerator) {
        if (msg.timestamp > message.timestamp) {//通常不会有
            continue;
        }
        if (msg.msgType == GCMessageType_System) {
            continue;
        }
        if (msg.isSender) {
            break;
        }
        message.previous = msg;
        break;
    }
}

#pragma mark - 清空消息角标
- (void)clearBadge:(MWResponseBlock)completion {
    // 如果有新消息，消息标记为已读
    if (self.chatVm.hasNewMsg) {
        self.chatVm.hasNewMsg = NO;
        [GCBadgeService clearBadgeForConversation:self.chatVm.conversation completion:completion];
    }
}


#pragma mark - 消息已读
/// 将会话所有消息置为已读
- (void)markAllMessagesAsRead {
    if (self.chatVm.conversation.type == GCConversationTypeChat) {
        // 单聊需要调用接口已读
        [GoChat.resendService markMsgsAsReadIfNeeded];
    } else {
        // 群聊不做接口已读，只需要本地更新已读
        [GCDatabase markReceivedMessagesAsReadWithConversation:self.chatVm.conversation completion:nil];
    }
}

/// 指定消息置为已读，避免太频繁调用接口，需要延迟处理（后面再实现）
- (void)markMsgAsReadIfPossible:(GCMessage *)msg {
    if (msg.isRead || msg.isSender || msg.conversationId <= 0) return;
    if (self.chatVm.conversation.type == GCConversationTypeChat)  {
        // 单聊需要调用接口已读
        [GCApi.new markMsgAsReadWithConversationId:self.chatVm.conversation.conversationId type:self.chatVm.conversation.type msgIds:@[@(msg.msgId)]];
    } else {
        // 群聊不做接口已读，只需要本地更新已读
        [GCDatabase markMessagesAsRead:@[@(msg.msgId)]];
    }
}


#pragma mark - 加载消息
/// 加载本地消息，每次加载20条
- (void)getLocalMessageWithDirection:(GCSearchDirection)direction {
    __weak typeof(self)weakSelf = self;
    
    if (self.chatVm.indexMsg &&
        self.chatVm.indexMsg.conversationId == self.chatVm.conversation.conversationId &&
        self.chatVm.indexMsg.conversationType == self.chatVm.conversation.type) {
        int64_t startTime = self.chatVm.indexMsg.timestamp;
        [GCDatabase getMessagesWithIndexMsg:self.chatVm.indexMsg completion:^(MWResponseModel *response) {
            [weakSelf.tableView.mj_header endRefreshing];
            if (response.isSuccess) {
                [weakSelf loadMsgSuccess:response.data startTime:startTime];
            }
        }];
        return;
    }
    
    GCMessage *msg = direction == GCSearchDirectionTimeDown ? self.chatVm.data.firstObject : self.chatVm.data.lastObject;

    int64_t startTime = msg ? msg.timestamp : ServerTimestamp;
    [GCDatabase getMessagesWithConversationId:self.chatVm.conversation.conversationId conversationType:self.chatVm.conversation.type timestamp:startTime direction:direction count:20 completion:^(MWResponseModel *response) {
        [weakSelf.tableView.mj_header endRefreshing];
        if (response.isSuccess) {
            [weakSelf loadMsgSuccess:response.data startTime:startTime];
        }
    }];
}

/// 取到数据后统一处理界面
- (void)loadMsgSuccess:(NSArray <GCMessage *>*)localMessages startTime:(int64_t)startTime {
    NSLog(@"数据库--获取MessageTable-%@",localMessages.firstObject.displayContent);
    // 没有数据了
    if (!localMessages.count) {
        ///延迟释放header 避免结束刷新动作没有完成就被释放 造成刷新offset没回到原位的问题
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            self.tableView.mj_header = nil;
        });
        self.loadMsgLastTime = startTime;
        [self showCardView];
        // 自动添加搭讪消息
        [self autoAddOherDaShanMessage];
        return;
    }
    
    if (localMessages.count < 20) {
        [self showCardView];
    }

    // 添加数据
    __block NSInteger positionRow = localMessages.count - 1;
    [localMessages enumerateObjectsUsingBlock:^(GCMessage * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        [self.chatVm.data insertObject:obj atIndex:0];
        
        if (self.chatVm.indexMsg && self.chatVm.indexMsg.msgId == obj.msgId) {
            positionRow = localMessages.count - 1 - idx;
        }
    }];

    [localMessages enumerateObjectsUsingBlock:^(GCMessage * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        NSInteger index = [self.chatVm.data indexOfObject:obj];
        NSInteger preIndex = index - 1;
        [self configMessageShowWithMessage:obj preMessage:preIndex>=0 ? self.chatVm.data[preIndex] : nil];
    }];

    [self reloadTableView];
    [self.tableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:positionRow inSection:0] atScrollPosition:UITableViewScrollPositionTop animated:NO];
    GCMessage *lastMsg = self.chatVm.data.lastObject;
    [self addReceiveMsgsToTable];
    self.loadMsgLastTime = lastMsg ? lastMsg.timestamp : startTime;
    if (self.chatVm.conversation.type == GCConversationTypeChat) {
        GCMessage *msg =  [GCDatabase getLastGiftMsgWithConversationId:self.chatVm.conversation.conversationId conversationType:self.chatVm.conversation.type].data;
        if (msg && !msg.isSender) {
            GCGiftMessageContent *content = msg.content;
            [self.vapView addGiftModel:[GCGiftModel yy_modelWithJSON:content.gift]  priority:GCGiftDisplayPriorityLow];
        }
    }
}


#pragma mark - 收到消息
/// 收到线上消息的通知
- (void)didReceivedMessage:(NSNotification *)notification {
    GCMessage *msg = notification.object;
    if (!msg || msg.conversationId != self.chatVm.conversation.conversationId || msg.conversationType != self.chatVm.conversation.type) return;
    self.chatVm.hasNewMsg = YES;
    [self markMsgAsReadIfPossible:msg];
    [self receiveNewMessage:msg];

    if (msg.conversationType == GCConversationTypeGroupChat && msg.atIds.length) {
        NSArray *atIds = [msg.atIds componentsSeparatedByString:@","];
        if ([atIds containsObject:@(MWCache.user.userId)] || [atIds containsObject:[NSString stringWithFormat:@"%lld",MWCache.user.userId]]) {
            [self showAtTipWithMsg:msg];
        }
    }

    // 收到新消息，更新亲密度
//    [self pollingIntimacyIfPossible:YES];
    
    switch (msg.msgType) {
            // 礼物消息
        case GCMessageType_Gift: {
            GCGiftMessageContent *content = msg.content;
            GCGiftModel *msgGift = [GCGiftModel yy_modelWithJSON:content.gift];
            msgGift.greeting = content.greeting;
            if (msgGift.type == GCGiftTypeShiti && !msg.isSender) {
                //实物
                WeakSelf(self);
                NSDictionary * param = @{
                };
                [[[[self.api makeCompletionHandler:^(MWResponseModel *response) {
                    StrongSelf(self);
                    if (response.isSuccess) {
                        
                        NSMutableArray<NSString *> *thanks = [NSMutableArray array];
                        
                        for (NSString *str in response.data[@"thanks"]) {
                            [thanks addObject:str];
                        }
                        
                        self.chatBar.barHeaderView.realGiftBot = YES;
//                        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_RealGiftBot object:nil];
                        
                        //这里打开弹出GCShitiGiftSentTostView
                        GCShitiGiftReceiveTostView *toastView = [[GCShitiGiftReceiveTostView alloc] init];
                        
                        NSDictionary *ext = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"type":@(1)};
                        [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_receive rtcExt:ext targetId:MWCache.user.userId];
                        
                        toastView.thanks = thanks;
                        msgGift.greeting = content.greeting;
                        toastView.model = msgGift;
                        toastView.okBlock = ^{
                            toastView.model.thanks;
                            [self sendTextMessage:toastView.model.thanks];
                            NSDictionary *ext = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"type":@(2)};
                            [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_receive rtcExt:ext targetId:MWCache.user.userId];
                        };
                        
//                        if ([self.class isKindOfClass:[GoChat currentVc].class] || [self.class isKindOfClass:GCChatPresenter.class] ) {
                        if ([[GoChat currentVc] isKindOfClass:QX9_GCChatViewController_MY7.class]) {
                            // 使用队列管理器来显示，确保不叠加
                            
                            // 清空已处理的数据
                            [Glob_ShititostDic setValue:[NSMutableArray array] forKey:[NSString stringWithFormat:@"%lld",self.chatVm.conversation.user.userId]];
                            [[NSUserDefaults standardUserDefaults] setObject:Glob_ShititostDic forKey:@"Glob_ShititostDic_Key"];
                            [[NSUserDefaults standardUserDefaults] synchronize];
                            
                            [[GCShitiGiftReceiveTostViewQueueManager sharedManager] enqueueAndShowToastView:toastView inView:self.viewController.view];
                        }

                    } else {
                        MWToast.showMsg(response.msg);
                    }
                }] makeParameters:param] makeReqOp:(GCReqOp_shiwu_realGiftList)] SOCKET];
            }
            
            GCGiftDisplayPriority priority = GCGiftDisplayPriorityLow;
            if (content.userId == MWCache.user.userId) {
                priority = GCGiftDisplayPriorityNormal;
            }
            if (msg.fromId == MWCache.user.userId) {
                priority = GCGiftDisplayPriorityHigh;
            }
            
            [self.vapView addGiftModel:msgGift priority:priority];
            if (msg.conversationType == GCConversationTypeGroupChat) {
                [self comboAnimationView];
                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_ReceiveGiftMessageCombo object:msg];
//                [self.comboAnimationView showWithGiftMessage:msg];
            }
        }
            break;
            
            // 红包消息
        case GCMessageType_Redpacket: {
            if (msg.conversationType != GCConversationTypeGroupChat) break;
            GCRedPacketMessageContent *content = msg.content;
            WeakSelf(self);
            [[[self.api makeCompletionHandler:^(MWResponseModel *response) {
                if (response.isSuccess) {
                    ///如果是终态，红包数据存入消息body
                    GCRedPacketInfo *packetInfo = response.data;
                    if (packetInfo.receivedCoinNum > 0) {
                        packetInfo.redPacket.status = GCRedPacketStatus_Recived;
                    }
                    if (content.status == GCRedPacketStatus_None && packetInfo.redPacket.status == GCRedPacketStatus_Normal) {
                    } else {
                        if (content.status != packetInfo.redPacket.status) {
                            content.status = packetInfo.redPacket.status;
                            content.reciveCoin = packetInfo.receivedCoinNum;
                            MWDS_Sync(content, status.reciveCoin);
                            [GCDatabase updateMessage:msg property:@"content"];
//                            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedMessageChange object:msg];
                        }
                    }
                    [weakself addCircleOpenRedPackets:@[packetInfo.redPacket]];
                    
                }
            }] makeDataClass:GCRedPacketInfo.class] getRedPacketReceiveInfoWithId:content.rId];
        }
            break;
            
            // 收到空投消息，添加到空投队列
        case GCMessageType_AirDrop: {
            if (msg.conversationType != GCConversationTypeGroupChat) break;
            [self addAirDrop:msg.content updateFloatView:YES];
            [self.vapView addAirDrop];
        }
            break;
            
        case GCMessageType_System10001: {
            
            
        }
            
            
        default:
            break;
    }
}

/// 收到离线消息
- (void)finishedFetchOffline:(NSNotification *)notification {

    MWResponseModel *response = notification.object;
    NSArray *data = response.data;
    if (!data.count) return;
    GCMessage *msg = data.firstObject;
    if (msg.conversationId != self.chatVm.conversation.conversationId || msg.conversationType != self.chatVm.conversation.type) return;
    self.chatVm.hasNewMsg = YES;
    for (GCMessage *msg in data) {
        [self receiveNewMessage:msg];
    }
    
    if (self.chatVm.conversation.type == GCConversationTypeChat) {
        // 单聊，需要清空一次角标，拉完离线后会自动做接口已读标记
        [self clearBadge:nil];
    } else {
        // 群聊不做接口已读，只需要本地更新已读
        [GCDatabase markReceivedMessagesAsReadWithConversation:self.chatVm.conversation completion:nil];
    }
}

/// 收到某条消息变化通知
- (void)didReceivedMessageChange:(NSNotification *)notification {
    GCMessage *msg = notification.object;
    if (!msg || msg.conversationId != self.chatVm.conversation.conversationId || msg.conversationType != self.chatVm.conversation.type) return;

    NSArray *arrayData = self.chatVm.data.copy;
    [arrayData enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(GCMessage * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.msgId == msg.msgId) {
            *stop = YES;
            [self.chatVm.data replaceObjectAtIndex:idx withObject:msg];
            [self updateCellWithIndex:idx];
        }
    }];
}

/// 收到消息处理
- (void)receiveNewMessage:(GCMessage *)message {
    [message sender];
    if (message.content.top) {
        [self showTopMsgWithMsg:message];
    }

    if (self.loadMsgLastTime == 0) {
        ///还在加载数据
        if (!self.receiveMsgs) {
            self.receiveMsgs = [NSMutableArray new];
        }
        [self.receiveMsgs addObject:message];
        return;
    }
    
    [self addMessage:message];

}

- (void)addReceiveMsgsToTable {
    for (GCMessage *msg in self.receiveMsgs) {
        if (self.loadMsgLastTime >= msg.timestamp) {
            ///接收到的消息时间小于拉取本地数据的最大时间
            continue;
        }
        __block BOOL hasSame = NO;
        [self.chatVm.data enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(GCMessage * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if (obj.msgId == msg.msgId) {
                hasSame = YES;
                *stop = YES;
            }
        }];
        if (hasSame) {
            continue;
        }
        [self.chatVm.data addObject:msg];
        [self.addedIndexPaths addObject:[NSIndexPath indexPathForRow:self.chatVm.data.count - 1 inSection:0]];
    }
    [self.receiveMsgs removeAllObjects];
    if (self.addedIndexPaths.count) {
        [self reloadDelay];
    }
}

- (void)addMessage:(GCMessage *)message {
    if (self.loadMsgLastTime >= message.timestamp) {
        ///接收到的消息时间小于拉取本地数据的最大时间
        return;
    }
    __block BOOL hasSame = NO;
    [self.chatVm.data enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(GCMessage * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.msgId == message.msgId) {
            hasSame = YES;
            *stop = YES;
        }
    }];
    if (hasSame) {
        return;
    }
    [self configMessageShowWithMessage:message preMessage:self.chatVm.data.lastObject];
    [self.chatVm.data addObject:message];

    if (self.chatVm.conversation.type == GCConversationTypeChat) {
        [self addCellWithIndexPaths:@[[NSIndexPath indexPathForRow:self.chatVm.data.count - 1 inSection:0]]];
        if (self.chatVm.data.count - self.tableView.indexPathsForVisibleRows.lastObject.row <= 6) {
            if ([self.tableView numberOfRowsInSection:0] > 0) {
                NSIndexPath *indexPath = [NSIndexPath indexPathForRow:([self.tableView numberOfRowsInSection:0]-1) inSection:0];
                [self.tableView scrollToRowAtIndexPath:indexPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
            }
        }
    } else {
        [self.addedIndexPaths addObject:[NSIndexPath indexPathForRow:self.chatVm.data.count - 1 inSection:0]];
        [self reloadDelay];
    }
}

static BOOL reloading = NO;
- (void)reloadDelay {
    if (reloading) {
        return;
    }
    reloading = YES;
    __block BOOL needScrollToBottom = self.chatVm.data.count - self.tableView.indexPathsForVisibleRows.lastObject.row <= 6;// 不可见消息数量小于6条的情况，直接定位到最新消息

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        NSArray *array = self.addedIndexPaths.copy;
        [self.addedIndexPaths removeAllObjects];
        if (!needScrollToBottom) {
            CGFloat tableViewCSH = self.tableView.contentSize.height;
            CGFloat cshCount = tableViewCSH - self.tableView.contentSize.height;
            CGFloat contentOffsetY = self.tableView.contentOffset.y - cshCount;
            CGFloat height = Screen_H;
            CGFloat bottomOffset = self.tableView.contentSize.height - contentOffsetY;
            
            if (bottomOffset <= height + 1) {
                //在最底部
                needScrollToBottom = YES;
            } else {
                //距离最底部超过一个屏幕高
            }
        }

        [self addCellWithIndexPaths:array];
        if (needScrollToBottom) {
            
            if ([self.tableView numberOfRowsInSection:0] > 0) {
                NSIndexPath *indexPath = [NSIndexPath indexPathForRow:([self.tableView numberOfRowsInSection:0]-1) inSection:0];
                [self.tableView scrollToRowAtIndexPath:indexPath atScrollPosition:UITableViewScrollPositionBottom animated:array.count < 4];
            }
        }
        reloading = NO;
    });

}


#pragma mark - 删除消息
- (void)deleteMessage:(GCMessage *)message {
    if (self.chatVm.playVoiceMsg && self.chatVm.playVoiceMsg.msgId == message.msgId) {
        self.chatVm.playVoiceMsg = nil;
        [MWAudioPlayer stop];
        return;
    }
    // 如果删除的是音视频消息，需要更新列表
    if ([message.content isKindOfClass:GCRtcMessageContent.class]) {
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_UpdateRtcCallList object:nil];
    }
    [GCDatabase deleteMessage:message updateConversation:YES];
    [self.chatVm.data removeObject:message];
    [self reloadTableView];
}

- (void)deleteAllConversationMessage:(NSNotification *)notification {
    if (self.chatVm.playVoiceMsg) {
        self.chatVm.playVoiceMsg = nil;
        [MWAudioPlayer stop];
        return;
    }

    GCConversation *conversation = notification.object;
    if (conversation && conversation.conversationId == self.chatVm.conversation.conversationId && conversation.type == self.chatVm.conversation.type) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.chatVm.data removeAllObjects];
            [self reloadTableView];
        });
    }
}


#pragma mark - 撤回消息
- (void)recallMessage:(GCMessage *)message {
    if (!message.recallEnable) return;
    if (self.chatVm.playVoiceMsg && self.chatVm.playVoiceMsg.msgId == message.msgId) {
        self.chatVm.playVoiceMsg = nil;
        [MWAudioPlayer stop];
        return;
    }

    __weak typeof(self) weakSelf = self;
    [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
        
        // 插入一条撤回消息的提示消息
        BOOL editEnable = (message.msgType == GCMessageType_Text || message.msgType == GCMessageType_Reply);
        GCRecallMessageContent *content = [GCSystemMessageContent recallContentWithRelationMsgId:message.msgId isSender:YES editEnable:editEnable recallTimestamp:ServerTimestamp];
        GCMessage *msg = [GCMessage messageWithConversationType:message.conversationType conversationId:message.conversationId from:message.fromId to:message.toId content:content];
        msg.timestamp = message.timestamp;
        msg.showCellTime = message.showCellTime;
        [GCDatabase insertMessage:msg updateConversation:NO];
        [GCDatabase deleteMessage:message updateConversation:YES];
        [weakSelf.chatVm.data replaceObjectAtIndex:[weakSelf.chatVm.data indexOfObject:message] withObject:msg];
        [weakSelf reloadTableView];
        // 添加撤回消息的倒计时操作，5分钟后不可编辑
        if (content.editEnable) [GoChat.timerService addRecallMsg:msg];

    }] makeHudOption:(MWProgressHudOptionOnlyMessage)] recallMessage:message];
}

/// 收到对方撤回消息的通知
- (void)didReceivedRecallMessage:(NSNotification *)notification {
    
    GCMessage *msg = notification.object;
    int64_t recallMsgId = [(GCSystemMessageContent *)msg.content relationMsgId];
    if (self.chatVm.playVoiceMsg && self.chatVm.playVoiceMsg.msgId == recallMsgId) {
        self.chatVm.playVoiceMsg = nil;
        [MWAudioPlayer stop];
    }
    
    for (GCMessage *model in self.chatVm.data) {
        if (model.msgId == recallMsgId) {
            msg.showCellTime = model.showCellTime;
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.chatVm.data replaceObjectAtIndex:[self.chatVm.data indexOfObject:model] withObject:msg];
                [self reloadTableView];
            });
            return;
        }
    }
    
}


#pragma mark - 举报消息
- (void)reportMessage:(GCMessage *)message {
    [self.viewController.view endEditing:YES];// 关闭键盘
    [GCReportModuleService reportMessagae:message completion:nil];
}


#pragma mark - 发送消息
/// 发送消息
- (void)sendMessage:(GCMessage *)model progress:(void (^)(float progress))progress {
    
    // 已经注销toast
    if (self.chatVm.conversation.user.revoked == GCAccountRevokedStatusRevoked) {
        MWToast.showMsg(GCKey_AccountRevokedTip);
        return;
    }

    if (self.chatVm.conversation.type == GCConversationTypeGroupChat && self.chatVm.conversation.family.muteStatus == GCFamilyMemberMuteTypeMute && self.chatVm.conversation.family.rmMuteTime > ServerTimestamp) {
        MWToast.showMsg(@"你已被禁言，暂不可发言");
        return;
    }
    
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat && self.chatVm.conversation.family.status == GCFamilyStatusFreeze) {
        if (self.chatVm.conversation.family.role == GCFamilyMemberRoleTypeLeader) {
            [GCReportModuleService requestFamilyFreedStatus:self.chatVm.conversation.family.account familyId:self.chatVm.conversation.family.familyId showAlert:YES appealStatusComplete:^(GCFamilyStatus status, id model, NSString *account) {
                
            }];
        } else {
            MWToast.showMsg(@"家族暂被冻结，请联系族长申请");
        }
        return;
    }

    [self addMessage:model];

    if(![GCModuleService isSocketConnected]){
        [GCSocketClient.defaultClient connect];
    }
    
    WeakSelf(self);
    [self.api sendMessage:model progress:progress completion:^(MWResponseModel *response) {
        if (response.isSuccess) {
            // 发送成功
            if (model.content.top) {
                [weakself showTopMsgWithMsg:model];
            }
            if (self.chatVm.conversation.isTop == false) {
                int cccc = [[Global_F_TriggerTopDic valueForKey:[NSString stringWithFormat:@"%lld",self.chatVm.conversation.user.userId]] intValue];
                if (cccc == 0) {
                    [Global_F_TriggerTopDic setValue:@(1) forKey:[NSString stringWithFormat:@"%lld",self.chatVm.conversation.user.userId]];
                }else{
                    cccc = cccc+1;
                    [Global_F_TriggerTopDic setValue:@(cccc) forKey:[NSString stringWithFormat:@"%lld",self.chatVm.conversation.user.userId]];
                }
            }
        } else {
            // 发送失败
            if(response.code == GCSystemContentType_RiskViolation ||
               response.code == GCSystemContentType_RiskCivilized ||
               response.code == GCSystemContentType_ADVERTISE){
                //风控提示
                
            }else{
               
                if (response.msg.length > 0) {
                    MWToast.showMsg(response.msg);
                }else{
//                    MWToast.showMsg(@"发送失败,请检查网络");x
                }
            }
            
        }
    }];
}

/// 重发消息
- (void)resendMessage:(GCMessage *)message progress:(void (^)(float progress))progress {
    if (self.chatVm.conversation.family.muteStatus == GCFamilyMemberMuteTypeMute && self.chatVm.conversation.family.rmMuteTime > ServerTimestamp) {
        MWToast.showMsg(@"你已被禁言，暂不可发言");
        return;
    }
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat && self.chatVm.conversation.family.status == GCFamilyStatusFreeze) {
        if (self.chatVm.conversation.family.role == GCFamilyMemberRoleTypeLeader) {
            [GCReportModuleService requestFamilyFreedStatus:self.chatVm.conversation.family.account familyId:self.chatVm.conversation.family.familyId showAlert:YES appealStatusComplete:^(GCFamilyStatus status, id model, NSString *account) {
                
            }];
        } else {
            MWToast.showMsg(@"家族暂被冻结，请联系族长申请");
        }
        return;
    }


    //重新发送，修改消息的发送时间
    message.timestamp = ServerTimestamp;
    WeakSelf(self);
    [self.api sendMessage:message progress:progress completion:^(MWResponseModel *response) {
        if (response.isSuccess) {
            // 发送成功，更新亲密度
    //        [weakSelf pollingIntimacyIfPossible:YES];
            if (message.content.top) {
                [weakself showTopMsgWithMsg:message];
            }
            
            //上报任务完成
            if (weakself.chatVm.conversation.type == GCConversationTypeGroupChat && (weakself.chatVm.conversation.conversationId != MWCache.user.family.familyId || MWCache.user.family.familyId == 0)) {
                
                if (message.msgType == GCMessageType_Text || message.msgType == GCMessageType_At || message.msgType == GCMessageType_Image || message.msgType == GCMessageType_Video || message.msgType == GCMessageType_Reply || message.msgType == GCMessageType_QuestionAnswer || message.msgType == GCMessageType_Voice) {
                    //聊天室 互动上报
                    [[QX9_GCEventUploadUtil_MY7 new] uploadEvent:GCEventType_task_square targetId:weakself.chatVm.conversation.conversationId];
                }
                
            }
            if (self.chatVm.conversation.type == GCConversationTypeChat) {
                
                if (message.msgType == GCMessageType_Text || message.msgType == GCMessageType_At || message.msgType == GCMessageType_Image || message.msgType == GCMessageType_Video || message.msgType == GCMessageType_Reply || message.msgType == GCMessageType_QuestionAnswer || message.msgType == GCMessageType_Voice) {
                    //私信女 互动上报
                    [[QX9_GCEventUploadUtil_MY7 new] uploadEvent:GCEventType_task_private_msg targetId:weakself.chatVm.conversation.user.userId];
                }
            }
            
        } else {
            // 发送失败
//            MWToast.showMsg(response.msg);
        }
    }];
}

/// 发送文本消息
- (void)sendTextMessage:(NSString *)text {
    // 检查账号状态...
    
    // 检查已注销状态
    if (self.chatVm.conversation.user.revoked == GCAccountRevokedStatusRevoked) {
        MWToast.showMsg(GCKey_AccountRevokedTip);
        return;
    }
    
    //去除空格
    NSString *string = [text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (!string.length) {
        MWToast.showMsg(@"请输入内容");
        return;
    };
    
    if (self.chatVm.replyMsg) {
        [self sendReplyMessage:string];
        return;
    }
    
    NSString *atMems = self.chatVm.atMembersId.count ? [self.chatVm.atMembersId componentsJoinedByString:@","] : nil;
    // 构造消息
    GCMessageContent *content = [GCMessageContent contentWithText:string memberIds:atMems];
    
    content.top = self.chatVm.isToTopMsg;
    GCMessage *message = [GCMessage sendMessageWithConversationType:self.chatVm.conversation.type conversationId:self.chatVm.conversation.conversationId content:content];
    
    if (self.chatVm.isToTopMsg) {
        self.chatVm.topTopMsg = NO;
    }
    // 清空输入框
    [self.chatBar clearInputText];
    // 发送消息
    [self sendMessage:message progress:nil];
}

/// 发送回复消息
- (void)sendReplyMessage:(NSString *)text {
    GCMessage *replyMsg = self.chatVm.replyMsg;
    
    GCMessageType replyMsgType = replyMsg.msgType;
    NSString *replyContent = replyMsg.content.modelToDto;
    if (replyMsg.msgType == GCMessageType_Reply) {///回复 回复消息 类型为sendType
        GCReplyMessageContent *replybody = (GCReplyMessageContent *)replyMsg.content;
        replyMsgType = replybody.replyType;
        replyContent = replybody.replyContent;
    }
    
    NSString *atMems = self.chatVm.atMembersId.count ? [self.chatVm.atMembersId componentsJoinedByString:@","] : nil;

    GCMessageContent *textContent = [GCMessageContent contentWithText:text memberIds:atMems];
    GCMessageContent *content = [GCMessageContent contentWithReplyMsgID:replyMsg.msgId msgType:replyMsgType msgSendId:replyMsg.fromId msgTime:replyMsg.timestamp msgContent:replyContent sendMessageContent:textContent];
    content.top = self.chatVm.isToTopMsg;
    GCMessage *message = [GCMessage sendMessageWithConversationType:self.chatVm.conversation.type conversationId:self.chatVm.conversation.conversationId content:content];
    // 清空输入框
    [self.chatBar clearInputText];
    ///清空回复消息
    self.chatVm.replyMsg = nil;
    // 发送消息
    [self sendMessage:message progress:nil];
}

/// 发送图片消息
- (void)sendImageMessage:(NSString *)path size:(CGSize)size fileLength:(NSInteger)fileLength original:(BOOL)originall {
    if (!path.length) return;
    GCMessageContent *content = [GCMessageContent contentWithImage:path size:size fileLength:fileLength original:originall];
    GCMessage *message = [GCMessage sendMessageWithConversationType:self.chatVm.conversation.type conversationId:self.chatVm.conversation.conversationId content:content];
    [self sendMessage:message progress:^(float progress) {
        
    }];
}

/// 发送fen图片消息
- (void)sendImageFenMessage:(NSString *)path size:(CGSize)size fileLength:(NSInteger)fileLength original:(BOOL)originall {
    if (!path.length) return;
    
    [[[[[self.api makeParameters:@{@"targetId":@(self.chatVm.conversation.user.userId)}] makeReqOp:(GCReqOp_PicBurnAfterReading)] makeSuccessHandler:^(MWResponseModel *response) {
//        MsgId  int64
//        Secret string
        if (response.isSuccess) {
            GCMessage *msg = [GCMessage yy_modelWithJSON:response.data];
            
            GCMessageContent *content = [GCMessageContent contentWithImagefen:path size:size fileLength:fileLength original:originall];
            
            GCMessage *message = [GCMessage sendMessageWithConversationType:self.chatVm.conversation.type conversationId:self.chatVm.conversation.conversationId content:content];
            {
                // 6301: 发布
                NSDictionary *ext = @{@"msgId":@(msg.msgId),@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11)};
                [QX9_GCDataUtils_MY7 reportEvent:UEvent_ephemeral_media_send_Click rtcExt:ext targetId:self.chatVm.conversation.user.userId];
            }
            message.msgId = msg.msgId;
            message.secret = msg.secret;
            [self sendMessage:message progress:nil];
            
            // 6302: 发布成功
            NSDictionary *ext = @{@"msgId":@(msg.msgId),@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11)};
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_ephemeral_publish_success rtcExt:ext targetId:self.chatVm.conversation.user.userId];
        }else{
            MWToast.showMsg(response.msg);
            
            // 6303: 发布失败
            NSDictionary *ext = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11)};
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_ephemeral_publish_fail rtcExt:ext targetId:self.chatVm.conversation.user.userId];
        }
        
    }] makeFailureHandler:^(MWResponseModel *response) {
        
        MWToast.showMsg(response.msg);
        
        // 6303: 发布失败（网络错误等）
        NSDictionary *ext = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11)};
        [QX9_GCDataUtils_MY7 reportEvent:UEvent_ephemeral_publish_fail rtcExt:ext targetId:self.chatVm.conversation.user.userId];
        
    }] SOCKET];
}

/// 发送语音消息
- (void)sendVoiceMessage:(NSString *)path duration:(int)duration {
    if (!path.length) return;
    GCMessageContent *content = [GCMessageContent contentWithVoice:path duration:duration];
    GCMessage *message = [GCMessage sendMessageWithConversationType:self.chatVm.conversation.type conversationId:self.chatVm.conversation.conversationId content:content];
    [self sendMessage:message progress:nil];
}

/// 发送视频消息
- (void)sendVideoMessage:(NSString *)path coverUrl:(NSString *)coverUrl size:(CGSize)size fileLength:(NSInteger)fileLength duration:(int)duration {
    if (!path.length) return;
    GCMessageContent *content = [GCMessageContent contentWithVideo:path coverImage:coverUrl size:size fileLength:fileLength duration:duration];
    GCMessage *message = [GCMessage sendMessageWithConversationType:self.chatVm.conversation.type conversationId:self.chatVm.conversation.conversationId content:content];
    [self sendMessage:message progress:nil];
}

/// 发送红包系统消息
- (void)sendRedPacketSystemWithSenderId:(int64_t)senderId senderName:(NSString *)senderName coin:(int64_t)coin {

    NSMutableArray *sendArray1 = NSMutableArray.new;
    GCServiceTipMessageModel *model11 = [GCServiceTipMessageModel modelWithText:@"你领取了" linkType:GCSystemContentLinkType_None color:nil targetId:0];
    [sendArray1 addObject:model11];
    
    GCServiceTipMessageModel *model12 = [GCServiceTipMessageModel modelWithText:senderName linkType:GCSystemContentLinkType_User color:@"FFDF6F" targetId:senderId];
    [sendArray1 addObject:model12];

    GCServiceTipMessageModel *model13 = [GCServiceTipMessageModel modelWithText:[NSString stringWithFormat:@"的红包，%lld金币已到账",coin/100] linkType:GCSystemContentLinkType_None color:nil targetId:0];
    [sendArray1 addObject:model13];
    
    GCServiceTipMessageContent *sysContent = [GCServiceTipMessageContent new];
    sysContent.type = GCSystemContentType_Service;
    sysContent.tipsArray = @[sendArray1];
    GCMessage *msg = [GCMessage messageWithConversationType:self.chatVm.conversation.type conversationId:self.chatVm.conversation.conversationId from:self.chatVm.conversation.conversationId to:MWCache.user.userId content:sysContent];
    [GCDatabase insertMessage:msg updateConversation:YES];
    [self.chatVm.data addObject:msg];
    self.chatVm.conversation.latestMessage = self.chatVm.data.lastObject;
    [self reloadTableView];
    
}

- (void)sendHeartbeatMessage {
    /*
     恭喜，你的魅力吸引了小哥哥，12小时内回消息还可收到他的神秘礼物

     上传更多照片、录制语音签名能获得跟多搭讪和积分哦~
     */

    
    
//    NSMutableArray *sendArray = NSMutableArray.new;
//    GCServiceTipMessageModel *model = [GCServiceTipMessageModel new];
//    model.text = @"牵线成功，给对方发消息可领取系统红包礼物噢～ 发语音和完善相册可提高对方回复的概率～";
//    [sendArray addObject:model];
    

//    NSMutableArray *sendArray1 = NSMutableArray.new;
//    GCServiceTipMessageModel *model11 = [GCServiceTipMessageModel new];
//    model11.text = @"查看我的收益";
//    model11.linkType = GCSystemContentLinkType_Income;
//    model11.color = @"FFDF6F";
//    [sendArray1 addObject:model11];
//
//    GCServiceTipMessageModel *model12 = [GCServiceTipMessageModel new];
//    model12.text = @"（5元可提现）";
//    [sendArray1 addObject:model12];
//
//    NSMutableArray *sendArray2 = NSMutableArray.new;
//    GCServiceTipMessageModel *model21 = [GCServiceTipMessageModel new];
//    model21.text = @"立即完善相册";
//    model21.linkType = GCSystemContentLinkType_UploadPhoto;
//    model21.color = @"FFDF6F";
//    [sendArray2 addObject:model21];

    NSString *str1 = @"0{2:0{2:牵线成功，给对方发消息可领取系统红包礼物噢～ 发语音和完善相册可提高对方回复的概率～";
    NSString *str2 = [NSString stringWithFormat:@"%ld{2:0{2:查看我的收益|2|0{2:0{2:（5元可提现）",GCSystemContentLinkType_Income];
    NSString *str3 = [NSString stringWithFormat:@"%ld{2:0{2:立即完善相册",GCSystemContentLinkType_UploadPhoto];

    GCSystemMessageContent *content = [GCSystemMessageContent contentWithTipsTextArray:@[str1,str2,str3]];
//    content.type = GCSystemContentType_Service;
//    content.tipsArray = @[sendArray,sendArray1,sendArray2];
    GCMessage *msg = [GCMessage messageWithConversationType:self.chatVm.conversation.type conversationId:self.chatVm.conversation.conversationId from:self.chatVm.conversation.conversationId to:MWCache.user.userId content:content];
    [GCDatabase insertMessage:msg updateConversation:YES];
    [self.chatVm.data addObject:msg];
    self.chatVm.conversation.latestMessage = self.chatVm.data.lastObject;
    [self reloadTableView];
    [self.tableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:self.chatVm.data.count - 1 inSection:0] atScrollPosition:(UITableViewScrollPositionBottom) animated:YES];

}

/// 发送问答-问消息
- (void)sendQAQuestionMessage {
//#if DEBUG
////    [self sendHeartbeatMessage];
//    [GCApi createWelcome];
//    return;
//#endif
    // 已经注销toast
    if (self.chatVm.conversation.user.revoked == GCAccountRevokedStatusRevoked) {
        MWToast.showMsg(GCKey_AccountRevokedTip);
        return;
    }
    if (ServerTimestamp - MWCache.qaForbidTime < 60*60*1000) {
        MWToast.showMsg(@"您的问答过于频繁，请1小时后再试");
        return;
    }
    
    NSArray *array = [GCDatabase getTenMinQAMsgWithConversationId:self.chatVm.conversation.conversationId conversationType:self.chatVm.conversation.type].data;
    
    if (array.count >= 5) {
        MWCache.qaForbidTime = ServerTimestamp;
        MWToast.showMsg(@"您的问答过于频繁，请1小时后再试");
        return;
    }
    
    GCMsgQuestionModel *model =  MWCache.msgQuestionModelList.questions[arc4random()%MWCache.msgQuestionModelList.questions.count];
    if (!model) {
        MWToast.showMsg(@"发送失败");
        return;
    }
    GCMessageContent *content = [GCMessageContent contentWithQA:model.desc isQuestion:YES answers:model.answers.yy_modelToJSONObject answersIndex:0];
    GCMessage *message = [GCMessage sendMessageWithConversationType:self.chatVm.conversation.type conversationId:self.chatVm.conversation.conversationId content:content];
    [self sendMessage:message progress:nil];
}

/// 发送问答-答消息
- (void)sendQAAnswerMessage:(GCMessage *)msg answerIndex:(int32_t)answerIdx {
    GCQuestionAnswerMessageContent *msgContent = msg.content;
    msgContent.answerIndex = answerIdx;
    msgContent.answerToMsgId = msg.msgId;
    [GCDatabase updateMessage:msg property:@"content"];
    GCQuestionAnswerMessageContent *content = GCQuestionAnswerMessageContent.new;
    content.desc = msgContent.desc;
    content.isQuestion = NO;
    content.answerToMsgId = msg.msgId;
    content.answerIndex = answerIdx;
    content.answers = msgContent.answers;
    GCMessage *message = [GCMessage sendMessageWithConversationType:self.chatVm.conversation.type conversationId:self.chatVm.conversation.conversationId content:content];
    [self sendMessage:message progress:nil];
//    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedMessageChange object:msg];
}

/// 发送骰子消息
- (void)sendDiceMessage:(int)value {
    GCDiceMessageContent *content = GCDiceMessageContent.new;
    content.value = value;
    GCMessage *message = [GCMessage sendMessageWithConversationType:self.chatVm.conversation.type conversationId:self.chatVm.conversation.conversationId content:content];
    [self sendMessage:message progress:nil];
}

/// 发送猜拳消息
- (void)sendFingerGuessingMessage:(int)value {
    GCFingerGuesssingMessageContent *content = GCFingerGuesssingMessageContent.new;
    content.value = value;
    GCMessage *message = [GCMessage sendMessageWithConversationType:self.chatVm.conversation.type conversationId:self.chatVm.conversation.conversationId content:content];
    [self sendMessage:message progress:nil];
}

/// 发送音视频邀请消息
- (void)sendRtcInviteMessage:(GCCallType)callType {
    GCRtcInviteMessageContent *content = [GCRtcInviteMessageContent new];
    content.callType = callType;
    GCMessage *msg = [GCMessage sendMessageWithConversationType:self.chatVm.conversation.type conversationId:self.chatVm.conversation.conversationId content:content];
    [self sendMessage:msg progress:nil];
}

#pragma mark - 自动添加对方的搭讪消息

- (void)autoAddOherDaShanMessage
{
    
    //NSMutableArray <GCMessage *>* dashaMessages = [NSMutableArray array];
    
   
    // 检查已注销状态
    if (self.chatVm.conversation.user.revoked == GCAccountRevokedStatusRevoked) {
        MWToast.showMsg(GCKey_AccountRevokedTip);
        return ;
    }
    
    if(self.chatVm.rollChat == nil){
        return ;
    }
    
    if(self.chatVm.rollChat.userID != self.chatVm.conversation.conversationId){
        return ;
    }
    // 没有消息才插入搭讪语句
    if(self.chatVm.data.count >0){
        return ;
    }
    
    // 构造文本消息
    if(self.chatVm.rollChat.content.length >0){
        // 构造消息
        GCMessageContent *content = [GCMessageContent contentWithText:self.chatVm.rollChat.content memberIds:nil];
        GCMessage *message = [GCMessage messageWithConversationType:self.chatVm.conversation.type conversationId:self.chatVm.conversation.conversationId from:self.chatVm.conversation.conversationId to:MWCache.user.userId content:content];
        MWResponseModel *response = [GCDatabase insertMessage:message updateConversation:YES];
        if (response.code == GCResponseCodeDataBaseInsertFailedAlreadExist){
            
        }
       // NSNotification *notification = [[NSNotification alloc] init];
       // notification.object = message;
       // [self didReceivedMessage:notification];
       // [dashaMessages addObject:message];
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedChatMessage object:message];
    }
    
    // 构建 语音消息
    
    
    // 构建 图片消息
    
}

- (void)fenLookUpdateExpired:(NSNotification *)notification{
    GCMessage *msg = notification.object;
    
    for (GCMessage *dataMsg in self.chatVm.data) {
        if (dataMsg.msgType == GCMessageType_Image_fen) {
            if (msg.msgId == dataMsg.msgId) {
                
                ((GCImagefenMessageContent *)dataMsg.content).remoteUrl = @"";
                
//                [GCDatabase updateMessage:dataMsg];
                
                dispatch_async(dispatch_get_main_queue(), ^{
                    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_MessagereloadTableView object:msg];
                });
                
                
            }
        }
    }
    
}

- (void)didReceivedServerRtcCallTime:(NSNotification *)notification
{
    GCMessage *noteMessage = notification.object;
    GCRtcMessageContent *noteMessageContent = noteMessage.content;
    
    if (!noteMessage ||
        !noteMessageContent ||
        ![noteMessageContent isKindOfClass:GCRtcMessageContent.class]) {
        return;
    }
    
    for (GCMessage *msg in self.chatVm.data.reverseObjectEnumerator) {
        if (![msg.content isKindOfClass:GCRtcMessageContent.class]) {
            continue;
        }
        GCRtcMessageContent *content = msg.content;
        if (msg.msgId == noteMessage.msgId &&
            [content.roomId isEqualToString:noteMessageContent.roomId]) {
            content.serverTime = noteMessageContent.serverTime;
            break;
        }
    }
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(.4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        MWSafePerformOnMainThead(^{
            [self.tableView reloadData];
        });
    });
}


@end
