//
//  GCAudioRoomPresenter+Timer.m
//  GCRoom
//
//  Created by alfie on 2022/4/29.
//

#import "GCAudioRoomPresenter+Timer.h"

@implementation GCAudioRoomPresenter (Timer)

#pragma mark - Getter
/// 定时器
- (AFTimer *)timer {
    if (!_timer) {
        _timer = [AFTimer timerWithTimeInterval:1 target:self selector:@selector(timerAction) userInfo:nil repeats:YES forMode:NSRunLoopCommonModes];
    }
    return _timer;
}


#pragma mark - 定时器事件源
/// 添加定时器事件源
- (void)addTimerAction:(GCAudioRoomTimerActions)action {
    self.roomVm.timerActions |= action;
    if (!self.timer.isValid) {
        MWLog(@"-------------------------- 启动定时器 --------------------------");
        [self.timer fire];
    }
}

/// 移除定时器事件源
- (void)removeTimerAction:(GCAudioRoomTimerActions)action {
    self.roomVm.timerActions &= ~action;
    if (self.roomVm.timerActions == 0) {
        [self.timer invalidate];
        MWLog(@"-------------------------- 停止定时器 --------------------------");
    }
}


#pragma mark - 定时器事件
- (void)timerAction {
    // 用户掉线倒计时更新
    if (self.roomVm.timerActions & GCAudioRoomTimerActionOffline) {
        [self onOfflineTimerAction];
    }
    // 上麦邀请倒计时更新
    if (self.roomVm.timerActions & GCAudioRoomTimerActionOnMicInvitation) {
        [self onMicInvitationTimerAction];
    }
}

/// 处理掉线倒计时更新
- (void)onOfflineTimerAction {
    BOOL hasOffLine = NO;
    int64_t serverTimestamp = ServerTimestamp;
    for (GCRoomMicModel *mic in self.roomVm.mics) {
        if (mic.member.offlineTimestamp > serverTimestamp) {
            mic.member.offlineTimestamp = mic.member.offlineTimestamp;
            hasOffLine = YES;
        }
    }
    if (!hasOffLine) {
        [self removeTimerAction:(GCAudioRoomTimerActionOffline)];
    }
}

/// 处理上麦邀请倒计时更新
- (void)onMicInvitationTimerAction {
    if (self.roomVm.onMicInvitationRemainingTime <= 0) {
        [MWAlerter hideAlerterId:GCAlerterId_RoomOnMicInvitation];
        [self removeTimerAction:(GCAudioRoomTimerActionOnMicInvitation)];
        return;
    }
    [self.onMicInvitationView updateTime:--self.roomVm.onMicInvitationRemainingTime];
}


@end
