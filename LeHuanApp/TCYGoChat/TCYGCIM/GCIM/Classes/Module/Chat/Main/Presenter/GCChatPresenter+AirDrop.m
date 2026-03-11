//
//  GCChatPresenter+AirDrop.m
//  GCIM
//
//  Created by alfie on 2022/3/25.
//

#import "GCChatPresenter+AirDrop.h"
#import "QX9_GCAirDropDetailViewController_MY7.h"

@implementation GCChatPresenter (AirDrop)

#pragma mark - 点击空投消息
- (void)selectedAirDropMessage:(GCMessage *)msg {
    GCAirDropMessageContent *content = msg.content;
    // 不可领取状态，直接跳转空投详情
    if (content.status > GCAirDropStatusUnreceived) {
        QX9_GCAirDropDetailViewController_MY7 *detailVc = QX9_GCAirDropDetailViewController_MY7.new;
        detailVc.eventId = content.eventId;
        [self.viewController.navigationController pushViewController:detailVc animated:YES];
        return;
    }
    
    // 领取空投
    __weak typeof(self) weakSelf = self;
    [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
               
        GCAirdropStatus status = [[response.data valueForKey:@"status"] intValue];
        // 已领取、已抢光、已过期，直接跳转空投详情
        if (status > GCAirDropStatusUnreceived) {
            [weakSelf updateAirDrop:content status:status];
        }
    }] makeHudOption:(MWProgressHudOptionAll)] receiveAirDrop:content.eventId];
}


#pragma mark - GCAirDropFloatViewDelegate 点击空投浮窗
- (void)tapActionOnAirDropFloatView:(QX9_GCAirDropFloatView_MY7 *)airDropFloatView {
    
    GCAirDropMessageContent *content = self.chatVm.airDrops.firstObject;
    // 领取空投
    WeakSelf(self);
    [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
               
        GCAirdropStatus status = [[response.data valueForKey:@"status"] intValue];
        // 已领取、已抢光、已过期，从队列中移除
        if (status > GCAirDropStatusUnreceived) {
            [weakself updateAirDrop:content status:status];
        }
    }] makeHudOption:(MWProgressHudOptionAll)] receiveAirDrop:content.eventId];
}


#pragma mark - 空投倒计时事件
- (void)onAirDropTimerAction {
    // 获取第一个空投
    GCAirDropMessageContent *model = self.chatVm.airDrops.firstObject;
    switch (model.getAirDropStatus) {
            // 已领取、领取完毕、已过期，移除队列
        case GCAirDropStatusDone:
        case GCAirDropStatusExpired:
        case GCAirDropStatusReceived:
            [self removeAirDrop:model];
            break;

            // 未领取
        default: {
            // 这里如果不处于倒计时状态，可以停止定时器节约资源，后面优化
            [self.airDropFloatView updateRemainingTime:model.startTime - ServerTimestamp];
        }
            break;
    }
}


#pragma mark - 空投队列
/// 获取空投队列
- (void)getUnreceivedAirDrops {
    // 过滤非群聊
    if (self.chatVm.conversation.type != GCConversationTypeGroupChat) return;
    
    __weak typeof(self) weakSelf = self;
    [[[[self.api makeSuccessHandler:^(MWResponseModel *response) {
                        
        // 这里拿到数据后不能直接赋值，需要一个个添加到队列，否则有概率会跟消息里的空投冲突，造成数据丢失
        [weakSelf addAirDrops:response.data];

    }] makeDataClass:GCAirDropMessageContent.class] makeDataKeyPath:@"data.items"] getUnreceivedAirDrops:self.chatVm.conversation.conversationId];
}

/// 添加一组空投到队列
- (void)addAirDrops:(NSArray <GCAirDropMessageContent *> *)airDrops {
    if (!airDrops.count) return;
    for (GCAirDropMessageContent *content in airDrops) {
        [self addAirDrop:content updateFloatView:NO];
    }
    [self updateAirDropFloatView];
}

