//
//  GCRtcEngine.m
//  GCRtc
//
//  Created by alfie on 2022/1/29.
//

#import "QX9_GCRtcEngine_MY7.h"
#import <AgoraRtcKit/AgoraRtcEngineKit.h>
#import <AGMRenderer/AGMRenderer.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "VideoProcessingManager.h"
#import "CapturerManager.h"
#import "FUManager.h"
#import "GCGLVideoView.h"
#import "QX9_GCPlistInfo_MY7.h"
//#import "AGVideoPreProcessing.h"
//#import "QX9_GCBeautyManager_MY7.h"
//#import "TiMenuPlistManager.h"
#import "AFTimer.h"
#import "GCRtcModuleService.h"
#import "GCBeautyModel.h"


@interface QX9_GCRtcEngine_MY7 () <AgoraRtcEngineDelegate>

/** 记录引擎是否在释放 */
@property (atomic, assign) BOOL            isDestroyEngine;

/** 声网引擎类 */
@property (nonatomic, strong) AgoraRtcEngineKit    *agoraKit;

/// 视频采集
@property (nonatomic, strong) AGMCapturerVideoConfig *videoConfig;
@property (nonatomic, strong) VideoProcessingManager *processingManager;
@property (nonatomic, strong) CapturerManager *capturerManager;
@property (nonatomic, strong) AGMEAGLVideoView *glVideoView;

/** 房间号 */
@property (nonatomic, copy) NSString               *roomId;

/** 记录自己的uid */
@property (nonatomic, assign) NSUInteger           uid;

/** 保存对方画面 */
@property (nonatomic, strong) AgoraRtcVideoCanvas  *remoteCanvas;

/** 引擎类型 */
@property (nonatomic, assign) GCRtcEngineType      type;

/** 引擎操作串行队列 */
@property (nonatomic, strong) dispatch_queue_t     engineQueue;

@property (nonatomic, strong) AFTimer *terminalTimer;

@property (nonatomic, assign) int64_t countDownTime;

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
        engine.engineQueue = dispatch_queue_create("com.gochat.rtcEngineQueue", DISPATCH_QUEUE_SERIAL);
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
    NSLog(@"-------------------------- 销毁RtcEngine  destroyAgora:%@ --------------------------", _agoraKit);
    // _capturerManager需要释放，每次重新创建，保证是前置摄像头
    if (_agoraKit) {
        [_agoraKit setVideoSource:nil];
        if (sync) {
            [AgoraRtcEngineKit destroy];
            _agoraKit = nil;
            self.isDestroyEngine = NO;
            NSLog(@"-------------------------- 同步销毁Engine成功 --------------------------");
        } else {
            dispatch_async(dispatch_get_global_queue(0, 0), ^{
                [AgoraRtcEngineKit destroy];
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self stopLocalView];
                });
                self->_agoraKit = nil;
                self.isDestroyEngine = NO;
                
                NSLog(@"-------------------------- 异步销毁Engine成功 --------------------------");
            });
        }
    } else {
        self.isDestroyEngine = NO;
        NSLog(@"-------------------------- 销毁Engine成功 --------------------------");
    }
    // 取消倒计时
    [self cancelTimer];
}


