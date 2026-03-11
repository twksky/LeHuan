//
//  AttributedStringCommon.h
//  jnWellStore
//
//  Created by 傅伟 on 2019/10/31.
//  Copyright © 2019 JNTechnology. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
 
NS_ASSUME_NONNULL_BEGIN

@interface AttributedStringCommon : NSObject


/**
 *  给文字 添加属性
 *
 *  @param title     文字
 *  @param font      字体大小
 *  @param color     文字颜色
 *  @param scale     是否等比放大
 *
 *  @return NSMutableAttributedString
 */
+ (NSMutableAttributedString *)textAttributedString:(NSString *)title
                                               font:(UIFont *)font
                                          textColor:(UIColor *)color
                                              scale:(BOOL)scale;

/**
*  给文字 添加属性
*
*  @param title     文字
*  @param fontsize      字体大小
*  @param color     文字颜色
* @param isBold     是否加粗
*  @param scale     是否缩放
*  @return NSMutableAttributedString
*/
+ (NSMutableAttributedString *)textAttributedString:(NSString *)title
                                           fontSize:(CGFloat)fontsize
                                          textColor:(UIColor *)color
                                               bold:(BOOL)isBold
                                              scale:(BOOL)scale;

/**
 *  给文字 添加中线
 *
 *  @param title     文字
 *  @param font      字体大小
 *  @param color     文字颜色
 *  @param lineColor 线颜色
 *
 *  @return NSMutableAttributedString
 */
+ (NSMutableAttributedString *)textCenterLine:(NSString *)title
                                         font:(UIFont *)font
                                    textColor:(UIColor *)color
                                    lineColor:(UIColor *)lineColor;

 
/**
 *  计算文字尺寸
 *
 *  @param text    需要计算尺寸的文字
 *  @param font    文字的字体
 *  @param maxSize 文字的最大尺寸
 */
+ (CGSize)sizeWithText:(NSString *)text
                  font:(UIFont *)font
               maxSize:(CGSize)maxSize;


/**
 *  图片加文字
 *
 *  @param text  文字
 *  @param fontSize  字体
 *  @param color 文字颜色
 *  @param image 图片
 *
 *  @return NSAttributedString
 */
+ (NSMutableAttributedString *)imageAttributedString:(NSString *)text
                                            fontSize:(CGFloat)fontSize
                                           textColor:(UIColor *)color
                                         imageHeader:(UIImage *)image;




/**
 *  图片加文字
 *
 *  @param text  文字
 *  @param fontSize  字体
 *  @param color 文字颜色
 *  @param image 图片
 *  @param bold 加粗体
 *
 *  @return NSAttributedString
 */
+ (NSMutableAttributedString *)imageAttributedString:(NSString *)text
                                            fontSize:(CGFloat)fontSize
                                           textColor:(UIColor *)color
                                         imageHeader:(UIImage *)image
                                                blod:(BOOL)bold;

/**
 *  图片加文字后缀,图片文字居中
 *
 *  @param text  文字
 *  @param fontSize  字体
 *  @param color 文字颜色
 *  @param image 图片
 *  @param bold 加粗体
 *
 *  @return NSAttributedString
 */
+ (NSMutableAttributedString *)imageAttributedString:(NSString *)text
                                            fontSize:(CGFloat)fontSize
                                           textColor:(UIColor *)color
                                            imageEnd:(UIImage *)image
                                               bolod:(BOOL)bold;


//副文本对齐处理

+ (void)qh_attributeTextAligment:(NSMutableAttributedString *)as
                        aligment:(NSTextAlignment )aligment;






/**
 *  改变字间距
 */
+ (void)changeWordSpaceForLabel:(UILabel *)label
                      WithSpace:(float)space;


/**
 *  改变行间距
 */
+ (void)changeLineSpaceForLabel:(UILabel *)label
                      WithSpace:(float)space;



/// 设置行间距
/// @param text 文本
/// @param lineSpacing 行间距
/// @param label label
+ (void)setText:(NSString*)text
    lineSpacing:(CGFloat)lineSpacing
        onLabel:(UILabel *)label;

+ (void)setText:(NSString*)text
    lineSpacing:(CGFloat)lineSpacing
     onTextView:(UITextView *)textView;

/**
 计算设置了行间距的文本大小

 @param size 限制的大小
 @param text 文本
 @param font 字体
 @param lineSpace 行间距
 @param lineBreakMode 断字模式
 @param textAlignment 排版
 @param options NSStringDrawingOptions
 @param context NSStringDrawingContext
 @return 文本大小
 */
+ (CGRect)boundingRectWithSize:(CGSize)size
                          text:(NSString *)text
                          font:(UIFont *)font
                     lineSpace:(CGFloat)lineSpace
                 lineBreakMode:(NSLineBreakMode)lineBreakMode
                 textAlignment:(NSTextAlignment)textAlignment
                       options:(NSStringDrawingOptions)options
                       context:(nullable NSStringDrawingContext *)context;

/// 带有行间距求高度 假如是行间距是5
+ (CGRect)boundsWithFont:(UIFont *)font
               needWidth:(CGFloat)needWidth
             lineSpacing:(CGFloat )lineSpacing
                withAttr:(NSMutableAttributedString *)attributeString;

/// 带有行间距求高度 假如是行间距是5
+ (CGRect)boundsWithFont:(UIFont *)font
               needWidth:(CGFloat)needWidth
             lineSpacing:(CGFloat )lineSpacing
             withContent:(NSString *)content;


+ (NSMutableAttributedString *)textAttributedString:(NSString *)title
                                               font:(UIFont *)font
                                          textColor:(UIColor *)color
                                          alignment:(NSTextAlignment)alignment
                                          lineSpace:(CGFloat)lineSpace;

/// 搜索关键字标红方法
/// @param text 文本内容
/// @param font 文本字体
/// @param textColor 文本颜色
/// @param keyword 关键字
/// @param keywordColor 关键字颜色
+ (NSMutableAttributedString *)textAttributedString:(NSString *)text
                                               font:(UIFont *)font
                                          textColor:(UIColor *)textColor
                                            keyword:(NSString*)keyword
                                       keywordColor:(UIColor *)keywordColor;

/**
 *  给文字 添加属性
 *
 *  @param title     文字
 *  @param font      字体大小
 *  @param color     文字颜色
 *  @param scale     是否缩放
 *  @return NSMutableAttributedString
 */

+ (NSMutableAttributedString *)commonTextAttrString:(NSString *)title
                                               font:(UIFont *)font
                                          textColor:(UIColor *)color
                                              scale:(BOOL)scale;

+ (void)drawLineOfDashByCAShapeLayer:(UIView *)lineView
                          lineLength:(CGFloat)lineLength
                         lineSpacing:(CGFloat)lineSpacing
                           lineColor:(UIColor *)lineColor
                       lineDirection:(BOOL)isHorizonal;

@end

NS_ASSUME_NONNULL_END
