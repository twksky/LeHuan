//
//  MWAnimationView.h
//  Pods
//
//  Created by apple on 2022/4/11.
//
//  Version 1.0.2，Lottie版本：3.3.0
//  旧版本MOAnimationView循环次数兼容0为无限循环

#import <UIKit/UIKit.h>
#import <MWLottie/MWLottieLayout.h>

/// 渲染引擎
typedef NS_ENUM(NSInteger, MWLottieRenderEngine) {
    MWLottieRenderEngineMainThread,    ///< 默认
    MWLottieRenderEngineCoreAnimation, ///< 使用CoreAnimation引擎渲染，可提升CPU性能，但无法支持所有动画效果（如文本动画）
};

/// 后台模式
typedef NS_ENUM(NSInteger, MWLottieBackgroundBehavior) {
    MWLottieBackgroundBehaviorStop,  ///< 停止动画，并重置进度为开始时间
    MWLottieBackgroundBehaviorPause, ///< 暂停，默认值
    MWLottieBackgroundBehaviorPauseAndRestore, ///< 后台暂停，切换到前台重新启动
    MWLottieBackgroundBehaviorForceFinish, ///< 停止动画，并重置进度为结束时间
    MWLottieBackgroundBehaviorContinuePlaying ///< 动画在后台继续播放，这个模式不应该用于主线程渲染引擎。
};

@interface MWAnimationView : UIView

/// 自定义布局类
@property (nonatomic, strong) MWLottieLayout  *layout;

/// 循环次数，设置-1为无限循环
@property (nonatomic) CGFloat loopAnimationCount;

/// 后台模式，默认 MWLottieBackgroundBehaviorPause
@property (nonatomic) MWLottieBackgroundBehavior backgroundBehavior;

/** 渲染引擎 */
@property (nonatomic, assign) MWLottieRenderEngine renderEngine;

/// 是否正在播放
@property (nonatomic, readonly) BOOL isAnimationPlaying;

/// 播放速度，默认1
@property (nonatomic) CGFloat animationSpeed;

/// 当前播放进度
@property (nonatomic) CGFloat currentProgress;

/// 当前播放帧
@property (nonatomic) CGFloat currentFrame;

/// 当前播放时间
@property (nonatomic) NSTimeInterval currentTime;

/// 当动画正在播放时返回当前动画帧
@property (nonatomic, readonly) CGFloat realtimeAnimationFrame;

/// 在动画播放时返回当前动画进度
@property (nonatomic, readonly) CGFloat realtimeAnimationProgress;

/// 静态动画光栅化
@property (nonatomic) BOOL shouldRasterizeWhenIdle;

/// ture:以帧率设置进行动画播放，false：以设备帧率进行动画播放，默认false
@property (nonatomic) BOOL respectAnimationFrameRate;

/// 绑定json文件
- (void)attachFileName:(NSString *)fileName bundle:(NSBundle *)bundle;

/// 播放及完成回调
- (void)playWithCompletion:(void (^)(BOOL))completion;

/// 指定进度播放
- (void)playFromProgress:(CGFloat)fromProgress toProgress:(CGFloat)toProgress completion:(void (^)(BOOL))completion;

/// 指定帧播放
- (void)playFromFrame:(CGFloat)fromFrame toFrame:(CGFloat)toFrame completion:(void (^)(BOOL))completion;

/// 停止播放
- (void)stop;

/// 暂停播放
- (void)pause;

/// 刷新imageProvider提供的图像
- (void)reloadImages;

/// 强制重新绘制内容
- (void)forceDisplayUpdate;

/// Logs all child keypaths.
- (void)logHierarchyKeypaths;

@end



