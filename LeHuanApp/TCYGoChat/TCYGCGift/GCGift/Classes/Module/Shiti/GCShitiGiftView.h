//
//  GCShitiGiftView.h
//  GCGift
//
//  Created on 2024.
//  实物好礼视图
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class GCShitiGiftView;

/// 标签页类型GCApplicationProxy
typedef NS_ENUM(NSInteger, GCShitiGiftTabType) {
    GCShitiGiftTabTypeReceived = 0,  // 我收到的
    GCShitiGiftTabTypeSent = 1,      // 我赠送的
    GCShitiGiftTabTypeRanking = 2    // 排行榜
};

/// 实物好礼视图
@interface GCShitiGiftView : UIView

/// 当前选中的标签页
@property (nonatomic, assign, readonly) GCShitiGiftTabType currentTabType;

/// 卡片视图占屏幕高度的比例（默认0.5，即50%）
@property (nonatomic, assign) CGFloat cardViewHeightRatio;

/// 显示视图
/// @param superView 父视图
- (void)showInView:(UIView *)superView;

/// 隐藏视图
//- (void)dismiss;

@end

NS_ASSUME_NONNULL_END

