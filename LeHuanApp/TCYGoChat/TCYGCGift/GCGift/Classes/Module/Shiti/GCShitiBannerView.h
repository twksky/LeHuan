//
//  GCShitiBannerView.h
//  GCGift
//
//  Created by twksky on 2025/11/13.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface GCShitiBannerView : UIView

/// banner点击回调
@property (nonatomic, copy, nullable) void(^bannerTapBlock)(void);

/// 关闭按钮点击回调
@property (nonatomic, copy, nullable) void(^closeBtnTapBlock)(void);

/// 计算view的高度（根据屏幕宽度）
+ (CGFloat)viewHeight;

- (void)showWithConversationTypeinView:(UIView *)view;

@end

NS_ASSUME_NONNULL_END
