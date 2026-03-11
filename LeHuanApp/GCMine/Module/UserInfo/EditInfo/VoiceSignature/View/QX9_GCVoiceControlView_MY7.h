//
//  GCVoiceControlView.h
//  AFBrowser
//
//  Created by Yufei on 2022/1/28.
//
// 音频录制界面 音频录制view

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCVoiceControlView_MY7 : UIButton


/// 圆环距离边缘距离 default 0
@property (nonatomic, assign) CGFloat cycleSpace;
/// 圆环宽度 default 3
@property (nonatomic, assign) CGFloat cycleWidth;
/// 圆环颜色
@property (nonatomic, strong) UIColor * cycleColor;
/// 圆环完成的执行时间 default 1.5
@property (nonatomic, assign) CGFloat maxTime;

/// 定时器时间间隔 default 0.05定时器时间间隔[越小圆环的动画越流畅]
@property (nonatomic, assign) CGFloat timerSpace;

///// 时间结束/或者结束播放 回调
//@property (nonatomic, copy) void(^completeBlk)(CGFloat durTime);


/// 播放动画
- (void)beginAnimation;
/// 停止动画
- (void)stopAnimation;

@end

NS_ASSUME_NONNULL_END
