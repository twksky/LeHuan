//
//  GCTakeVideoButton.h
//  GCIM
//
//  Created by xqh on 2022/1/26.
//

#import <UIKit/UIKit.h>



typedef void(^GCTakePhotoTapEventBlock)(UITapGestureRecognizer * _Nullable tapGestureRecognizer);
typedef void(^GCTakePhotoLongPressEventBlock)(UILongPressGestureRecognizer *longPressGestureRecognizer);

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCTakeVideoButton_MY7 : UIView


/**
 *  设置进度条的录制视频时长百分比 = 当前录制时间 / 最大录制时间
 */
@property (nonatomic, assign) CGFloat progressPercentage;

+ (instancetype)defaultCameraButton;

/**
 *  配置点击事件
 */
- (void)configureTapCameraButtonEventWithBlock:(GCTakePhotoTapEventBlock)tapEventBlock;

/**
 *  配置按压事件
 */
- (void)configureLongPressCameraButtonEventWithBlock:(GCTakePhotoLongPressEventBlock)longPressEventBlock;

/**
 *  开始录制前的准备动画
 */
- (void)startShootAnimationWithDuration:(NSTimeInterval)duration;

/**
 *  结束摄影动画
 */
- (void)stopShootAnimation;

@end

NS_ASSUME_NONNULL_END
