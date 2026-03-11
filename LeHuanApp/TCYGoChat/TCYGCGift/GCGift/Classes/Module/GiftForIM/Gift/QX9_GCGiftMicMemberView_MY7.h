//
//  GCGiftMicMemberView.h
//  GCGift
//
//  Created by xqh on 2022/4/15.
//
// 礼物面板 - 选择麦位成员视图

#import <UIKit/UIKit.h>

@class QX9_GCChatGiftViewModel_MY7;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCGiftMicMemberView_MY7 : UIView

@property (nonatomic, copy) void(^membersChangeHandle)(NSArray *members);

- (instancetype)initWithFrame:(CGRect)frame withViewModel:(QX9_GCChatGiftViewModel_MY7 *)viewModel;

@end

NS_ASSUME_NONNULL_END
