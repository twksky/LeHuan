//
//  GCRtcEngine.m
//  GCRtc
//
//  Created by apple on 2022/1/29.
//

#import <AgoraRtcKit/AgoraRtcEngineKit.h>
#import "AGMRenderer/AGMRenderer.h"
#import "GCPublic.h"
#import "GCDataSource.h"

//#import "FUManager.h"
//#import "GCGLVideoView.h"

#import "FUManager.h"
//#import "AGVideoPreProcessing.h"
//#import "QX9_GCBeautyManager_MY7.h"
//#import "TiMenuPlistManager.h"


@interface QX9_GCRtcEngine_MY7 () <AgoraRtcEngineDelegate,AgoraVideoFrameDelegate>

/** 记录引擎是否在释放 */
@property (atomic, assign) BOOL            isDestroyEngine;

/** 声网引擎类 */
@property (nonatomic, strong) AgoraRtcEngineKit    *agoraKit;


@property (nonatomic, strong) AGMEAGLVideoView *glVideoView;

/** 房间号 */
@property (nonatomic, copy) NSString               *roomId;

/** 记录自己的uid */
@property (nonatomic, assign) NSUInteger           uid;

/** 记录自己的uid */
@property (nonatomic, assign) NSUInteger          remoteUid;

/** 保存对方画面 */
@property (nonatomic, strong) AgoraRtcVideoCanvas  *remoteCanvas;

/** 引擎类型 */
@property (nonatomic, assign) GCRtcEngineType      type;

/** 引擎操作串行队列 */
@property (nonatomic, strong) dispatch_queue_t     engineQueue;

@end


@implementation QX9_GCRtcEngine_MY7
static int const MinSpeakingVolume = 10;

#pragma mark - 生命周期
/// 单例
+ (instancetype)shareEngine {
    static QX9_GCRtcEngine_MY7 *engine;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        engine = QX9_GCRtcEngine_MY7.new;
        engine.engineQueue = dispatch_queue_create("com.feelu.rtcEngineQueue", DISPATCH_QUEUE_SERIAL);
    });
    return engine;
}

/// 销毁
- (void)destroy {
    [self destroy:NO];
}

/// 是否同步销毁
- (void)destroy:(BOOL)sync {
    self.isDestroyEngine = YES;
    LHLog(@"-------------------------- 销毁RtcEngine  destroyAgora:%@ --------------------------", _agoraKit);
    // _capturerManager需要释放，每次重新创建，保证是前置摄像头
    if (_agoraKit) {
        //[_agoraKit setVideoSource:nil];
        if (sync) {
            [AgoraRtcEngineKit destroy];
            _agoraKit = nil;
            self.isDestroyEngine = NO;
            LHLog(@"-------------------------- 同步销毁Engine成功 --------------------------");
        } else {
            dispatch_async(dispatch_get_global_queue(0, 0), ^{
                [AgoraRtcEngineKit destroy];
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self stopLocalView];
                });
                self->_agoraKit = nil;
                self.isDestroyEngine = NO;
                
                LHLog(@"-------------------------- 异步销毁Engine成功 --------------------------");
            });
        }
    } else {
        self.isDestroyEngine = NO;
        LHLog(@"-------------------------- 销毁Engine成功 --------------------------");
    }
}


