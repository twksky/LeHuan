//
//  GCChatIntimacyView.h
//  GCIM
//
//  Created by xqh on 2022/3/3.
//
// 聊天 亲密度弹窗


#import <UIKit/UIKit.h>

@class GCUserModel;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatIntimacyView_MY7 : UIView

+ (void)showIntimacyView:(GCUserModel *)user callIntimacy:(int64_t)inti protectEach:(BOOL)each inView:(UIView *)view unlockTaskBlock:(void (^)(void))unlockTaskBlock;

@end

NS_ASSUME_NONNULL_END
