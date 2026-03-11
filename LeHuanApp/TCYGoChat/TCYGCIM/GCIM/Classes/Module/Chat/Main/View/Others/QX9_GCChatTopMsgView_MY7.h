//
//  GCChatTopMsgView.h
//  GCIM
//
//  Created by xqh on 2022/3/3.
//

#import <UIKit/UIKit.h>
@class GCMessage;
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatTopMsgView_MY7 : UIView

+ (void)showWithMsg:(GCMessage *)msg memberRole:(NSInteger)role inView:(UIView *)view;

@end

NS_ASSUME_NONNULL_END
