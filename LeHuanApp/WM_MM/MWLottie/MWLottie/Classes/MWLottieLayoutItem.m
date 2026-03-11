//
//  MWLottieLayoutItem.m
//  MWLottieExtension
//
//  Created by apple on 2022/4/8.
//

#import "MWLottieLayoutItem.h"

@implementation MWLottieLayoutItem

- (instancetype)init {
    if (self = [super init]) {
        self.lineBreakMode = NSLineBreakByTruncatingTail;
    }
    return self;
}

#pragma mark - 构造方法
/// 构造自定义布局
+ (instancetype)itemWithPosition:(MWLottieLayoutPosition)position offset:(CGPoint)offset {
    MWLottieLayoutItem *item = MWLottieLayoutItem.new;
    item.position = position;
    item.offset = offset;
    return item;
}

/// 构造替换文字Item
+ (instancetype)itemWithText:(NSString *)text {
    MWLottieLayoutItem *item = MWLottieLayoutItem.new;
    item.text = text;
    return item;
}

/// 构造替换图片Item
+ (instancetype)itemWithImage:(UIImage *)image {
    MWLottieLayoutItem *item = MWLottieLayoutItem.new;
    item.image = image;
    return item;
}

@end
