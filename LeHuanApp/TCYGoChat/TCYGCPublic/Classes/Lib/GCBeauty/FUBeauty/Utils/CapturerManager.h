//
//  CapturerManager.h
//  BeautifyExample
//
//  Created by LSQ on 2020/8/3.
//  Copyright © 2020 Agora. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AgoraRtcKit/AgoraRtcEngineKit.h>
#import <AGMCapturer/AGMCapturer.h>
#import <AGMBase/AGMBase.h>
#import "CapturerManagerDelegate.h"
#import <AGMRenderer/AGMRenderer.h>

@interface CapturerManager : NSObject <AgoraVideoSourceProtocol, AGMVideoCameraDelegate>

- (instancetype)initWithVideoConfig:(AGMCapturerVideoConfig *)config delegate:(id <CapturerManagerDelegate>)delegate;
- (void)startCapture;
- (void)stopCapture;
- (void)switchCamera;

/** 是否在采集 */
@property (nonatomic, assign) BOOL            isCapture;
@property (nonatomic, strong) AGMEAGLVideoView *videoView;

@end