#pragma mark - Setter
/// 切换模式
- (void)setMode:(GCRtcEngineMode)mode {
//    if (_mode == mode) return;
    MWLog(@"-------------------------- Engine切换模式：【%lu-%lu】 -- agoraKit:%@ -- delegate %@ --------------------------", _mode, mode, _agoraKit, self.delegate);
    _mode = mode;
//    dispatch_async(self.engineQueue, ^{
        // 销毁引擎
        [self stopLocalView];
       // _capturerManager = nil;
        [self destroy:YES];

        switch (mode) {
                // 语音通话
            case GCRtcEngineModeAudioCall: {
                [self.agoraKit setChannelProfile:AgoraChannelProfileCommunication];
                [self.agoraKit setParameters:@"{\"che.audio.force.bluetooth.a2dp\":0}"];
                [self.agoraKit setAudioProfile:AgoraAudioProfileMusicHighQuality scenario:AgoraAudioScenarioGameStreaming];
                [self.agoraKit enableAudioVolumeIndication:0 smooth:3 report_vad:NO];
            }
                break;
                
                // 视频通话
            case GCRtcEngineModeVideoCall: {
//                [self.agoraKit setParameters:@"{\"che.audio.force.bluetooth.a2dp\":0}"];
                [self.agoraKit setChannelProfile:AgoraChannelProfileCommunication];
                [self.agoraKit setParameters:@"{\"che.video.zerocopy\":true}"];
//                [self.agoraKit setAudioProfile:AgoraAudioProfileMusicHighQuality scenario:AgoraAudioScenarioGameStreaming];
//                [self.agoraKit setClientRole:AgoraClientRoleBroadcaster];
                [self.agoraKit enableAudioVolumeIndication:0 smooth:3 report_vad:NO];
            }
                break;
                
                // 语聊房
            case GCRtcEngineModeAudioRoom: {
                [_agoraKit setAudioProfile:AgoraAudioProfileMusicHighQuality scenario:AgoraAudioScenarioGameStreaming];
                [self.agoraKit setChannelProfile:AgoraChannelProfileLiveBroadcasting];
                [self.agoraKit adjustRecordingSignalVolume:100];
                [self.agoraKit enableAudioVolumeIndication:300 smooth:3 report_vad:YES];
            }
                break;
                
                // 美颜
            case GCRtcEngineModeBeauty: {
                [self.agoraKit setChannelProfile:AgoraChannelProfileCommunication];
//                [self.agoraKit setChannelProfile:AgoraChannelProfileLiveBroadcasting];
//                [self.agoraKit setClientRole:AgoraClientRoleBroadcaster];
                [self.agoraKit setParameters:@"{\"che.video.zerocopy\":true}"];
                [self.agoraKit enableAudioVolumeIndication:0 smooth:3 report_vad:NO];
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
        _agoraKit = [AgoraRtcEngineKit sharedEngineWithAppId:[QX9_GCPlistInfo_MY7 agoraAppId] delegate:self];
        MWLog(@"-------------------------- agoraKit初始化：%@ delegate:%@ --------------------------", _agoraKit, self);
        [_agoraKit setLogFile:[NSString stringWithFormat:@"%@/Log/agoraKit.log", NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject]];
        [_agoraKit setLogFilter:AgoraLogFilterInfo];
    }
    return _agoraKit;
}

- (AGMCapturerVideoConfig *)videoConfig {
    if (!_videoConfig) {
        _videoConfig = [AGMCapturerVideoConfig defaultConfig];
        _videoConfig.sessionPreset = AVCaptureSessionPreset1280x720;
        _videoConfig.fps = 15;
        _videoConfig.pixelFormat =  AGMVideoPixelFormatNV12;
        _videoConfig.cameraPosition = AVCaptureDevicePositionFront;
    }
    return _videoConfig;
}

- (VideoProcessingManager *)processingManager {
    if (!_processingManager) {
        _processingManager = VideoProcessingManager.new;
        [_processingManager addVideoFilter:FUManager.shareManager];
    }
    return _processingManager;
}

- (CapturerManager *)capturerManager {
    if (!_capturerManager) {
        _capturerManager = [[CapturerManager alloc] initWithVideoConfig:self.videoConfig delegate:self.processingManager];
    }
    return _capturerManager;
}

- (AGMEAGLVideoView *)glVideoView {
    if (!_glVideoView) {
        _glVideoView = [[GCGLVideoView alloc] initWithFrame:self.localView.frame];
        _glVideoView.renderMode = AGMRenderMode_Adaptive;
    }
    return _glVideoView;
}


#pragma mark -启用本地预览视图
- (void)startLocalView:(UIView *)localView
{
    // 设置美颜
   // [TiMenuPlistManager shareManager];
    // 设置美颜
//    [[QX9_GCBeautyManager_MY7 shareInstance] configBeauty];
    
    
    // 重置下角色，避免被语聊房影响到发流
    [self setRole:(GCRtcRoleBroadcaster)];
    self.localView = localView;
    // 启用视频模块
    [self.agoraKit enableVideo];
    [self.agoraKit enableLocalVideo:YES];
    AgoraCameraCapturerConfiguration *configuration = AgoraCameraCapturerConfiguration.new;
    configuration.cameraDirection = AgoraCameraDirectionFront;
    configuration.preference = AgoraCameraCaptureOutputPreferencePreview;
    [self.agoraKit setCameraCapturerConfiguration:configuration];
    
    // 采集画面配置
//    if (self.type == GCRtcEngineTypeBeauty) {
        AgoraVideoEncoderConfiguration* config = [[AgoraVideoEncoderConfiguration alloc]
                                                  initWithSize:AgoraVideoDimension960x720
                                                  frameRate:AgoraVideoFrameRateFps15
                                                    bitrate:AgoraVideoBitrateStandard
                                            orientationMode:AgoraVideoOutputOrientationModeAdaptative];
        [self.agoraKit setVideoEncoderConfiguration:config];
        //[self.localView layoutIfNeeded];
       // _glVideoView.frame = self.localView.frame;
        //[self.localView addSubview:self.glVideoView];
       // [self.capturerManager setVideoView:self.glVideoView];
        //[self.agoraKit setVideoSource:self.capturerManager];
        //[self.capturerManager startCapture];
        AgoraRtcVideoCanvas *videoCanvas = [[AgoraRtcVideoCanvas alloc] init];
        videoCanvas.uid = 0;
        videoCanvas.view = localView;
        videoCanvas.renderMode = AgoraVideoRenderModeHidden;
        [self.agoraKit setupLocalVideo:videoCanvas];
        //[self.agoraKit setupLocalVideo:localSession.canvas];

    
   // int success = [self.agoraKit stopPreview];
   // MWLog(@"-------------------------- 停止本地预览：%d --------------------------", success);
        int success = [self.agoraKit startPreview];
        MWLog(@"-------------------------- 打开本地预览：%d --------------------------", success);
    
        //[AGVideoPreProcessing registerVideoPreprocessing: self.agoraKit];
    

//    int success = [self.agoraKit stopPreview];
//    MWLog(@"-------------------------- 停止本地预览：%d --------------------------", success);
//    success = [self.agoraKit startPreview];
//    MWLog(@"-------------------------- 打开本地预览：%d --------------------------", success);
  //  MWLog(@"-------------------------- startLocalView:%@ --------------------------", self.capturerManager.videoView);

//    } else {
//        AgoraVideoEncoderConfiguration *encoderConfiguration =
//        [[AgoraVideoEncoderConfiguration alloc] initWithSize:AgoraVideoDimension640x360
//                                                   frameRate:AgoraVideoFrameRateFps24
//                                                     bitrate:AgoraVideoBitrateStandard
//                                             orientationMode:AgoraVideoOutputOrientationModeAdaptative];
//        [self.agoraKit setVideoEncoderConfiguration:encoderConfiguration];
//
//        // 设置本地渲染视图
//        AgoraRtcVideoCanvas *videoCanvas = [[AgoraRtcVideoCanvas alloc] init];
//        videoCanvas.uid = 0;
//        videoCanvas.view = localView;
//        videoCanvas.renderMode = AgoraVideoRenderModeHidden;
//        [self.agoraKit setupLocalVideo:videoCanvas];
//        [self.agoraKit setBeautyEffectOptions:YES options:MWCache.agoraBeautyOptions[MWCache.beautyOptionSelectedIndex]];
//        int success = [self.agoraKit stopPreview];
//        MWLog(@"-------------------------- 停止本地预览：%d --------------------------", success);
//        success = [self.agoraKit startPreview];
//        MWLog(@"-------------------------- 打开本地预览：%d --------------------------", success);
//    }
    
}

#pragma mark - 启用本地预览视图
- (void)startLocalView_old:(UIView *)localView {
    // 重置下角色，避免被语聊房影响到发流
    [self setRole:(GCRtcRoleBroadcaster)];
    self.localView = localView;
    // 启用视频模块
    [self.agoraKit enableVideo];
    [self.agoraKit enableLocalVideo:YES];
    AgoraCameraCapturerConfiguration *configuration = AgoraCameraCapturerConfiguration.new;
    configuration.cameraDirection = AgoraCameraDirectionFront;
    configuration.preference = AgoraCameraCaptureOutputPreferencePreview;
    [self.agoraKit setCameraCapturerConfiguration:configuration];
    
    // 采集画面配置
//    if (self.type == GCRtcEngineTypeBeauty) {
        AgoraVideoEncoderConfiguration* config = [[AgoraVideoEncoderConfiguration alloc]
                                                  initWithSize:AgoraVideoDimension1280x720
                                                  frameRate:AgoraVideoFrameRateFps15
                                                    bitrate:AgoraVideoBitrateStandard
                                            orientationMode:AgoraVideoOutputOrientationModeAdaptative];
        [self.agoraKit setVideoEncoderConfiguration:config];
        [self.localView layoutIfNeeded];
        _glVideoView.frame = self.localView.bounds;
        [self.localView addSubview:self.glVideoView];
        [self.capturerManager setVideoView:self.glVideoView];
        [self.agoraKit setVideoSource:self.capturerManager];
        [self.capturerManager startCapture];
    
       //[AGVideoPreProcessing registerVideoPreprocessing: self.agoraKit];

//    int success = [self.agoraKit stopPreview];
//    MWLog(@"-------------------------- 停止本地预览：%d --------------------------", success);
//    success = [self.agoraKit startPreview];
//    MWLog(@"-------------------------- 打开本地预览：%d --------------------------", success);
    MWLog(@"-------------------------- startLocalView:%@ --------------------------", self.capturerManager.videoView);

//    } else {
//        AgoraVideoEncoderConfiguration *encoderConfiguration =
//        [[AgoraVideoEncoderConfiguration alloc] initWithSize:AgoraVideoDimension640x360
//                                                   frameRate:AgoraVideoFrameRateFps24
//                                                     bitrate:AgoraVideoBitrateStandard
//                                             orientationMode:AgoraVideoOutputOrientationModeAdaptative];
//        [self.agoraKit setVideoEncoderConfiguration:encoderConfiguration];
//
//        // 设置本地渲染视图
//        AgoraRtcVideoCanvas *videoCanvas = [[AgoraRtcVideoCanvas alloc] init];
//        videoCanvas.uid = 0;
//        videoCanvas.view = localView;
//        videoCanvas.renderMode = AgoraVideoRenderModeHidden;
//        [self.agoraKit setupLocalVideo:videoCanvas];
//        [self.agoraKit setBeautyEffectOptions:YES options:MWCache.agoraBeautyOptions[MWCache.beautyOptionSelectedIndex]];
//        int success = [self.agoraKit stopPreview];
//        MWLog(@"-------------------------- 停止本地预览：%d --------------------------", success);
//        success = [self.agoraKit startPreview];
//        MWLog(@"-------------------------- 打开本地预览：%d --------------------------", success);
//    }
}

/// 停止本地预览
- (void)stopLocalView {
//    [_agoraKit stopPreview];
    _remoteCanvas = nil;
    if (_glVideoView.superview) {
        [_glVideoView removeFromSuperview];
        _glVideoView = nil;
    }
    if (_capturerManager) {
        [self.capturerManager stopCapture];
        _capturerManager.videoView = nil;
    }
    //    [[FUManager shareManager] destoryItems];
}

//- (void)stopLocalView {
//    if(_agoraKit){
//        [_agoraKit stopPreview];
//    }
//   
//}


/// 停止本地预览
+ (void)stopLocalView {
    [self.shareEngine stopLocalView];
}


#pragma mark - 加入房间
- (void)joinRoom:(NSString *)roomId token:(NSString *)token userId:(int64_t)userId remoteView:(UIView *)remoteView {
    
    self.roomId = roomId;
    if (!roomId.length) {
        NSLog(@"-------------------------- 加入房间错误，roomId：%@ --------------------------", self.roomId);
        return;
    }
    self.remoteView = remoteView;
    // 加入房间
    MWLog(@"-------------------------- 准备加入房间, roomId:%@ token:%@ --------------------------", roomId,token);
    if (!self.agoraKit.delegate) {
        MWLog(@"-------------------------- 声网代理错误:%@ --------------------------", self.delegate);
    }
    [self.agoraKit joinChannelByToken:token channelId:roomId info:nil uid:userId joinSuccess:nil];
}

/// 本地加入房间成功
- (void)rtcEngine:(AgoraRtcEngineKit *)engine didJoinChannel:(NSString *)channel withUid:(NSUInteger)uid elapsed:(NSInteger)elapsed {
    MWLog(@"-------------------------- 本地加入房间成功：%lu --------------------------", uid);
    self.uid = uid;
    if ([self.delegate respondsToSelector:@selector(rtcEngine:didReceivedLocalJoinRoom:error:)]) {
        [self.delegate rtcEngine:self didReceivedLocalJoinRoom:channel error:nil];
    }
}

/// 重新加入房间成功
- (void)rtcEngine:(AgoraRtcEngineKit* _Nonnull)engine didRejoinChannel:(NSString* _Nonnull)channel withUid:(NSUInteger)uid elapsed:(NSInteger)elapsed {
    NSLog(@"-------------------------- 重新加入房间成功，roomId：%lu --------------------------", uid);
}

/// 远端加入房间成功
- (void)rtcEngine:(AgoraRtcEngineKit* _Nonnull)engine didJoinedOfUid:(NSUInteger)uid elapsed:(NSInteger)elapsed {
    MWLog(@"-------------------------- 远端加入房间成功：%lu --------------------------", uid);
}


#pragma mark - 退出房间
- (void)leaveRoom {
    if (_mode == GCRtcEngineModeVideoCall) {
        //[AGVideoPreProcessing deregisterVideoPreprocessing: self.agoraKit];
    }
    _remoteCanvas = nil;
    [self.agoraKit setEnableSpeakerphone:YES];
    int code = [self.agoraKit leaveChannel:nil];
    NSLog(@"-------------------------- 离开房间：%d --------------------------", code);
    [self destroy];
    
   // //[AGVideoPreProcessing deregisterVideoPreprocessing: self.agoraKit];
}


#pragma mark - 用户掉线或离开频道
- (void)rtcEngine:(AgoraRtcEngineKit *)engine didOfflineOfUid:(NSUInteger)uid reason:(AgoraUserOfflineReason)reason {
    if (uid == self.uid) {
        // 自己掉线
        if ([self.delegate respondsToSelector:@selector(rtcEngine:didReceivedLocalOffline:)]) {
            [self.delegate rtcEngine:self didReceivedLocalOffline:reason];
        }
        if (reason == AgoraUserOfflineReasonQuit) {
            MWToast.showMsg(@"当前通话网络不佳，请稍后再试");
        }
    } else {
        // 他人掉线
        if ([self.delegate respondsToSelector:@selector(rtcEngine:didReceivedRemoteOffline:reason:)]) {
            [self.delegate rtcEngine:self didReceivedRemoteOffline:uid reason:reason];
        }
        if (reason == AgoraUserOfflineReasonDropped) {
            MWToast.showMsg(@"对方网络不佳");
        }
    }
}

- (void)rtcEngineConnectionDidLost:(AgoraRtcEngineKit * _Nonnull)engine {
    if ([self.delegate respondsToSelector:@selector(rtcEngine:didReceivedLocalOffline:)]) {
        [self.delegate rtcEngine:self didReceivedLocalOffline:10];
        MWToast.showMsg(@"当前通话网络不佳，请稍后再试");
    }
}


#pragma mark - 网络质量回调
- (void)rtcEngine:(AgoraRtcEngineKit *)engine networkQuality:(NSUInteger)uid txQuality:(AgoraNetworkQuality)txQuality rxQuality:(AgoraNetworkQuality)rxQuality {
    
    
    if(txQuality==8 && rxQuality==8){
        return;
    }
    if(txQuality==0 && rxQuality==0){
        return;
    }
    if (uid == 0) {
        GCLog(@"LocaltxQuality:%@ LocalrxQuality:%@",@(txQuality),@(rxQuality));
        if ([self.delegate respondsToSelector:@selector(rtcEngine:didReceivedLocalNetworkQuality:)]) {
            [self.delegate rtcEngine:self didReceivedLocalNetworkQuality:txQuality > AgoraNetworkQualityUnknown && txQuality < AgoraNetworkQualityUnsupported];
        }
    } else {
        GCLog(@"remotetxQuality:%@ remoterxQuality:%@",@(txQuality),@(rxQuality));
        if ([self.delegate respondsToSelector:@selector(rtcEngine:didReceivedRemoteNetworkQuality:good:)]) {
            [self.delegate rtcEngine:self didReceivedRemoteNetworkQuality:uid good:txQuality > AgoraNetworkQualityUnknown && txQuality < AgoraNetworkQualityUnsupported];
        }
    }
}


#pragma mark - 首帧画面回调
/// 本地首帧
- (void)rtcEngine:(AgoraRtcEngineKit *)engine firstLocalVideoFrameWithSize:(CGSize)size elapsed:(NSInteger)elapsed {
    NSLog(@"-------------------------- 已显示本地视频首帧 --------------------------");
}

/// 接收到第一帧远端视频并成功解码
- (void)rtcEngine:(AgoraRtcEngineKit *)engine firstRemoteVideoDecodedOfUid:(NSUInteger)uid size: (CGSize)size elapsed:(NSInteger)elapsed {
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
    }
    if ([self.delegate respondsToSelector:@selector(remoteFirstVideoFrameDecodedOnRtcEngine:)]) {
        [self.delegate remoteFirstVideoFrameDecodedOnRtcEngine:self];
    }
}


