//
//  GCMotionManager.h
//  GCPublic
//
//  Created by xqh on 2022/1/27.
//
// 设备方向


#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import <UIKit/UIKit.h>

@protocol QX9_GCMotionManagerDeviceOrientationDelegate_MY7<NSObject>
@optional
- (void)motionManagerDeviceOrientation:(UIDeviceOrientation)deviceOrientation;

@end


NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMotionManager_MY7 : NSObject
@property (nonatomic ,assign) UIDeviceOrientation deviceOrientation;
@property (nonatomic ,assign) AVCaptureVideoOrientation videoOrientation;
@property (nonatomic ,weak) id<QX9_GCMotionManagerDeviceOrientationDelegate_MY7>delegate;


+ (instancetype)defaultManager;

/**
 开始方向监测
 */
- (void)startDeviceMotionUpdates;

/**
 结束方向监测
 */
- (void)stopDeviceMotionUpdates;

/**
 设置设备取向

 @return 返回视频捕捉方向
 */
- (AVCaptureVideoOrientation)currentVideoOrientation;

@end
NS_ASSUME_NONNULL_END
