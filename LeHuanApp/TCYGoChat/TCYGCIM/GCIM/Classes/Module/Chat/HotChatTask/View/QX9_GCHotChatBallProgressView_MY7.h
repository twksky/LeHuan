//
//  GCHotChatBallProgressView.h
//  GCIM
//
//  Created by HuanZheng on 2022/4/15.
//
// 水晶球进度view

#import <UIKit/UIKit.h>

/// 水晶球进度枚举
typedef NS_ENUM(NSUInteger, GCHotChatBallProgressLevel) {
    GCHotChatBallProgressLevelNone,
    GCHotChatBallProgressLevelOne,// 0- 80 (例如：0 < x <= 80)
    GCHotChatBallProgressLevelTwo,// 80 - 200
    GCHotChatBallProgressLevelThree,// 200 - 1000
    GCHotChatBallProgressLevelFour,// 1000 - 3000
    GCHotChatBallProgressLevelFive,// 3000 - 8000
    GCHotChatBallProgressLevelSix,// 8000以上
};


NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHotChatBallProgressView_MY7 : UIView
//进度等级(更新等级会触发播放动画)
@property (nonatomic, assign) GCHotChatBallProgressLevel level;

/// 强制播放动画
- (void)forcePlay;
@end

NS_ASSUME_NONNULL_END