#pragma mark - Setter
/// 切换模式
- (void)setMode:(GCRtcEngineMode)mode {
//    if (_mode == mode) return;
    LHLog(@"-------------------------- Engine切换模式：【%lu-%lu】 -- agoraKit:%@ -- delegate %@ --------------------------", _mode, mode, _agoraKit, self.delegate);
    _mode = mode;
//    dispatch_async(self.engineQueue, ^{
        // 销毁引擎
        [self stopLocalView];
       // _capturerManager = nil;
        [self destroy:YES];

        switch (mode) {
                // 语音通话
            case GCRtcEngineModeAudioCall: {
                [self.agoraKit setChannelProfile:AgoraChannelProfileLiveBroadcasting];
                [self.agoraKit setParameters:@"{\"che.audio.force.bluetooth.a2dp\":0}"];
                [self.agoraKit setAudioProfile:AgoraAudioProfileMusicHighQuality];
                [self.agoraKit enableAudioVolumeIndication:0 smooth:3 reportVad:NO];
                
            }
                break;
                
                // 视频通话
            case GCRtcEngineModeVideoCall: {
//                [self.agoraKit setParameters:@"{\"che.audio.force.bluetooth.a2dp\":0}"];
                [self.agoraKit setChannelProfile:AgoraChannelProfileLiveBroadcasting];
                [self.agoraKit setParameters:@"{\"che.video.zerocopy\":true}"];
                [self.agoraKit enableAudioVolumeIndication:0 smooth:3 reportVad:NO];
            }
                break;
                
                // 语聊房
            case GCRtcEngineModeAudioRoom: {
                [self.agoraKit setAudioProfile:AgoraAudioProfileMusicHighQuality];
                [self.agoraKit setChannelProfile:AgoraChannelProfileLiveBroadcasting];
                [self.agoraKit adjustRecordingSignalVolume:100];
                [self.agoraKit enableAudioVolumeIndication:300 smooth:3 reportVad:YES];
            }
                break;
                
                // 美颜
            case GCRtcEngineModeBeauty: {
                [self.agoraKit setChannelProfile:AgoraChannelProfileLiveBroadcasting];
                [self.agoraKit setParameters:@"{\"che.video.zerocopy\":true}"];
                [self.agoraKit enableAudioVolumeIndication:0 smooth:3 reportVad:NO];
            }
                break;
            case GCRtcEngineModeOldAudioCall: {
                [self.agoraKit setChannelProfile:AgoraChannelProfileCommunication];
                [self.agoraKit setParameters:@"{\"che.audio.force.bluetooth.a2dp\":0}"];
                [self.agoraKit setAudioProfile:AgoraAudioProfileMusicHighQuality];
                [self.agoraKit enableAudioVolumeIndication:0 smooth:3 reportVad:NO];
            }
                break;
            case GCRtcEngineModeOldVideoCall: {
                [self.agoraKit setChannelProfile:AgoraChannelProfileCommunication];
                [self.agoraKit setParameters:@"{\"che.video.zerocopy\":true}"];
                [self.agoraKit enableAudioVolumeIndication:0 smooth:3 reportVad:NO];
            }
                break;
                
            default:
                break;
        }
//    });
}


#pragma mark - Getter
/// 声网引擎
- (AgoraRtcEngineKit *)agoraKit {
    if (!_agoraKit) {
        _agoraKit = [AgoraRtcEngineKit sharedEngineWithAppId:@"声网声网声网声网声网声网声网Key" delegate:self];
        [_agoraKit setVideoFrameDelegate:self];
        
        LHLog(@"-------------------------- agoraKit初始化：%@ delegate:%@ --------------------------", _agoraKit, self);
        
        LHLog(@"-------------------------- getSdkVersion：%@--------------------------", [AgoraRtcEngineKit getSdkVersion]);
       ;
        [_agoraKit setLogFile:[NSString stringWithFormat:@"%@/Log/agoraKit.log", NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject]];
        [_agoraKit setLogFilter:AgoraLogFilterInfo];
    }
    return _agoraKit;
}



- (AGMEAGLVideoView *)glVideoView {
    if (!_glVideoView) {
        _glVideoView = [[UIWindow alloc] initWithFrame:self.localView.frame];
        _glVideoView.renderMode = AGMRenderMode_Adaptive;
    }
    return _glVideoView;
}


#pragma mark -启用本地预览视图

- (void)startLocalView:(UIView *)localView {
    // 重置下角色，避免被语聊房影响到发流
    [self setRole:(GCRtcRoleBroadcaster)];
    self.localView = localView;
    AgoraCameraCapturerConfiguration *configuration = AgoraCameraCapturerConfiguration.new;
    configuration.cameraDirection = AgoraCameraDirectionFront;
    configuration.frameRate = 30;
    [self.agoraKit setCameraCapturerConfiguration:configuration];
    
    // 采集画面配置
//    if (self.type == GCRtcEngineTypeBeauty) {
    AgoraVideoEncoderConfiguration *config = [[AgoraVideoEncoderConfiguration alloc] init];
    config.dimensions = CGSizeMake(960, 720);
    config.frameRate = 30;
    [self.agoraKit setVideoEncoderConfiguration:config];
    

    AgoraRtcVideoCanvas *videoCanvas = [[AgoraRtcVideoCanvas alloc] init];
    videoCanvas.view = self.localView;
    videoCanvas.renderMode = AgoraVideoRenderModeHidden;
    [self.agoraKit setupLocalVideo:videoCanvas];
    
    [self.agoraKit enableVideo];
    [self.agoraKit enableAudio];
    [self.agoraKit startPreview];
}


