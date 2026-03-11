//
//  UILabel+MWExtension.h
//  MWUIKit
//
//  Created by apple on 2022/1/12.
//

#import <UIKit/UIKit.h>

@interface UILabel (MWExtension)


/*!
 * @brief 改变某段文字的字体、颜色
 *
 * @note 如果label原来的内容为空，则该方法会创建一个新的富文本并赋值到attributeText
 * @param subString：需要改变的字符串，如果label中存在重复的该字符串，则只会改变第一个
 * @param font：设置的字体
 * @param color：设置的字体颜色
 */
- (void)attributeWithSubString:(NSString *)subString font:(UIFont *)font color:(UIColor *)color;


/// 计算size
- (CGSize)sizeForBoundingSize:(CGSize)size;


#pragma mark - 链式调用
- (instancetype)makeText:(NSString *)text;
- (instancetype)makeAttributedText:(NSAttributedString *)attributedText;
- (instancetype)makeTextColor:(UIColor *)color;
- (instancetype)makeFont:(UIFont *)font;
- (instancetype)makeAlignment:(NSTextAlignment)alignment;
- (instancetype)makeNumberOfLines:(NSInteger)lines;
- (instancetype)makeLineBreakMode:(NSLineBreakMode)lineBreakMode;

@end



