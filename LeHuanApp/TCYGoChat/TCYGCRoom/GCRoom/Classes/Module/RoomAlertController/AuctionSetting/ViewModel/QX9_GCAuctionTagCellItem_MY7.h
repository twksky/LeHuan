//
//  GCAuctionTagCellItem.h
//  Pods
//
//  Created by HuanZheng on 2022/6/17.
//
// GCAuctionTagCell 的item

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAuctionTagCellItem_MY7 : NSObject
//文本
@property (nonatomic, copy) NSString *text;
//字体，计算宽度用
@property (nonatomic, strong) UIFont *font;
//是否处于选择状态
@property (nonatomic, assign) BOOL isSelected;
//cell尺寸
@property (nonatomic, assign) CGSize cellSize;
//点击回调
@property (nonatomic, copy) void(^didSelectHandler)(QX9_GCAuctionTagCellItem_MY7 *item);

/// 初始化
- (instancetype)initWithText:(NSString *)text
                        font:(UIFont *)font
                  isSelected:(BOOL)isSelected
            didSelectHandler:(void(^)(QX9_GCAuctionTagCellItem_MY7 * item))didSelectHandler;

@end

NS_ASSUME_NONNULL_END
