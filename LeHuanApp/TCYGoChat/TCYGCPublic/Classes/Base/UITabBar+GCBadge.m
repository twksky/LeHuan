//
//  UITabBar+GCBadge.m
//  GCPublic
//
//  Created by HuanZheng on 2022/3/1.
//

#import "UITabBar+GCBadge.h"

@implementation UITabBar (GCBadge)

/// 设置红点
/// @param itemType tab 类型
/// @param badgeType 红点类型
/// @param value 数值
- (void)setBadgeWithItemType:(GCTabBarItemType)itemType badgedType:(GCBadgeType)badgeType value:(NSUInteger)value {
    UILabel *badgeView = [self getBadgeViewWithItemType:itemType];
    CGFloat itemWidth = Screen_W / self.items.count;
    if (badgeType == GCBadgeTypeRedDot) {
        badgeView.frame = CGRectMake(itemWidth * (itemType + 0.5) + 7, 5.5, 7, 7);
        badgeView.layer.cornerRadius = 3.5f;
        badgeView.text = @"";
    } else if (badgeType == GCBadgeTypeNumber) {
        NSString *valueText = @(value).stringValue;
        if (valueText.length > 2) {
            valueText = @"99+";
        }
        CGFloat width = 13;
        if (value > 9 && value < 100) {
            width += 7;
        } else if (value >= 100) {
            width += 12;
        }
        badgeView.frame = CGRectMake(itemWidth * (itemType + 0.5) + 6, 2, width, 13);
        badgeView.text = valueText;
        badgeView.layer.cornerRadius = 6.5;
    } else {
        [badgeView removeFromSuperview];
    }
    
}

- (UILabel *)getBadgeViewWithItemType:(GCTabBarItemType)itemType {
    __block UILabel *badgeView = nil;
    [self.subviews enumerateObjectsUsingBlock:^(__kindof UIView * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.tag == itemType + 200) {
            badgeView = obj;
            *stop = YES;
        }
    }];
    if (!badgeView) {
        badgeView = [[UILabel alloc] init];
        badgeView.backgroundColor = [UIColor colorWithHexString:@"#F53A67"];
        badgeView.layer.masksToBounds = YES;
        badgeView.layer.borderColor = UIColor.whiteColor.CGColor;
        badgeView.layer.borderWidth = 1.f;
        badgeView.textColor = UIColor.whiteColor;
        badgeView.font = GCFont_GilroyMedium(9);
        badgeView.textAlignment = NSTextAlignmentCenter;
        badgeView.tag = itemType + 200;
        [self addSubview:badgeView];
    }
    return badgeView;
}

@end
