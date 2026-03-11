//
//  GCAudioRoomPresenter+Engine.m
//  GCRoom
//
//  Created by alfie on 2022/4/21.
//

#import "GCAudioRoomPresenter+Engine.h"
#import "GCAudioRoomPresenter+Room.h"
#import "GCAudioRoomPresenter+Mic.h"

@implementation GCAudioRoomPresenter (Engine)

/// 设置声网房间开关
- (void)enableEngineRoom:(BOOL)enabel {
    if (enabel) {
        [self.engine setRole:(self.roomVm.localMember.isBroadcast ? GCRtcRoleBroadcaster : GCRtcRoleAudience)];
        [self.engine joinRoom:self.roomVm.channel.channelName token:self.roomVm.channel.token userId:self.roomVm.channel.uid remoteView:nil];
    } else {
        [self leaveRoom:(GCLeaveRoomOptionEngineRoom) newOwnerId:0 completion:nil];
        self.engine = nil;
    }
}


#pragma mark - GCRtcEngineDelegate
/// 用户说话状态变化的回调
- (void)rtcEngine:(QX9_GCRtcEngine_MY7 *)engine didUpdateSpeakStatus:(BOOL)isSpeaking fromUser:(int64_t)userId {
    int64_t memberId = userId ?: self.roomVm.localMember.memberId;
    [self updateMicSpeaking:isSpeaking fromMember:memberId];
}


/// 本地加入房间的回调事件
//- (void)rtcEngine:(GCRtcEngine *)engine didReceivedLocalJoinRoom:(NSString *)roomId error:(NSError *)error {
//    if (error) {
////        MWLogCategory(MOLogCategoryRtc, @"加入房间失败：%@", error);
//        [self endCall:GCRtcEventFailed isEndder:YES];
//        return;
//    }
////    MWLogCategory(MOLogCategoryRtc, @"加入房间成功：%@", roomId);
//    NSTimeInterval time = ServerTimestamp;
//    if (time > self.vm.startTime) self.vm.startTime = (int64_t)time;
//    self.vm.local.isJoinRoom = YES;
////    if (self.vm.isAudio) {
//        //        [self enableMicrophone:YES];
//        //        [self.engine enableSpeaker:YES];
//        //        [self enableSpeaker:self.vm.speakerEnable];
//        //        if (AFDeviceObserver.usingAudioPort) {
//        //            // 避免检测耳机错误，刚连接的时候先设置下，用耳机或听筒播放
//        //            [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategoryPlayAndRecord error:nil];
//        //            [AVAudioSession.sharedInstance setActive:YES error:nil];
//        //        }
////    }
//    // 发送加入房间的消息给对方
//    [self sendMessageWithEvent:(GCRtcEventJoinedRoom)];
//    [self joinedRoomSuccess];
//}
//
///// 自己掉线的回调
//- (void)rtcEngine:(GCRtcEngine *)engine didReceivedLocalOffline:(int)reason {
//    if (!self.hasCall) return;
////    MWLogCategory(MOLogCategoryRtc, @"自己掉线:%d，VM:%@", reason, [self.vm yy_modelToJSONObject]);
//    GCRtcEvent event;
//    if (self.vm.status == GCCallStatusCalling) {
//        event = GCRtcEventHangup;
//    } else {
//        event = self.vm.local.isCaller ? GCRtcEventCancel :  GCRtcEventFailed;
//    }
//    [self endCall:event isEndder:YES];
//}
//
///// 其他用户掉线的回调
//- (void)rtcEngine:(GCRtcEngine *)engine didReceivedRemoteOffline:(int64_t)userId reason:(int)reason {
//
//    if (!self.hasCall) return;
////    MWLogCategory(MOLogCategoryRtc, @"对方掉线:%d，VM:%@", reason, [self.vm yy_modelToJSONObject]);
//    GCRtcEvent event;
//    if (self.vm.status == GCCallStatusCalling) {
//        event = GCRtcEventHangup;
//    } else {
//        event = self.vm.local.isCaller ? GCRtcEventFailed : GCRtcEventCancel;
//    }
//    [self endCall:event isEndder:YES];
//}
//
///// 自己的网络质量变化回调
////- (void)rtcEngine:(GCRtcEngine *)engine didReceivedLocalNetworkQuality:(BOOL)good {
////    if (!good) {
////        [self toastMsg:@"当前通话连接质量不佳" priority:(MWToastPriorityLow)];
////    }
////}
////
/////// 对方的网络质量变化回调
////- (void)rtcEngine:(GCRtcEngine *)engine didReceivedRemoteNetworkQuality:(int64_t)userId good:(BOOL)good {
////    if (!good) {
////        [self toastMsg:@"当前通话连接质量不佳" priority:(MWToastPriorityLow)];
////    }
////}
//
///// 拿到远端对象的第一帧画面的回调
//- (void)remoteFirstVideoFrameDecodedOnRtcEngine:(GCRtcEngine *)engine {
//    MWLog(@"-------------------------- 获取远端第一帧 --------------------------");
//}
//
///// 对方打开关闭摄像头回调
//- (void)rtcEngine:(GCRtcEngine *)engine didReceivedRemoteVideoStateChange:(int64_t)userId videoEnable:(BOOL)videoEnable {
//    if (videoEnable) {
//        MWLog(@"-------------------------- 对方开启摄像头 --------------------------");
//    } else {
//        MWLog(@"-------------------------- 对方关闭摄像头 --------------------------");
//    }
//    self.vm.remote.cameraEnable = videoEnable;
//}

@end
