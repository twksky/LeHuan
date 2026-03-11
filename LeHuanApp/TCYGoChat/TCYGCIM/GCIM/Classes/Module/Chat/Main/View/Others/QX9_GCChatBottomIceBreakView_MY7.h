//
//  GCChatBottomIceBreakView.h
//  GCIM
//
//  Created by xqh on 2022/3/15.
//
// 聊天底部破冰提示语

#import <UIKit/UIKit.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatBottomIceBreakView_MY7 : UIView

- (void)showWithConversationType:(GCConversationType)type conversation:(GCConversation *)conv inView:(UIView *)view;

@end

NS_ASSUME_NONNULL_END