#pragma mark - 启用本地预览视图


/// 停止本地预览
- (void)stopLocalView {
//    [_agoraKit stopPreview];
    _remoteCanvas = nil;
    if (_glVideoView.superview) {
        [_glVideoView removeFromSuperview];
        _glVideoView = nil;
    }
    //    [[FUManager shareManager] destoryItems];
}


/// 停止本地预览
+ (void)stopLocalView {
    [self.shareEngine stopLocalView];
}


#pragma mark - 加入房间
- (void)joinRoom:(NSString *)roomId token:(NSString *)token userId:(int64_t)userId remoteView:(UIView *)remoteView {
    
    self.roomId = roomId;
    if (!roomId.length) {
        LHLog(@"-------------------------- 加入房间错误，roomId：%@ --------------------------", self.roomId);
        return;
    }
    self.remoteView = remoteView;
    // 加入房间
    LHLog(@"-------------------------- 准备加入房间, roomId:%@ token:%@ --------------------------", roomId,token);
    if (!self.agoraKit.delegate) {
        LHLog(@"-------------------------- 声网代理错误:%@ --------------------------", self.delegate);
    }
    [self.agoraKit joinChannelByToken:token channelId:roomId info:nil uid:userId joinSuccess:nil];
}

/// 本地加入房间成功
- (void)rtcEngine:(AgoraRtcEngineKit *)engine didJoinChannel:(NSString *)channel withUid:(NSUInteger)uid elapsed:(NSInteger)elapsed {
    LHLog(@"-------------------------- 本地加入房间成功：%lu --------------------------", uid);
    self.uid = uid;
    if ([self.delegate respondsToSelector:@selector(rtcEngine:didReceivedLocalJoinRoom:error:)]) {
        [self.delegate rtcEngine:self didReceivedLocalJoinRoom:channel error:nil];
    }
}

/// 重新加入房间成功
- (void)rtcEngine:(AgoraRtcEngineKit* _Nonnull)engine didRejoinChannel:(NSString* _Nonnull)channel withUid:(NSUInteger)uid elapsed:(NSInteger)elapsed {
    LHLog(@"-------------------------- 重新加入房间成功，roomId：%lu --------------------------", uid);
}

/// 远端加入房间成功
- (void)rtcEngine:(AgoraRtcEngineKit* _Nonnull)engine didJoinedOfUid:(NSUInteger)uid elapsed:(NSInteger)elapsed {
    LHLog(@"-------------------------- 远端加入房间成功：%lu --------------------------", uid);
    self.remoteUid = uid;
}


#pragma mark - 退出房间
- (void)leaveRoom {
    _remoteCanvas = nil;
    [self.agoraKit setEnableSpeakerphone:YES];
    int code = [self.agoraKit leaveChannel:nil];
    LHLog(@"-------------------------- 离开房间：%d --------------------------", code);
    [self destroy];
}

#pragma mark - AgoraRtcEngineDelegate

#pragma mark - 用户掉线或离开频道
- (void)rtcEngine:(AgoraRtcEngineKit *)engine didOfflineOfUid:(NSUInteger)uid reason:(AgoraUserOfflineReason)reason {
    
    if (uid == self.uid) {
        // 自己掉线
        if ([self.delegate respondsToSelector:@selector(rtcEngine:didReceivedLocalOffline:)]) {
            [self.delegate rtcEngine:self didReceivedLocalOffline:(int)reason];
        }
    } else {
        // 他人掉线
        if ([self.delegate respondsToSelector:@selector(rtcEngine:didReceivedRemoteOffline:reason:)]) {
            [self.delegate rtcEngine:self didReceivedRemoteOffline:uid reason:(int)reason];
        }
    }
}

- (void)rtcEngineConnectionDidLost:(AgoraRtcEngineKit * _Nonnull)engine {
    if ([self.delegate respondsToSelector:@selector(rtcEngine:didReceivedLocalOffline:)]) {
        [self.delegate rtcEngine:self didReceivedLocalOffline:10];
    }
}


