//
//  CapturerManager.m
//  BeautifyExample
//
//  Created by LSQ on 2020/8/3.
//  Copyright © 2020 Agora. All rights reserved.
//

#import "CapturerManager.h"
#import <FURenderKit/FURenderKit.h>
#import "MWCache+Disk.h"
#import "GCBeautyModel.h"
#import "FUManager.h"

#define CM_DEGREES_TO_RADIANS(x) (x * M_PI/180.0)

@interface CapturerManager ()
@property (nonatomic, strong) AGMCameraCapturer *cameraCapturer;
@property (nonatomic, strong) AGMCapturerVideoConfig *videoConfig;
@property (nonatomic, weak) id<CapturerManagerDelegate> delegate;
/** 如果在后台启动摄像头，无法启动成功，需要在前台恢复 */
@property (assign) BOOL            shouldRestart;
@end

@implementation CapturerManager
@synthesize consumer;

- (void)initCapturer {
    self.cameraCapturer = [[AGMCameraCapturer alloc] initWithConfig:self.videoConfig];
    self.cameraCapturer.delegate = self;
}

- (void)didOutputPixelBuffer:(CVPixelBufferRef)pixelBuffer frameTime:(CMTime)time {
    if ([self.delegate respondsToSelector:@selector(processFrame:)]) {
        CVPixelBufferRef outputPixelBuffer = [self.delegate processFrame:pixelBuffer];
        if (!outputPixelBuffer) return;
        [self.consumer consumePixelBuffer:outputPixelBuffer withTimestamp:time rotation:AgoraVideoRotationNone];
    }
}

- (void)didOutputVideoFrame:(id<AGMVideoFrame>)frame {
    if ([frame isKindOfClass:AGMCVPixelBuffer.class]) {
        if ([self.delegate respondsToSelector:@selector(processFrame:)]) {
            AGMCVPixelBuffer *agmPixelBuffer = frame;
            CVPixelBufferRef outputPixelBuffer = [self.delegate processFrame:agmPixelBuffer.pixelBuffer];
            if (!outputPixelBuffer) return;
            [self.consumer consumePixelBuffer:outputPixelBuffer withTimestamp:CMTimeMake(CACurrentMediaTime() * 1000, 1000) rotation:AgoraVideoRotationNone];
            if (self.videoView) {
                AGMCVPixelBuffer *newPixelBuffer = [[AGMCVPixelBuffer alloc] initWithPixelBuffer:outputPixelBuffer];
                [newPixelBuffer setParamWithWidth:agmPixelBuffer.width height:agmPixelBuffer.height rotation:agmPixelBuffer.rotation timeStampMs:agmPixelBuffer.timeStampMs];
                [self.videoView renderFrame:newPixelBuffer];
            }
        }
    } else if ([frame isKindOfClass:AGMNV12Texture.class]) {
        AGMNV12Texture *nv12Texture = frame;
        CVPixelBufferRef outputPixelBuffer = [self.delegate processFrame:nv12Texture.pixelBuffer];
        if (!outputPixelBuffer) return;
        [self.consumer consumePixelBuffer:outputPixelBuffer withTimestamp:CMTimeMake(1, (int32_t)frame.timeStampMs) rotation:AgoraVideoRotationNone];
        if (self.videoView) {
            AGMNV12Texture *newTexture = [[AGMNV12Texture alloc] init];
            [newTexture uploadPixelBufferToTextures:outputPixelBuffer];
            [newTexture setParamWithWidth:nv12Texture.width height:nv12Texture.height rotation:nv12Texture.rotation timeStampMs:nv12Texture.timeStampMs];
            [self.videoView renderFrame:nv12Texture];
        }
    }
}

#pragma mark Public
- (instancetype)initWithVideoConfig:(AGMCapturerVideoConfig *)config delegate:(id <CapturerManagerDelegate>)delegate {
    self = [super init];
    if (self) {
        self.videoConfig = config;
        self.delegate = delegate;
        [self initCapturer];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(applicationDidBecomeActiveNotification) name:UIApplicationDidBecomeActiveNotification object:nil];
    }
    return self;
}

- (void)applicationDidBecomeActiveNotification {
    if (!self.shouldRestart || !self.isCapture) return;
    self.shouldRestart = NO;
    [self.cameraCapturer start];
    if (self.videoView.superview) {
        self.videoView.frame = self.videoView.superview.bounds;
    }
}

- (void)startCapture {
    BOOL isStart =  [self.cameraCapturer start];
    if(isStart){
        NSLog(@"---------摄像头开启成功---------");
    }else{
        NSLog(@"---------摄像头开启失败---------");
        
    }
    self.isCapture = YES;
    dispatch_async(dispatch_get_main_queue(), ^{
        if (UIApplication.sharedApplication.applicationState == UIApplicationStateBackground) {
            self.shouldRestart = YES;
        }
    });
}

- (void)stopCapture {
    [self.cameraCapturer stop];
    self.isCapture = NO;
    self.shouldRestart = NO;
}

- (void)switchCamera {
    [self.cameraCapturer switchCamera];
}

#pragma mark - AgoraVideoSourceProtocol
- (AgoraVideoBufferType)bufferType {
    return AgoraVideoBufferTypePixelBuffer;
}

- (void)shouldDispose {
    [self stopCapture];
}

- (BOOL)shouldInitialize {
    // 如果SDK未初始化过美颜参数，在这里同步一次美颜参数
    if (MWCache.beauty.beautyEnable) {
        if (!FURenderKit.shareRenderKit.beauty) {
            [FUManager.shareManager updateBeauty:GCBeautyModel.getCurrentBeauty makeup:GCBeautyModel.getCurrentMakeup];
        }
    }
    return YES;
}

- (void)shouldStart {
    [self startCapture];
}

- (void)shouldStop {
    [self stopCapture];
}


- (AgoraVideoCaptureType)captureType {
    return AgoraVideoCaptureTypeCamera;
}



@end
