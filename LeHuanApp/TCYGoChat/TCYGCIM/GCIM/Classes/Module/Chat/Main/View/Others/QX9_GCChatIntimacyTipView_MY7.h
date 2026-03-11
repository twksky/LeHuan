//
//  GCChatIntimacyTipView.h
//  GCIM
//
//  Created by pst on 2022/4/15.
//
//  热聊-1.8度亲密度任务解锁tip
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatIntimacyTipView_MY7 : UIView

// 展示热聊任务解锁气泡
+(void)showIntimacyTipViewWithIsShow:(BOOL)isShow inView:(UIView *)view unlockTaskBlock:(void (^)(void))unlockTaskBlock;
@end

NS_ASSUME_NONNULL_END