#pragma mark - 网络质量回调
- (void)rtcEngine:(AgoraRtcEngineKit *)engine networkQuality:(NSUInteger)uid txQuality:(AgoraNetworkQuality)txQuality rxQuality:(AgoraNetworkQuality)rxQuality {
    
    LHLog(@"txQuality:%@ rxQuality:%@",@(txQuality),@(rxQuality));
    
    if (uid == 0) {
        if ([self.delegate respondsToSelector:@selector(rtcEngine:didReceivedLocalNetworkQuality:)]) {
            [self.delegate rtcEngine:self didReceivedLocalNetworkQuality:txQuality > AgoraNetworkQualityUnknown && txQuality < AgoraNetworkQualityUnsupported];
        }
    } else {
        if ([self.delegate respondsToSelector:@selector(rtcEngine:didReceivedRemoteNetworkQuality:good:)]) {
            [self.delegate rtcEngine:self didReceivedRemoteNetworkQuality:uid good:txQuality > AgoraNetworkQualityUnknown && txQuality < AgoraNetworkQualityUnsupported];
        }
    }
}


#pragma mark - 首帧画面回调
/// 本地首帧
///
- (void)rtcEngine:(AgoraRtcEngineKit * _Nonnull)engine firstLocalVideoFrameWithSize:(CGSize)size elapsed:(NSInteger)elapsed sourceType:(AgoraVideoSourceType)sourceType
{
    LHLog(@"-------------------------- 已显示本地视频首帧 --------------------------");
}


- (void)rtcEngine:(AgoraRtcEngineKit *)engine remoteVideoStateChangedOfUid:(NSUInteger)uid state:(AgoraVideoRemoteState)state reason:(AgoraVideoRemoteReason)reason elapsed:(NSInteger)elapsed
{
    // 设置远端视图
    if (self.remoteView.hidden) {
        self.remoteView.hidden = NO;
    }
    if (!_remoteCanvas) {
        AgoraRtcVideoCanvas *videoCanvas = [[AgoraRtcVideoCanvas alloc] init];
        videoCanvas.uid = uid;
        videoCanvas.view = self.remoteView;
        videoCanvas.renderMode = AgoraVideoRenderModeHidden;
        [self.agoraKit setupRemoteVideo:videoCanvas];
        _remoteCanvas = videoCanvas;
        
        /// 接收到第一帧远端视频并成功解码
        if ([self.delegate respondsToSelector:@selector(remoteFirstVideoFrameDecodedOnRtcEngine:)]) {
            [self.delegate remoteFirstVideoFrameDecodedOnRtcEngine:self];
        }
    }else{
        //远端用户关闭/打开视频回调
        LHLog(@"-------------------------- 对方视频状态变化：%lu  reason:%lu--------------------------", (unsigned long)state, (unsigned long)reason);
        if (state == AgoraVideoRemoteStateStopped && reason == AgoraVideoRemoteReasonRemoteMuted) {
            if ([self.delegate respondsToSelector:@selector(rtcEngine:didReceivedRemoteVideoStateChange:videoEnable:)]) {
                [self.delegate rtcEngine:self didReceivedRemoteVideoStateChange:uid videoEnable:NO];
            }
        } else if (state == AgoraVideoRemoteStateStarting) {
            if ([self.delegate respondsToSelector:@selector(rtcEngine:didReceivedRemoteVideoStateChange:videoEnable:)]) {
                [self.delegate rtcEngine:self didReceivedRemoteVideoStateChange:uid videoEnable:YES];
            }
        }
    }
    
}


/// 远端用户禁用摄像头
- (void)rtcEngine:(AgoraRtcEngineKit* _Nonnull)engine didVideoEnabled:(BOOL)enabled byUid:(NSUInteger)uid {
    LHLog(@"-------------------------- 对方视频Enabled变化：%d--------------------------", enabled);
    if ([self.delegate respondsToSelector:@selector(rtcEngine:didReceivedRemoteVideoStateChange:videoEnable:)]) {
        [self.delegate rtcEngine:self didReceivedRemoteVideoStateChange:uid videoEnable:enabled];
    }
}


#pragma mark - 说话回调
- (void)rtcEngine:(AgoraRtcEngineKit* _Nonnull)engine reportAudioVolumeIndicationOfSpeakers:(NSArray<AgoraRtcAudioVolumeInfo*>* _Nonnull)speakers totalVolume:(NSInteger)totalVolume {

    dispatch_async(GoChat.serialQueue, ^{
        if ([self.delegate respondsToSelector:@selector(rtcEngine:didUpdateSpeakStatus:fromUser:)]) {
            for (AgoraRtcAudioVolumeInfo *info in speakers) {
                [self.delegate rtcEngine:self didUpdateSpeakStatus:(info.volume > MinSpeakingVolume) fromUser:info.uid];
            }
        }
    });
}


