//
//  GCRtcClient+CallDelegate.m
//  GCRtc
//
//  Created by alfie on 2022/2/22.
//

#import "GCRtcClient+CallDelegate.h"
#import "GCRtcClient+Message.h"
#import "GCRtcClient+Engine.h"
#import <GCGift/QX9_GCChatGiftView_MY7.h>
#import "QX9_GCCallRetentionAlertView_MY7.h"
#import "TCYGCApi+Rtc.h"
#import "GCRtcClient+ReportEvent.h"
#import "MWCache+MemoryAndDisk.h"

BOOL Global_F_haveIn;
MWToast *Global_F_toast;

@implementation GCRtcClient (CallDelegate)


#pragma mark - GCCallViewDelegate
/// 拒绝/挂断/取消
- (void)hangupActionOnCallView:(GCCallView *)callView {
    
//    //主动点击
//    [[[[GCApi new] makeParameters:@{@"id":@(self.vm.channel.rtcId),@"room":self.vm.channel.roomId,@"hangup":@(YES)}] makeReqOp:(GCReqOp_RtcEnd)] SOCKET];
    
   // 速配拒绝
    if(self.vm.nativeEntrance == GCAppNativeRtcEntranceMatchFakeCall){
        
        if (self.vm.channel.rtcId && self.vm.channel.roomId) {
            //主动点击
            [[[[GCApi new] makeParameters:@{@"id":@(self.vm.channel.rtcId),@"room":self.vm.channel.roomId,@"hangup":@(YES)}] makeReqOp:(GCReqOp_RtcEnd)] SOCKET];
        }
       
        [self requestRejectMatchFakeCancel];
        
        return;
    }
    
    if (self.vm.status == GCCallStatusFinished) return;
    switch (self.vm.status) {
        case GCCallStatusDialing:
            // 拨号中：取消通话
            [self reportCancelEvent];
            
            [self endCall:GCRtcEventCancel isEndder:YES];
            break;

        case GCCallStatusInviting:
        case GCCallStatusConnecting:
            // 邀请中 判断通话身份：呼叫方-取消，被呼叫方-拒绝
        {
            GCRtcEvent rtcEvent = self.vm.local.isCaller ? GCRtcEventCancel : GCRtcEventReject;
            if(rtcEvent == GCRtcEventReject){
                [self reportRemoteRejectEvent];
            }else{
                [self reportCancelEvent];
            }
            
            [self endCall:rtcEvent isEndder:YES];
        }
            
            
            break;

        default:
            // 通话中 挂断
            //点击挂断弹出挽留弹窗
            [QX9_GCCallRetentionAlertView_MY7 showAlertView:^(NSInteger index) {
                if(index == 0){
                    
                    // 主动挂断
                    [self reportHangUpActiveEvent];
                    
                    [self endCall:GCRtcEventHangup isEndder:YES];
                }
            } withImgUrl:self.vm.remote.user.avatar];
            
           
            break;
    }
}

/// 接听
- (void)answerActionOnCallView:(GCCallView *)callView {
    
    // 速配假装接听
    if(self.vm.nativeEntrance == GCAppNativeRtcEntranceMatchFakeCall){
        
        [self requestMatchFakeAccept];
        return;
    }
    
    if (self.vm.status > GCCallStatusInviting) return;
    if (GCRoomModuleService.currentRoomVc) {
        MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"提示" msg:[NSString stringWithFormat:@"你当前正在语聊房内，现在接听%@聊天将离开语聊房", self.vm.isAudio ? @"语音" : @"视频"] leftTitle:@"取消" leftAction:nil rightTitle:@"确认离开并接听" rightAction:^(MWAlerter *alerter) {
            [GCRoomModuleService leaveRoom:GCLeaveRoomOptionServiceRoom];
            [self answerActionOnCallView:callView];
        } hideWhenTouchOutside:NO];
        maker.style.btnAxis = MWAlerterBtnConstraintAxisVerticalRight;
        maker.alerterId = GCAlerterId_RoomRtcBusyTip;
        maker.superView = GoChat.window;
        [MWAlerter alertMaker:maker];
        return;
    }
    self.vm.status = GCCallStatusConnecting;
    [self.player answerAction];
    
    Global_F_toast =  MWToast.showHud();
    Global_F_haveIn = NO;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if (Global_F_haveIn == YES) {
            //已经进去了，不管
        }else{
//            Global_F_toast.showMsg(@"对方网络不佳");
//            Global_F_toast =  MWToast.showHudAndMsg(@"对方网络不佳");
            [Global_F_toast hide];
            MWToast.showMsg(@"对方网络不佳");
            //
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_Type3Exception object:self.vm.channel.roomId];
        }
    });
    
    // 被呼叫方接听 需要发送接听消息给呼叫方
    [self sendMessageWithEvent:GCRtcEventAnswer];