/// 添加一个空投到队列
- (void)addAirDrop:(GCAirDropMessageContent *)content updateFloatView:(BOOL)updateFloatView {
    // 过滤不可领取的状态
    if (content.getAirDropStatus != GCAirDropStatusUnreceived) return;
    // 计算要插入到队列中的位置
    if (!self.chatVm.airDrops.count) {
        // 队列中没有空投，就直接插入
        [self.chatVm.airDrops addObject:content];
        if (updateFloatView) [self updateAirDropFloatView];
        return;
    }
    BOOL isAdded = NO;
    if (ServerTimestamp - content.startTime > 0) {
        // 不需要等待，从队列的前面开始遍历比较快
        for (int i = 0; i < self.chatVm.airDrops.count; i++) {
            GCAirDropMessageContent *model = self.chatVm.airDrops[i];
            // 如果是同一个Id，代表是重复数据需要过滤
            if (content.eventId == model.eventId) return;
            if (content.expireTime < model.expireTime) {
                isAdded = YES;
                [self.chatVm.airDrops insertObject:content atIndex:i];
                break;
            }
        }
    } else {
        // 需要等待空投，从队列最后开始遍历比较快
        for (int i = (int)(self.chatVm.airDrops.count - 1); i >= 0; i--) {
            GCAirDropMessageContent *model = self.chatVm.airDrops[i];
            // 如果是同一个Id，代表是重复数据需要过滤
            if (content.eventId == model.eventId) return;
            if (content.expireTime < model.expireTime) {
                isAdded = YES;
                [self.chatVm.airDrops insertObject:content atIndex:i];
            }
        }
    }
    // 都没添加成功，说明content的过期时间是最大的，直接添加在数组最后
    if (!isAdded) {
        [self.chatVm.airDrops addObject:content];
    }
    if (updateFloatView) {
        [self updateAirDropFloatView];
    }
}

/// 移除空投
- (void)removeAirDrop:(GCAirDropMessageContent *)content {
    if (!content) return;
    // 从队列中移除
    for (int i = 0; i < self.chatVm.airDrops.count; i++) {
        GCAirDropMessageContent *model = self.chatVm.airDrops[i];
        // Id相同，则移除
        if (content.eventId == model.eventId) {
            [self.chatVm.airDrops removeObject:model];
            break;
        }
        // 因为空投是按时间排序，如果过期时间小于当前空投时间，则后面不可能再出现相同的空投了，直接return
        if (content.expireTime < model.expireTime) {
            [self updateAirDropFloatView];
            return;
        }
    }
    // 继续检查队列的第一个空投是否有效，如果无效，继续移除
    GCAirDropMessageContent *model = self.chatVm.airDrops.firstObject;
    if (model && model.getAirDropStatus != GCAirDropStatusUnreceived) {
        [self removeAirDrop:model];
        return;
    }
    // 更新浮窗
    [self updateAirDropFloatView];
}


#pragma mark - 更新空投状态
- (void)updateAirDrop:(GCAirDropMessageContent *)airDrop status:(GCAirDropStatus)status {
    airDrop.status = status;
    MWDS_Sync(airDrop, status);
    [GCDatabase updateAirDropStatus:airDrop];
    // 移出空投队列
    [self removeAirDrop:airDrop];
}


#pragma mark - 收到空投被领取完的通知，更新队列
- (void)didReceivedAirDropDone:(NSNotification *)notification {
    GCMessage *msg = notification.object;
    GCSystemMessageContent *content = msg.content;
    int64_t eventId = [content.payload[@"id"] longLongValue];
    // 从队列中移除
    for (int i = 0; i < self.chatVm.airDrops.count; i++) {
        GCAirDropMessageContent *model = self.chatVm.airDrops[i];
        // Id相同，则移除
        if (eventId == model.eventId) {
            [self.chatVm.airDrops removeObject:model];
            break;
        }
    }
    // 继续检查队列的第一个空投是否有效，如果无效，继续移除
    GCAirDropMessageContent *model = self.chatVm.airDrops.firstObject;
    if (model && model.getAirDropStatus != GCAirDropStatusUnreceived) {
        [self removeAirDrop:model];
        return;
    }
    // 更新浮窗
    [self updateAirDropFloatView];
}


#pragma mark - 更新空投浮窗
- (void)updateAirDropFloatView {
    // 过滤非群聊
    if (self.chatVm.conversation.type != GCConversationTypeGroupChat) return;
    if (self.chatVm.airDrops.count) {
        // 存在空投队列，展示浮窗
        [self.airDropFloatView attachData:self.chatVm.airDrops];
        // 启动定时器
        if (!self.timer.isValid) [self.timer fire];
    } else {
        // 没有空投队列，隐藏浮窗
        MWRemoveView(_airDropFloatView);
        // 停止定时器
        [_timer invalidate];
    }
}

/// 将空投浮窗置于最前，避免被遮挡
- (void)bringAirDropFloatViewToFront {
    if (_airDropFloatView.superview) {
        [_airDropFloatView.superview bringSubviewToFront:_airDropFloatView];
    }
}

@end