#pragma mark - Token过期回调
/// Token即将过期（30秒后过期），获取新的token来刷新
- (void)rtcEngine:(AgoraRtcEngineKit* _Nonnull)engine tokenPrivilegeWillExpire:(NSString* _Nonnull)token {
    if ([self.delegate respondsToSelector:@selector(rtcEngine:tokenWillExpire:)]) {
        [self.delegate rtcEngine:self tokenWillExpire:token];
    }
}

/// Token已过期，需要获取新Token重新加入频道
- (void)rtcEngineRequestToken:(AgoraRtcEngineKit* _Nonnull)engine {
    if ([self.delegate respondsToSelector:@selector(tokenDidExpiredOnRtcEngine:)]) {
        [self.delegate tokenDidExpiredOnRtcEngine:self];
    }
}




/// 错误回调
- (void)rtcEngine:(AgoraRtcEngineKit* _Nonnull)engine didOccurError:(AgoraErrorCode)errorCode {
    LHLog(@"-------------------------- 声网错误回调:%ld --------------------------", (long)errorCode);
    if(errorCode == AgoraErrorCodeClientIsBannedByServer){
        if ([self.delegate respondsToSelector:@selector(rtcEngine:didReceivedRemoteOffline:reason:)]) {
            [self.delegate rtcEngine:self didReceivedRemoteOffline:self.remoteUid reason:errorCode];
        }
    }
}



#pragma mark - AgoraVideoFrameDelegate


- (BOOL)onCaptureVideoFrame:(AgoraOutputVideoFrame *)videoFrame sourceType:(AgoraVideoSourceType)sourceType {
    CVPixelBufferRef pixelBuffer = [self processFrame:videoFrame.pixelBuffer];
    videoFrame.pixelBuffer = pixelBuffer;
    return YES;
}

- (AgoraVideoFormat)getVideoPixelFormatPreference{
    return AgoraVideoFormatBGRA;
}
- (AgoraVideoFrameProcessMode)getVideoFrameProcessMode{
    return AgoraVideoFrameProcessModeReadWrite;
}

- (CVPixelBufferRef)processFrame:(CVPixelBufferRef)frame {

    [[FUManager shareManager] updateBeautyBlurEffect];
    FURenderInput *input = [[FURenderInput alloc] init];
    input.pixelBuffer = frame;
    //默认图片内部的人脸始终是朝上，旋转屏幕也无需修改该属性。
    input.renderConfig.imageOrientation = FUImageOrientationUP;
    //开启重力感应，内部会自动计算正确方向，设置fuSetDefaultRotationMode，无须外面设置
    input.renderConfig.gravityEnable = YES;
    //input.renderConfig.stickerFlipH = _isFrontCamera;
    input.renderConfig.isFromFrontCamera = YES;
//    input.renderConfig.isFromMirroredCamera = YES;
   // input.renderConfig.isFromMirroredCamera = YES;
    FURenderOutput *output = [[FURenderKit shareRenderKit] renderWithInput:input];
    return output.pixelBuffer;
}


#pragma mark - 设置
/// 切换摄像头
- (BOOL)switchCamera {
    [self.agoraKit switchCamera];
    [FUManager.shareManager onCameraChange];
    return YES;
//    return ![self.agoraKit switchCamera];
}

/// 本地摄像头开关
- (BOOL)enableCamera:(BOOL)enable {
//    return ![self.agoraKit enableLocalVideo:enable];
    return ![self.agoraKit muteLocalVideoStream:!enable];
}

/// 扬声器开关
- (BOOL)enableSpeaker:(BOOL)enable {
    return ![self.agoraKit setEnableSpeakerphone:enable];
}

/// 麦克风开关
- (BOOL)enableMicrophone:(BOOL)enable {
    return ![self.agoraKit muteLocalAudioStream:!enable];
}

/// 设置角色
- (BOOL)setRole:(GCRtcRole)role {
   
    int code = [self.agoraKit setClientRole:(AgoraClientRole)role];
    BOOL success = !code;
    LHLog(@"-------------------------- Engine设置%@角色%@ --------------------------", role == GCRtcRoleBroadcaster ? @"麦上" : @"麦下", success ? @"成功" : @"失败");
    return success;
}

/// 刷新Token
- (void)renewToken:(NSString *)token {
    [self.agoraKit renewToken:token];
}



@end
