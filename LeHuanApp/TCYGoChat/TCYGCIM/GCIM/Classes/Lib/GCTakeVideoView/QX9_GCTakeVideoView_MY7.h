//
//  GCTakeVideoView.h
//  GCIM
//
//  Created by xqh on 2022/1/26.
//

#import <UIKit/UIKit.h>

@class QX9_GCTakeVideoView_MY7;

@protocol GCTakeVideoViewDelegate <NSObject>
@optional
///点击拍摄照片
- (void)takePhotoWithTakePhotoView:(QX9_GCTakeVideoView_MY7 *)takePhotoView;

/////长按录制视频
//- (void)takeVideoWithTakePhotoView:(GCTakeVideoView *)takePhotoView gesture:(UILongPressGestureRecognizer *)gesture;
///长按录制视频开始
- (void)takeVideoStart;
///长按录制视频结束
- (void)takeVideoStop;

///pinch手势
- (void)handlePinchWithTakePhotoView:(QX9_GCTakeVideoView_MY7 *)takePhotoView gesture:(UIPinchGestureRecognizer *)gesture;

/// 关闭
- (void)closeActionWithTakePhotoView;

/// 切换摄像头
- (void)rotateCamera:(BOOL)front;

/// 取消
- (void)cancelWithTakePhotoView;

/// 确认并返回
- (void)confirmWithTakePhotoView;

/// 重播
- (void)replayWithTakePhotoView;

@end


@interface QX9_GCTakeVideoView_MY7 : UIView

@property (nonatomic, weak) id<GCTakeVideoViewDelegate> delegate;

@property (nonatomic, strong) UIView *viewContainer;//视频视图容器
/**
 *  设置进度条的录制视频时长百分比 = 当前录制时间 / 最大录制时间
 */
@property (nonatomic, assign) CGFloat progressPercentage;


- (void)previewPhotoWithImage:(UIImage *)image andOrientation:(UIDeviceOrientation)orientation;
- (void)screenRotateChangeUIWithOrientation:(UIDeviceOrientation *)orientation;

/**
 *  提示语动画
 */
- (void)tipLabelAnimation;
/**
 *  预览录制的视频
 */
- (void)previewVideoAfterShootWithUrl:(NSURL *)url;

- (void)startBtnAnimation;
- (void)reverTakeView;
/**
 *  配置默认UI信息
 */
- (void)configDefaultUIDisplay;
@end

