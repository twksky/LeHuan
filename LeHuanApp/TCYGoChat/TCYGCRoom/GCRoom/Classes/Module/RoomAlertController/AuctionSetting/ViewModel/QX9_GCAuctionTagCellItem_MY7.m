//
//  GCAuctionTagCellItem.m
//  Pods
//
//  Created by HuanZheng on 2022/6/17.
//

#import "QX9_GCAuctionTagCellItem_MY7.h"
#import "NSString+YYAdd.h"
#import <YYCategories/NSObject+YYAddForKVO.h>

@implementation QX9_GCAuctionTagCellItem_MY7

- (void)dealloc {
    [self removeObserverBlocks];
}

/// 初始化
- (instancetype)initWithText:(NSString *)text
                        font:(UIFont *)font
                  isSelected:(BOOL)isSelected
            didSelectHandler:(void(^)(QX9_GCAuctionTagCellItem_MY7 * item))didSelectHandler {
    self = [super init];
    if (self) {
        self.text = text;
        self.font = font;
        self.isSelected = isSelected;
        _didSelectHandler = didSelectHandler;
    }
    return self;
}

- (void)setText:(NSString *)text {
    _text = text;
    CGFloat width = [text widthForFont:self.font] + 20;
    if (width < 45) {
        width = 45;
    }
    _cellSize = CGSizeMake(width, 32);
}

@end
