//
//  GCVideoRecordManager.h
//  GCPublic
//
//  Created by xqh on 2022/1/26.
//

#import <Foundation/Foundation.h>


#import <AVFoundation/AVCaptureVideoPreviewLayer.h>
#import <AVFoundation/AVFoundation.h>

@protocol QX9_GCVideoRecordManagerDelegate_MY7 <NSObject>

- (void)recordProgress:(CGFloat)progress;

@end


NS_ASSUME_NONNULL_BEGIN


@interface QX9_GCVideoRecordManager_MY7 : NSObject
///正在录制
@property (atomic, assign, readonly) BOOL isCapturing;
///是否暂停
@property (atomic, assign, readonly) BOOL isPaused;
///当前录制时间
@property (atomic, assign, readonly) CGFloat currentRecordTime;
///录制最长时间
@property (atomic, assign)           CGFloat maxRecordTime;
///视频路径
@property (atomic, strong)           NSString *videoPath;
/// 捕捉图像
@property (nonatomic, readonly,getter=isRunning) BOOL isRunning;

@property (weak, nonatomic) id<QX9_GCVideoRecordManagerDelegate_MY7>delegate;


/**
 捕获到的视频呈现的layer

 @return AVCaptureVideoPreviewLayer
 */
- (AVCaptureVideoPreviewLayer *)previewLayer;

/**
 拍照

 @param callback 返回图片
 */
- (void)takePhoto:(void(^)(UIImage *image))callback;

/**
 开启摄像头
 */
- (void)startUp;

/**
 关闭摄像头
 */
- (void)shutdown;

/**
 开始录制
 */
- (void) startCapture;

/**
 暂停录制
 */
- (void) pauseCapture;

/**
 停止录制

 @param isSuccess 是否是成功的录制操作
 @param handler 返回视频第一帧图像和视频在磁盘中的路径
 */
- (void) stopCaptureWithStatus:(BOOL)isSuccess handler:(void (^)(UIImage *movieImage,NSString *path))handler;

/**
 继续录制
 */
- (void) resumeCapture;

/**
 开启闪光灯
 */
- (void)openFlashLight;

/**
 关闭闪光灯
 */
- (void)closeFlashLight;

/**
 切换前后置摄像头

 @param isFront YES: 前置, NO: 后置
 */
- (void)changeCameraInputDeviceisFront:(BOOL)isFront;

/**
 将mov的视频转成mp4

 @param mediaURL 视频地址
 @param handler 返回视频第一帧图像和视频在磁盘中的路径
 */
- (void)changeMovToMp4:(NSURL *)mediaURL dataBlock:(void (^)(UIImage *movieImage,NSString *path))handler;

/**
 设置对焦点和曝光度

 @param focusMode 对焦模式
 @param exposureMode 曝光模式
 @param point 点击的位置
 */
-(void)focusWithMode:(AVCaptureFocusMode)focusMode exposureMode:(AVCaptureExposureMode)exposureMode atPoint:(CGPoint)point;

//@protocol GCVideoRecordManagerDelegate <NSObject>
//
//- (void)videoRecordDidStopFilePath:(NSURL *)fileUrl duration:(NSTimeInterval)duration;
//
//@end
//
//@interface GCVideoRecordManager : NSObject
//
//
//@property (nonatomic, weak) id<GCVideoRecordManagerDelegate> delegate;
//
//
///**
// *  初始化AVCapture会话
// */
//- (void)initAVCaptureSessionWithView:(UIView *)view;
//
//
///**
// *  开启会话
// */
//- (void)startSession;
//
///**
// *  停止会话
// */
//- (void)stopSession;
//
//
///**
// *  开始录制视频
// */
//- (void)startVideoRecorderWithFilePath:(NSString *)filePath;
//
///**
// *  结束录制视频
// */
//- (void)stopVideoRecorder;
//
///// 切换摄像头
//- (void)rotateCamera;
//
///**
// *  设置聚焦点
// *
// *  @param point 聚焦点
// */
//- (void)focusWithPoint:(CGPoint)point;
//
//- (void)pinchVideoWithGesture:(UIPinchGestureRecognizer *)gesture;
//
//
//#pragma mark - ！！！之后移
///**
// *  开始监听屏幕方向
// */
//- (void)startUpdateAccelerometer;
//
///**
// *  停止监听屏幕方向
// */
//- (void)stopUpdateAccelerometer;


@end

NS_ASSUME_NONNULL_END
