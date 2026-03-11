//
//  GCChatActivityAwardFloatView.h
//  GCIM
//
//  Created by pst on 2022/3/30.
//
//  活动奖励飘屏
#import <UIKit/UIKit.h>
#import "TCYGCMessage.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatActivityAwardFloatView_MY7 : UIView

// data
-(void)setAwardTextWithModel:(GCMessage *)model;

// 执行文本滚动动画
/*
 * delay：延迟执行时间
 * alerterId：需要隐藏的alerterId
 * completion 动画完成
 */
-(void)startTextScrollAnimationDelay:(CGFloat)delay hideAlerterId:(int64_t)alerterId completion:(void (^)(void))completion;
@end

NS_ASSUME_NONNULL_END
