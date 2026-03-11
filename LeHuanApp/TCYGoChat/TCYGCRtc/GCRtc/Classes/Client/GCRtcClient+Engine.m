//
//  GCRtcClient+Engine.m
//  GCRtc
//
//  Created by alfie on 2022/2/22.
//

#import "GCRtcClient+Engine.h"
#import "GCRtcClient+Message.h"
//#import "QX9_GCBeautyManager_MY7.h"
#import "TCYGCBeautyModel.h"

@implementation GCRtcClient (Engine)

#pragma mark - 麦克风开关
- (void)enableMicrophone:(BOOL)enable {
    if ([self.engine enableMicrophone:enable]) {
        self.vm.local.microphoneEnable = enable;
    }
}


#pragma mark - 扬声器开关
- (void)enableSpeaker:(BOOL)enable {
    if ([self.engine enableSpeaker:enable]) {
        self.vm.local.speakerEnable = enable;
    }
//    MWLogCategory(MOLogCategoryRtc, @"-------------------------- enableSpeaker设置了扬声器:%d %d--------------------------", enable, AFDeviceObserver.usingAudioPort);
//    if (AFDeviceObserver.usingAudioPort) return;
//    [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategoryPlayAndRecord error:nil];
//    if (enable) [AVAudioSession.sharedInstance overrideOutputAudioPort:AVAudioSessionPortOverrideSpeaker error:nil];
//    [AVAudioSession.sharedInstance setActive:YES error:nil];
}


#pragma mark - 摄像头开关
- (void)enableCamera:(BOOL)enable {
    if ([self.engine enableCamera:enable]) {
        self.vm.local.cameraEnable = enable;
        [self.callVc.callView.floatView enableCamera:enable];
    }
}


#pragma mark - 切换摄像头
- (void)switchCamera {
    if (self.engine.switchCamera) {
        self.vm.local.isFrontCamera = !self.vm.local.isFrontCamera;
    }
}

#pragma mark - 美颜开关

- (void)enableBeauty{
    self.vm.local.noBeautyEnable = !self.vm.local.noBeautyEnable;

//    if (self.vm.local.noBeautyEnable) {
//        [GCRtcModuleService updateBeauty:GCBeautyModel.getCurrentBeauty makeup:GCBeautyModel.getCurrentMakeup];
//    }else{
//        [GCRtcModuleService updateBeauty:nil makeup:nil];
//    }

    if (self.vm.local.noBeautyEnable) {
        [GCRtcModuleService updateBeauty:nil makeup:nil];
    }else{
        [GCRtcModuleService updateBeauty:GCBeautyModel.getCurrentBeauty makeup:GCBeautyModel.getCurrentMakeup];
    }

//    [[QX9_GCBeautyManager_MY7 shareInstance] setBeautyEnable:!self.vm.local.noBeautyEnable];

}

#pragma mark - 不看对方

- (void)lookOther
{
    self.vm.local.isLookOther = !self.vm.local.isLookOther;
}

#pragma mark - GCRtcEngineDelegate
/// 本地加入房间的回调事件
- (void)rtcEngine:(QX9_GCRtcEngine_MY7 *)engine didReceivedLocalJoinRoom:(NSString *)roomId error:(NSError *)error {
    if (error) {
//        MWLogCategory(MOLogCategoryRtc, @"加入房间失败：%@", error);
        [self endCall:GCRtcEventFailed isEndder:YES];
        return;
    }
//    MWLogCategory(MOLogCategoryRtc, @"加入房间成功：%@", roomId);
    NSTimeInterval time = ServerTimestamp;
    if (time > self.vm.startTime) self.vm.startTime = (int64_t)time;
    self.vm.local.isJoinRoom = YES;
//    if (self.vm.isAudio) {
        //        [self enableMicrophone:YES];
        //        [self.engine enableSpeaker:YES];
        //        [self enableSpeaker:self.vm.speakerEnable];
        //        if (AFDeviceObserver.usingAudioPort) {
        //            // 避免检测耳机错误，刚连接的时候先设置下，用耳机或听筒播放
        //            [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategoryPlayAndRecord error:nil];
        //            [AVAudioSession.sharedInstance setActive:YES error:nil];
        //        }
//    }
    // 发送加入房间的消息给对方
    [self sendMessageWithEvent:(GCRtcEventJoinedRoom)];
    [self joinedRoomSuccess];
}

/// 自己掉线的回调
- (void)rtcEngine:(QX9_GCRtcEngine_MY7 *)engine didReceivedLocalOffline:(int)reason {
    if (!self.hasCall) return;
//    MWLogCategory(MOLogCategoryRtc, @"自己掉线:%d，VM:%@", reason, [self.vm yy_modelToJSONObject]);
    GCRtcEvent event;
    if (self.vm.status == GCCallStatusCalling) {
        event = GCRtcEventHangup;
    } else {
        event = self.vm.local.isCaller ? GCRtcEventCancel :  GCRtcEventFailed;
    }
    [self endCall:event isEndder:YES];
}

/// 其他用户掉线的回调
- (void)rtcEngine:(QX9_GCRtcEngine_MY7 *)engine didReceivedRemoteOffline:(int64_t)userId reason:(int)reason {
    
    if (!self.hasCall) return;
//    MWLogCategory(MOLogCategoryRtc, @"对方掉线:%d，VM:%@", reason, [self.vm yy_modelToJSONObject]);
    GCRtcEvent event;
    if (self.vm.status == GCCallStatusCalling) {
        event = GCRtcEventHangup;
    } else {
        event = self.vm.local.isCaller ? GCRtcEventFailed : GCRtcEventCancel;
    }
    [self endCall:event isEndder:NO];
}

/// 自己的网络质量变化回调
//- (void)rtcEngine:(GCRtcEngine *)engine didReceivedLocalNetworkQuality:(BOOL)good {
//    if (!good) {
//        [self toastMsg:@"当前通话连接质量不佳" priority:(MWToastPriorityLow)];
//    }
//}
//

- (void)rtcEngine:(QX9_GCRtcEngine_MY7 *)engine didReceivedLocalNetworkQuality:(BOOL)good{
    if (!good) {
        //[self toastMsg:@"当前通话连接质量不佳" priority:(MWToastPriorityLow)];
    }
}


/// 对方的网络质量变化回调
- (void)rtcEngine:(QX9_GCRtcEngine_MY7 *)engine didReceivedRemoteNetworkQuality:(int64_t)userId good:(BOOL)good {
    if (!good) {
       // [self toastMsg:@"当前通话连接质量不佳" priority:(MWToastPriorityLow)];
    }
}

/// 拿到远端对象的第一帧画面的回调
- (void)remoteFirstVideoFrameDecodedOnRtcEngine:(QX9_GCRtcEngine_MY7 *)engine {
    MWLog(@"-------------------------- 获取远端第一帧 --------------------------");
}

/// 对方打开关闭摄像头回调
- (void)rtcEngine:(QX9_GCRtcEngine_MY7 *)engine didReceivedRemoteVideoStateChange:(int64_t)userId videoEnable:(BOOL)videoEnable {
    if (videoEnable) {
        MWLog(@"-------------------------- 对方开启摄像头 --------------------------");
    } else {
        MWLog(@"-------------------------- 对方关闭摄像头 --------------------------");
    }
    self.vm.remote.cameraEnable = videoEnable;
}


@end