#pragma mark - 远端用户关闭/打开视频回调
- (void)rtcEngine:(AgoraRtcEngineKit* _Nonnull)engine remoteVideoStateChangedOfUid:(NSUInteger)uid state:(AgoraVideoRemoteState)state reason:(AgoraVideoRemoteStateReason)reason elapsed:(NSInteger)elapsed {
    MWLog(@"-------------------------- 对方视频状态变化：%d  reason:%d--------------------------", state, reason);
    if (state == AgoraVideoRemoteStateStopped && reason == AgoraVideoRemoteStateReasonRemoteMuted) {
        if ([self.delegate respondsToSelector:@selector(rtcEngine:didReceivedRemoteVideoStateChange:videoEnable:)]) {
            [self.delegate rtcEngine:self didReceivedRemoteVideoStateChange:uid videoEnable:NO];
        }
    } else if (state == AgoraVideoRemoteStateStarting) {
        if ([self.delegate respondsToSelector:@selector(rtcEngine:didReceivedRemoteVideoStateChange:videoEnable:)]) {
            [self.delegate rtcEngine:self didReceivedRemoteVideoStateChange:uid videoEnable:YES];
        }
    }
}

/// 远端用户禁用视频流
- (void)rtcEngine:(AgoraRtcEngineKit* _Nonnull)engine didVideoMuted:(BOOL)muted byUid:(NSUInteger)uid {
    MWLog(@"-------------------------- 对方视频Mute变化：%d--------------------------", muted);
    if ([self.delegate respondsToSelector:@selector(rtcEngine:didReceivedRemoteVideoStateChange:videoEnable:)]) {
        [self.delegate rtcEngine:self didReceivedRemoteVideoStateChange:uid videoEnable:!muted];
    }
}

