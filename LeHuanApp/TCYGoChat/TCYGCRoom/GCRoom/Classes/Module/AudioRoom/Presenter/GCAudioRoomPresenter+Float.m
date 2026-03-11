//
//  GCAudioRoomPresenter+Float.m
//  GCRoom
//
//  Created by alfie on 2022/4/20.
//

#import "GCAudioRoomPresenter+Float.h"
#import "GCAudioRoomPresenter+Room.h"

@implementation GCAudioRoomPresenter (Float)

#pragma mark - 浮窗显示/隐藏
/// 显示浮窗
- (void)showRoomFloatView {
    QX9_GCRoomFloatView_MY7 *floatView = self.roomFloatView;
    if (!floatView) {
        floatView = QX9_GCRoomFloatView_MY7.new;
        floatView.delegate = self;
        self.roomFloatView = floatView;
    }
    [floatView attachData:self.roomVm];
    [UIApplication.sharedApplication.delegate.window addSubview:floatView];
}

/// 隐藏浮窗
- (void)hideFloatView {
    if (!self.roomFloatView) return;
    if (self.roomFloatView.superview) [self.roomFloatView removeFromSuperview];
    self.roomFloatView = nil;
}


#pragma mark - GCRoomFloatViewDelegate
/// 点击退出按钮
- (void)exitActionOnFloatView:(QX9_GCRoomFloatView_MY7 *)floatView {
    [UIApplication.sharedApplication.delegate.window endEditing:YES];
    // 娱乐房 直接退出
    if (self.roomVm.mode != GCRoomModeFamily) {
        [self leaveRoom:GCLeaveRoomOptionDefault newOwnerId:0 completion:nil];
        return;
    }
    // 家族语聊房 需要判断角色
    NSMutableArray *onMicFamilyMembers = self.roomVm.onMicFamilyMembersExclusiveMe;
    if (self.roomVm.mode == GCRoomModeFamily && self.roomVm.localMember.familyRoomRole == GCFamilyRoomRoleOwner) {
        // 如果自己是房主
        if (onMicFamilyMembers.count) {
            // 如果非自己的麦上家族成员>0，弹出指定房主弹窗
            [self showSelectOwnerView:onMicFamilyMembers];
        } else {
            // 弹出确认弹窗
            [MWAlerter alertSheetTitle:@"关闭房间" msg:@"你是该房间房主哦，退出后将会关闭该语聊房" leftTitle:@"取消" leftAction:nil rightTitle:@"关闭房间" rightAction:^(MWAlerter *alerter) {
                // 离开房间
                [self leaveRoom:GCLeaveRoomOptionDefault newOwnerId:0 completion:nil];
            } hideWhenTouchOutside:YES];
        }
    } else {
        // 离开房间
        [self leaveRoom:GCLeaveRoomOptionDefault newOwnerId:0 completion:nil];
    }
}

/// 点击房间封面，房间进入前台
- (void)roomCoverActionOnFloatView:(QX9_GCRoomFloatView_MY7 *)floatView {
    [UIApplication.sharedApplication.delegate.window endEditing:YES];
    [self onForegroundRoomMode];
}





@end
