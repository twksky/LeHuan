//
//  MWMenuItem.m
//  MWAlerter
//
//  Created by apple on 2020/12/24.
//

#import "MWMenuItem.h"

@implementation MWMenuItem

/// 构造方法
+ (instancetype)itemWithTitle:(NSString *)title image:(UIImage *)image target:(id)target selector:(SEL)selector userInfo:(id)userInfo {
    MWMenuItem *item = MWMenuItem.new;
    item.title = title;
    item.image = image;
    item.target = target;
    item.selector = selector;
    item.userInfo = userInfo;
    return item;
}

/**
 * @brief 构造方法
 *
 * @param image 图片，支持UIImage，NSString，NSData
 * @param title 标题，支持NSString，NSAttributeString
 * @param subTitle 子标题，支持NSString，NSAttributeString
 */
+ (instancetype)itemWithImage:(id)image title:(id)title subTitle:(id)subTitle {
    MWMenuItem *item = MWMenuItem.new;
    item.title = title;
    item.subTitle = subTitle;
    item.image = image;
    return item;
}

/// 获取展示的图片
- (UIImage *)displayImage {
    if ([self.image isKindOfClass:UIImage.class]) {
        return self.image;
    } else if ([self.image isKindOfClass:NSString.class]) {
        return [UIImage imageNamed:self.image];
    } else if ([self.image isKindOfClass:NSData.class]) {
        return [UIImage imageWithData:self.image];
    }
    return nil;
}

@end

@implementation MWMenuStyle

- (instancetype)init {
    if (self = [super init]) {
        
        self.backgroundColor = [UIColor colorWithRed:0 green:0 blue:0 alpha:1];
        self.textColor = UIColor.whiteColor;
        self.font = [UIFont systemFontOfSize:10];
        self.itemInsets = UIEdgeInsetsMake(5, 5, 5, 5);
        self.offset = CGPointMake(0, 30);
        self.image_space_title = 5.f;
        self.cornerRadius = 16.f;
        self.arrowSize = 8.f;
        self.lineInsets = 5.f;
        self.arrowOffset = -3.f;
        self.anchorPointInsets = UIEdgeInsetsMake(88, 0, 40, 0);
        self.lineColor = UIColor.whiteColor;
        self.backgroundImageDirection = MWMenuArrowDirectionBottom;
    }
    return self;
}

@end
