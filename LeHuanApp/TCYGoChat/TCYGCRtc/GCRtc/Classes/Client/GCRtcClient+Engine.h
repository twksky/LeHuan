//
//  GCRtcClient+Engine.h
//  GCRtc
//
//  Created by alfie on 2022/2/22.
//
//  处理音视频SDK的回调逻辑

#import "GCRtcClient.h"
#import "GCRtcClient+Extension.h"

@interface GCRtcClient (Engine) <GCRtcEngineDelegate>

/// 麦克风开关
- (void)enableMicrophone:(BOOL)enable;

/// 扬声器开关
- (void)enableSpeaker:(BOOL)enable;

/// 摄像头开关
- (void)enableCamera:(BOOL)enable;

/// 切换摄像头
- (void)switchCamera;

#pragma mark - 不看对方

- (void)lookOther;

- (void)enableBeauty;

@end