//    MWLogCategory(MOLogCategoryRtc, @"准备加入房间");
//    [self.engine joinRoom:self.vm.channel.roomId token:self.vm.channel.token userId:self.vm.local.user.userId remoteView:self.vm.isAudio ? nil : self.callVc.callView.remoteView];
    
}

- (void)joinRoom:(NSNotification *)notification {
    GCRtcMessageContent *model = notification.object;
    if ([model.roomId isEqual:self.vm.channel.roomId]) {
        Global_F_haveIn = YES;
        [Global_F_toast hide];
        [self.engine joinRoom:self.vm.channel.roomId token:self.vm.channel.token userId:self.vm.local.user.userId remoteView:self.vm.isAudio ? nil : self.callVc.callView.remoteView];
    }
}

/// 静音
- (void)muteActionOnCallView:(GCCallView *)callView {
    [self enableMicrophone:!self.vm.local.microphoneEnable];
}

/// 扬声器
- (void)speakerActionOnCallView:(GCCallView *)callView {
    [self enableSpeaker:!self.vm.local.speakerEnable];
}

/// 切换摄像头
- (void)switchCameraActionOnCallView:(GCCallView *)callView {
    [self switchCamera];
}

- (void)beautyActionOnCallView:(GCCallView *)callView
{
    [self enableBeauty];
}

/// 关闭摄像头
- (void)enableCameraActionOnCallView:(GCCallView *)callView {
    [self enableCamera:!self.vm.local.cameraEnable];
}

/// 礼物
- (void)giftActionOnCallView:(GCCallView *)callView {
    [QX9_GCChatGiftView_MY7 showWithReciverId:self.vm.remote.user.userId conversationId:self.vm.remote.user.userId conversationType:GCConversationTypeChat roomId:0 familyMembers:nil inView:self.callVc.view];
}


/// 不看对方
- (void)lookOtherActionOnCallView:(GCCallView *)callView
{
    [self lookOther];
}

/// 缩放
- (void)scaleActionOnCallView:(GCCallView *)callView {
    [self animateToFloatView];
}


#pragma mark - GCCallFloatViewDelegate
- (void)tapActionWithFloatView:(GCCallFloatView *)floatView {
    if (self.vm.isFloating) {
        // 不在通话页面中，点击直接放大
        [self animateToCallView];
    } else {
        // 视频，点击打开或关闭摄像头
        if (!self.vm.isAudio) {
            
            if (MWCache.user.isMale) {
                // 男的可以关闭摄像头
                [self enableCamera:!self.vm.local.cameraEnable];
            }else{
                //女用户点击后切换摄像头
                [self switchCamera];
            }
        }
    }
}


#pragma mark - 缩放、放大
/// 通话->缩小成浮窗
- (void)animateToFloatView {
    // 速配通话，缩小浮窗时需要释放匹配页面
    if (self.vm.isMatch) {
        if (self.matchVc) [self.matchVc.navigationController popViewControllerAnimated:NO];
    }
    [self.callVc dismiss:(GCDismissStyleFloat) completion:^{
        if (!self.vm.isAudio) {
            // 收起时，小窗都为对方
            GCVideoViewState localViewState = GCVideoViewStateFullScreen;
            if (self.vm.localViewState != localViewState) {
                self.vm.lastLocalViewState = self.vm.localViewState;
                self.vm.localViewState = localViewState;
            }
        }
    }];
}

/// 浮窗->放大通话页面
- (void)animateToCallView {
    [self.callVc present:(GCPresentStyleFromFloat) completion:nil];
    if (!self.vm.isAudio) {
        // 视频，切换回自己的画面
        self.vm.localViewState = GCVideoViewStateSmallScreen;
    }
}


#pragma mark - 接听
- (void)requestMatchFakeAccept
{
    [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
        
        if(response.isSuccess){
            [self endCallMatchFake];
        }
    }]acceptMatch:self.vm.matchChannel];
}





- (void)requestRejectMatchFakeCancel
{
    [[[GCApi.new makeHudOption:MWProgressHudOptionOnlyMessage] makeCompletionHandler:^(MWResponseModel *response) {
        
        if(response.isSuccess){
            [self endCallMatchFake];
        }else{
            [self endCallMatchFake];
        }
    }]rejectMatch:self.vm.matchChannel];
}
@end
