//
//  UITabBar+GCBadge.h
//  GCPublic
//
//  Created by HuanZheng on 2022/3/1.
//
// 设置红点分类

#import <UIKit/UIKit.h>
#import "GCPublic.h"

NS_ASSUME_NONNULL_BEGIN

@interface UITabBar (GCBadge)

/// 设置红点
/// @param itemType tab 类型
/// @param badgeType 红点类型
/// @param value 数值
- (void)setBadgeWithItemType:(GCTabBarItemType)itemType badgedType:(GCBadgeType)badgeType value:(NSUInteger)value;

@end

NS_ASSUME_NONNULL_END
