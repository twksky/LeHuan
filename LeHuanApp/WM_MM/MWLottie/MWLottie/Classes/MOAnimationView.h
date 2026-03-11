//
//  MOAnimationView.h
//  MWLottie
//
//  Created by apple on 2022/4/18.
//
//  兼容旧版本的类，在集成MWLottie库之后，应尽量使用MWAnimationView来展示Lottie动画

#import "MWAnimationView.h"


/// Describes the behavior of an AnimationView when the app is moved to the background.
typedef NS_ENUM(int, MOLottieBehaviorType) {
    /// Stop the animation and reset it to the beginning of its current play time. The completion block is called.
    MOLottieBehaviorTypeStop,
    /// Pause the animation in its current state. The completion block is called.
    MOLottieBehaviorTypePause,
    /// Pause the animation and restart it when the application moves to the foreground. The completion block is stored and called when the animation completes.
    MOLottieBehaviorTypePauseAndRestore,
    /// Stops the animation and sets it to the end of its current play time. The completion block is called.
    MOLottieBehaviorTypeForceFinish,
};


@interface MOAnimationView : MWAnimationView

- (instancetype)makeAnimationWithName:(NSString *)animationName subdirectory:(NSString *)subdir bundle:(NSBundle *)bundle;
- (instancetype)makeAnimationWithName:(NSString *)animationName filePath:(NSString *)filePath;
- (instancetype)makebackgroundBehavior:(MOLottieBehaviorType)backgroundBehavior;
- (instancetype)makeContentModel:(UIViewContentMode)contentModel;


/// 播放
/// @param playTimes 0:无限播放 1:播放一次   >1：播放（playtimes）次
- (void)playWithPlayTimes:(CGFloat)playTimes completeBlock:(void (^)(BOOL complete))complete;

/// 播放json动画
/// @param fromProgress 播放的起始进度（0-1）
/// @param toProgress 播放的结束进度（0-1）
/// @param playTimes  0:无限播放 1:播放一次   >1：播放（playtimes）次
/// @param complete 播放完成回调
- (void)playFromProgress:(CGFloat)fromProgress toProgress:(CGFloat)toProgress playTimes:(CGFloat)playTimes completeBlock:(void (^)(BOOL complete))complete;


/// 播放json动画
/// @param fromFrame  播放的起始帧数
/// @param toFrame 播放的结束帧数
/// @param playTimes 0:无限播放 1:播放一次   >1：播放（playtimes）次
/// @param complete 播放完成回调
- (void)playFromFrame:(CGFloat)fromFrame toFrame:(CGFloat)toFrame playTimes:(CGFloat)playTimes completeBlock:(void (^)(BOOL complete))complete;



@end