/// 远端用户禁用摄像头
- (void)rtcEngine:(AgoraRtcEngineKit* _Nonnull)engine didVideoEnabled:(BOOL)enabled byUid:(NSUInteger)uid {
    MWLog(@"-------------------------- 对方视频Enabled变化：%d--------------------------", enabled);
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

/// 错误警告
- (void)rtcEngine:(AgoraRtcEngineKit* _Nonnull)engine didOccurWarning:(AgoraWarningCode)warningCode {
    MWLog(@"-------------------------- 声网错误警告:%ld --------------------------", (long)warningCode);
}

/// 错误回调
- (void)rtcEngine:(AgoraRtcEngineKit* _Nonnull)engine didOccurError:(AgoraErrorCode)errorCode {
    MWLog(@"-------------------------- 声网错误回调:%ld --------------------------", (long)errorCode);
}

#pragma mark - 连接状态处理

- (void)rtcEngine:(AgoraRtcEngineKit *)engine connectionChangedToState:(AgoraConnectionStateType)state reason:(AgoraConnectionChangedReason)reason
{
    // 终端倒计时10s
    // 重新连接中
    if (state == AgoraConnectionStateReconnecting && reason == AgoraConnectionChangedInterrupted) {
        
        // 开始倒计时
        
        if (!_terminalTimer) {
            self.countDownTime = [NSDate timeInterval];
            [self.terminalTimer fire];
        }
        
        
    }
    
    
    if (state == AgoraConnectionStateConnected || reason == AgoraConnectionChangedJoinSuccess) {
        
        [self cancelTimer];
        
    }
}

#pragma mark - 设置
/// 切换摄像头
- (BOOL)switchCamera {
    [self.capturerManager switchCamera];
    [FUManager.shareManager onCameraChange];
//    [self.agoraKit switchCamera];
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
    MWLog(@"-------------------------- Engine设置%@角色%@ --------------------------", role == GCRtcRoleBroadcaster ? @"麦上" : @"麦下", success ? @"成功" : @"失败");
    return success;
}

/// 刷新Token
- (void)renewToken:(NSString *)token {
    [self.agoraKit renewToken:token];
}



#pragma mark - 10秒倒计时优化

- (void)cancelTimer
{
    if (_terminalTimer) {
        //消息倒计时
        self.countDownTime = 0;
        [self.terminalTimer invalidate];
        _terminalTimer = nil;
    }
}


- (AFTimer *)terminalTimer {
    if (!_terminalTimer) {
        _terminalTimer = [AFTimer GCDTimerWithInterval:2 target:self selector:@selector(coutDown) userInfo:nil repeats:YES queue:dispatch_get_global_queue( DISPATCH_QUEUE_PRIORITY_DEFAULT, 0)];
    }
    return _terminalTimer;
}



- (void)coutDown
{
    
    int64_t diffTime = [NSDate timeInterval] - self.countDownTime;
    
    BOOL timeSatisfy = NO;
    if (diffTime >= 10*1000) {
        timeSatisfy = YES;
    }
    
    if (timeSatisfy) {
        MWSafePerformOnMainThead(^{
            if (self.endCallHandler) {
                self.endCallHandler();
            }
        });
    }
   
}


@end
