//
//  AttributedStringCommon.m
//  jnWellStore
//
//  Created by 傅伟 on 2019/10/31.
//  Copyright © 2019 JNTechnology. All rights reserved.
//

#import "AttributedStringCommon.h"

@implementation AttributedStringCommon


/**
 *  给文字 添加属性
 *
 *  @param title     文字
 *  @param font      字体大小
 *  @param color     文字颜色
 *  @param scale     是否缩放
 *  @return NSMutableAttributedString
 */
+ (NSMutableAttributedString *)textAttributedString:(NSString *)title
                                               font:(UIFont *)font
                                          textColor:(UIColor *)color
                                              scale:(BOOL)scale
{
    NSString *aTitle = @"";
    if (title == nil || ![title isKindOfClass:[NSString class]]) {
        
    }
    else
    {
        aTitle = title;
    }

    
    if (color == nil) {
        color = [UIColor blackColor];
    }
    //NSMutableParagraphStyle *ps = [[NSParagraphStyle defaultParagraphStyle] mutableCopy];
   // [ps setLineBreakMode:NSLineBreakByTruncatingTail];
//    NSDictionary *attrDict1 = @{NSFontAttributeName: font,NSForegroundColorAttributeName:color,NSParagraphStyleAttributeName:ps,
//                                NSUnderlineStyleAttributeName:[NSNumber numberWithInteger:NSUnderlineStyleNone]};
    NSDictionary *attrDict1 = @{NSFontAttributeName: font,NSForegroundColorAttributeName:color,
                                NSUnderlineStyleAttributeName:[NSNumber numberWithInteger:NSUnderlineStyleNone]};
    
    NSMutableAttributedString *content = [[NSMutableAttributedString alloc] initWithString:aTitle
                                                                                attributes:attrDict1];
    
    return content;
}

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
                                              scale:(BOOL)scale
{
    NSString *aTitle = @"";
    if (title == nil || ![title isKindOfClass:[NSString class]]) {
        
    }
    else
    {
        aTitle = title;
    }
    UIFont *font = nil;
    
    //是否加大字体
    if (scale) {
        fontsize = [self fit_fontSize:fontsize];
    }
    
    if (isBold) {
        font = [UIFont boldSystemFontOfSize:fontsize];
    }else{
        font = [UIFont systemFontOfSize:fontsize];
    }
    
    
    if (color == nil) {
        color = [UIColor blackColor];
    }
    NSMutableParagraphStyle *ps = [[NSParagraphStyle defaultParagraphStyle] mutableCopy];
    [ps setLineBreakMode:NSLineBreakByTruncatingTail];
    NSDictionary *attrDict1 = @{NSFontAttributeName: font,NSForegroundColorAttributeName:color,NSParagraphStyleAttributeName:ps,
                                NSUnderlineStyleAttributeName:[NSNumber numberWithInteger:NSUnderlineStyleNone]};
    
    NSMutableAttributedString *content = [[NSMutableAttributedString alloc] initWithString:aTitle
                                                                                attributes:attrDict1];
    
    return content;
}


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
                                    lineColor:(UIColor *)lineColor
{
    NSString *aTitle = @"";
    if (title == nil || ![title isKindOfClass:[NSString class]]) {
        
    }
    else
    {
        aTitle = title;
    }
    NSDictionary *attrDict1 = @{NSForegroundColorAttributeName:color,
                                NSUnderlineColorAttributeName: lineColor,
                                NSStrikethroughStyleAttributeName:[NSNumber numberWithInteger:NSUnderlineStyleSingle],
                                NSFontAttributeName: font,NSBaselineOffsetAttributeName:@(0) };
    
    NSMutableAttributedString *content = [[NSMutableAttributedString alloc] initWithString:aTitle attributes:attrDict1];
    //    NSRange contentRange = {0,[content length]};
    //    [content addAttribute:NSStrikethroughStyleAttributeName
    //                    value:[NSNumber numberWithInteger:NSUnderlineStyleSingle]
    //                    range:contentRange];
    
    return content;
    
}


/**
 *  计算文字尺寸
 *
 *  @param text    需要计算尺寸的文字
 *  @param font    文字的字体
 *  @param maxSize 文字的最大尺寸
 */
+ (CGSize)sizeWithText:(NSString *)text
                  font:(UIFont *)font
               maxSize:(CGSize)maxSize
{
    CGSize size;
    size = [text boundingRectWithSize:maxSize
                              options:NSStringDrawingUsesLineFragmentOrigin
                           attributes:@{NSFontAttributeName:font}
                              context:nil].size;
    return size;
}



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
{
    UIFont *font = [UIFont systemFontOfSize:fontSize];
    UIFont *halfFont = [UIFont systemFontOfSize:fontSize/2.0f];
    
    
    NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:text];
    //为所有文本设置字体
    [attributedString addAttribute:NSFontAttributeName
                             value:font
                             range:NSMakeRange(0, [attributedString length])];
    [attributedString addAttribute:NSForegroundColorAttributeName
                             value:color
                             range:NSMakeRange(0, [attributedString length])];
    [attributedString addAttribute:NSBaselineOffsetAttributeName
                             value:@((font.lineHeight - halfFont.lineHeight)/2 + ((font.descender - halfFont.descender)))
                             range:NSMakeRange(0, [attributedString length])];
    
    //NSTextAttachment *textAttachment = [[NSTextAttachment alloc] initWithData:nil ofType:nil];
    //textAttachment.image = image;
    
    CGFloat imgWidth = image.size.width;
    CGFloat imgHeight = image.size.height;
    
    CGFloat rate = imgWidth/imgHeight;
    
    CGFloat offsetY = 0;
    if (font.ascender <= imgHeight) {
        offsetY = 0;
        imgHeight = font.ascender;
        imgWidth = imgHeight*rate;
    }else{
        offsetY = (font.ascender - imgHeight)/2.0f;
    }
    
    NSTextAttachment *textAttachment = [[NSTextAttachment alloc] init];
    textAttachment.image = image;
    //textAttachment.bounds = CGRectMake(0,0,font.ascender,font.ascender);
    
    textAttachment.bounds = CGRectMake(0,offsetY,imgWidth,imgHeight);
    
    
    NSAttributedString *ias = [NSAttributedString attributedStringWithAttachment:textAttachment];
    [attributedString insertAttributedString:ias atIndex:0];
    return attributedString;
}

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
                                                blod:(BOOL)bold
{
    UIFont *font = nil;
    UIFont *halfFont = nil;
    
    if (bold) {
        font = [UIFont boldSystemFontOfSize:fontSize];
        halfFont = [UIFont boldSystemFontOfSize:fontSize/2.0f];
    }else{
        font = [UIFont systemFontOfSize:fontSize];
        halfFont = [UIFont systemFontOfSize:fontSize/2.0f];
    }
    
    
    NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:text];
    //为所有文本设置字体
    [attributedString addAttribute:NSFontAttributeName
                             value:font
                             range:NSMakeRange(0, [attributedString length])];
    [attributedString addAttribute:NSForegroundColorAttributeName
                             value:color
                             range:NSMakeRange(0, [attributedString length])];
    [attributedString addAttribute:NSBaselineOffsetAttributeName
                             value:@((font.lineHeight - halfFont.lineHeight)/2 + ((font.descender - halfFont.descender)))
                             range:NSMakeRange(0, [attributedString length])];
    
    //NSTextAttachment *textAttachment = [[NSTextAttachment alloc] initWithData:nil ofType:nil];
    //textAttachment.image = image;
    
    CGFloat imgWidth = image.size.width;
    CGFloat imgHeight = image.size.height;
    
    CGFloat rate = imgWidth/imgHeight;
    
    CGFloat offsetY = 0;
    if (font.ascender <= imgHeight) {
        offsetY = 0;
        imgHeight = font.ascender;
        imgWidth = imgHeight*rate;
    }else{
        offsetY = (font.ascender - imgHeight)/2.0f;
    }
    
    NSTextAttachment *textAttachment = [[NSTextAttachment alloc] init];
    textAttachment.image = image;
    //textAttachment.bounds = CGRectMake(0,0,font.ascender,font.ascender);
    
    textAttachment.bounds = CGRectMake(0,offsetY,imgWidth,imgHeight);
    
    
    NSAttributedString *ias = [NSAttributedString attributedStringWithAttachment:textAttachment];
    [attributedString insertAttributedString:ias atIndex:0];
    return attributedString;
}


/**
*  图片加文字后缀,图片文字居中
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
                                            imageEnd:(UIImage *)image
                                               bolod:(BOOL)bold;
{
    UIFont *font = [UIFont systemFontOfSize:fontSize];
    UIFont *halfFont = [UIFont systemFontOfSize:fontSize/2.0f];
    
    if (bold) {
        font = [UIFont boldSystemFontOfSize:fontSize];
        halfFont = [UIFont boldSystemFontOfSize:fontSize/2.0f];
    }else{
        font = [UIFont systemFontOfSize:fontSize];
        halfFont = [UIFont systemFontOfSize:fontSize/2.0f];
    }
    
    NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:text];
    //为所有文本设置字体
    [attributedString addAttribute:NSFontAttributeName
                             value:font
                             range:NSMakeRange(0, [attributedString length])];
    [attributedString addAttribute:NSForegroundColorAttributeName
                             value:color
                             range:NSMakeRange(0, [attributedString length])];
    [attributedString addAttribute:NSBaselineOffsetAttributeName
                             value:@((font.lineHeight - halfFont.lineHeight)/2 + ((font.descender - halfFont.descender)))
                             range:NSMakeRange(0, [attributedString length])];
    
    //NSTextAttachment *textAttachment = [[NSTextAttachment alloc] initWithData:nil ofType:nil];
    //textAttachment.image = image;
    
    CGFloat imgWidth = image.size.width;
    CGFloat imgHeight = image.size.height;
    
    CGFloat rate = imgWidth/imgHeight;
    
    CGFloat offsetY = 0;
    if (font.ascender <= imgHeight) {
        offsetY = 0;
        imgHeight = font.ascender;
        imgWidth = imgHeight*rate;
    }else{
        offsetY = (font.ascender - imgHeight)/2.0f;
    }
    
    NSTextAttachment *textAttachment = [[NSTextAttachment alloc] init];
    textAttachment.image = image;
    textAttachment.bounds = CGRectMake(0,1,font.ascender,font.ascender);
    
    // textAttachment.bounds = CGRectMake(0,offsetY,imgWidth,imgHeight);
    
    
    NSAttributedString *ias = [NSAttributedString attributedStringWithAttachment:textAttachment];
    //[attributedString insertAttributedString:ias atIndex:0];
    [attributedString appendAttributedString:ias];
    return attributedString;
}


+ (void)qh_attributeTextAligment:(NSMutableAttributedString *)as
                        aligment:(NSTextAlignment )aligment
{
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    [paragraphStyle setAlignment:aligment];
       
    [as addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, as.length)];
}


/**
 *  改变字间距
 */
+ (void)changeWordSpaceForLabel:(UILabel *)label
                      WithSpace:(float)space {
    NSString *labelText = label.text;
    NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:labelText attributes:@{NSKernAttributeName:@(space)}];
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    [attributedString addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, [labelText length])];
    label.attributedText = attributedString;
    [label sizeToFit];

}

/**
 *  改变行间距
 */
+ (void)changeLineSpaceForLabel:(UILabel *)label
                      WithSpace:(float)space {
    NSString *labelText = label.text;
    NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:labelText];
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    [paragraphStyle setLineSpacing:space];
    [attributedString addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, [labelText length])];
    label.attributedText = attributedString;
    [label sizeToFit];
}

+ (void)setText:(NSString*)text
    lineSpacing:(CGFloat)lineSpacing
        onLabel:(UILabel *)label {
    if (!label) {
        return;
    }
    if (!text) {
        label.text = text;
        return;
    }
    
    NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:text];
    [attributedString addAttribute:NSFontAttributeName value:label.font range:NSMakeRange(0, [text length])];

    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    [paragraphStyle setLineSpacing:lineSpacing];
    [paragraphStyle setAlignment:label.textAlignment];
    [attributedString addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, [text length])];
    [attributedString addAttribute:NSBaselineOffsetAttributeName value:@(0) range:NSMakeRange(0, text.length)];

    label.attributedText = attributedString;
}

+ (void)setText:(NSString*)text
    lineSpacing:(CGFloat)lineSpacing
     onTextView:(UITextView *)textView {
    if (!textView) {
        return;
    }
    if (!text) {
        textView.text = text;
        return;
    }
    
    NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:text];
    [attributedString addAttribute:NSFontAttributeName value:textView.font range:NSMakeRange(0, [text length])];

    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    [paragraphStyle setLineSpacing:lineSpacing];
    [paragraphStyle setAlignment:textView.textAlignment];
    [attributedString addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, [text length])];
    [attributedString addAttribute:NSBaselineOffsetAttributeName value:@(0) range:NSMakeRange(0, text.length)];

    textView.attributedText = attributedString;
}

+ (CGRect)boundingRectWithSize:(CGSize)size
                          text:(NSString *)text
                          font:(UIFont *)font
                     lineSpace:(CGFloat)lineSpace
                 lineBreakMode:(NSLineBreakMode)lineBreakMode
                 textAlignment:(NSTextAlignment)textAlignment
                       options:(NSStringDrawingOptions)options
                       context:(nullable NSStringDrawingContext *)context {
    if (nil == text || 0 == [text length]
        || nil == font) {
        return CGRectZero;
    }
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    [paragraphStyle setLineSpacing:lineSpace];
    [paragraphStyle setLineBreakMode:lineBreakMode];
    [paragraphStyle setAlignment:textAlignment];

    NSDictionary *attributes = @{ NSFontAttributeName : font,
                                  NSParagraphStyleAttributeName : paragraphStyle,
                                  NSBaselineOffsetAttributeName : @(0)
                                  };
    return [text boundingRectWithSize:size options:options attributes:attributes context:context];
}


/// 带有行间距求高度 假如是行间距是5
+ (CGRect)boundsWithFont:(UIFont *)font
               needWidth:(CGFloat)needWidth lineSpacing:(CGFloat )lineSpacing
                withAttr:(NSMutableAttributedString *)attributeString;
{
    NSMutableAttributedString *newAttr = [attributeString mutableCopy];
    // 样式
    NSMutableParagraphStyle *style = [[NSMutableParagraphStyle alloc] init];
    style.lineSpacing = lineSpacing; // 行间距
    style.lineBreakMode = NSLineBreakByWordWrapping;
   // 样式
    [newAttr addAttribute:NSParagraphStyleAttributeName value:style range:NSMakeRange(0, attributeString.length)];
   // 文字大小
    [newAttr addAttribute:NSFontAttributeName value:font range:NSMakeRange(0, attributeString.length)];
    
    NSStringDrawingOptions options = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading;
    CGRect rect = [newAttr boundingRectWithSize:CGSizeMake(needWidth, CGFLOAT_MAX) options:options context:nil];
    return rect;
}


/// 带有行间距求高度 假如是行间距是5
+ (CGRect)boundsWithFont:(UIFont *)font
               needWidth:(CGFloat)needWidth
             lineSpacing:(CGFloat )lineSpacing
             withContent:(NSString *)content;
{
    NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithString:content];
    // 样式
    NSMutableParagraphStyle *style = [[NSMutableParagraphStyle alloc] init];
    style.lineSpacing = lineSpacing; // 行间距
    style.lineBreakMode = NSLineBreakByWordWrapping;
   // 样式
    [attributeString addAttribute:NSParagraphStyleAttributeName value:style range:NSMakeRange(0, attributeString.length)];
   // 文字大小
    [attributeString addAttribute:NSFontAttributeName value:font range:NSMakeRange(0, attributeString.length)];
    
    NSStringDrawingOptions options = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading;
    CGRect rect = [attributeString boundingRectWithSize:CGSizeMake(needWidth, CGFLOAT_MAX) options:options context:nil];
    
    return rect;
    
}


+ (CGFloat)fit_fontSize:(CGFloat)size
{
    if ([UIScreen mainScreen].bounds.size.width <= 375){
          return size;//加粗
      }else{
          return size +1;//加粗
      }
}


+ (NSMutableAttributedString *)textAttributedString:(NSString *)title
                                               font:(UIFont *)font
                                          textColor:(UIColor *)color
                                          alignment:(NSTextAlignment)alignment
                                          lineSpace:(CGFloat)lineSpace

{
    NSString *aTitle = @"";
    if (title == nil || ![title isKindOfClass:[NSString class]]) {
        
    }else{
        aTitle = title;
    }

    
    NSMutableParagraphStyle *ps = [[NSParagraphStyle defaultParagraphStyle] mutableCopy];
   // [ps setLineBreakMode:NSLineBreakByTruncatingTail];
    [ps setAlignment:alignment];
    
    [ps setLineSpacing:lineSpace];
    
    NSDictionary *attrDict1 = @{NSFontAttributeName: font,NSForegroundColorAttributeName:color,NSParagraphStyleAttributeName:ps,
                                NSUnderlineStyleAttributeName:[NSNumber numberWithInteger:NSUnderlineStyleNone]};
    
    NSMutableAttributedString *content = [[NSMutableAttributedString alloc] initWithString:aTitle
                                                                                attributes:attrDict1];
    return content;
}

+ (NSMutableAttributedString *)textAttributedString:(NSString *)text
                                               font:(UIFont *)font
                                          textColor:(UIColor *)textColor
                                            keyword:(NSString*)keyword
                                       keywordColor:(UIColor *)keywordColor
{
    NSString *aText = @"";
    if (text != nil && [text isKindOfClass:[NSString class]]) {
        aText = text;
    }
    if (textColor == nil) {
        textColor = [UIColor blackColor];
    }
   
    NSDictionary *attrDict1 = @{NSFontAttributeName: font,NSForegroundColorAttributeName:textColor};
    NSMutableAttributedString *content = [[NSMutableAttributedString alloc] initWithString:aText
                                                                                attributes:attrDict1];
    //关键字标红
    if (keyword != nil && [keyword isKindOfClass:[NSString class]] && keyword.length > 0) {
        if (keywordColor == nil) {
            keywordColor = [UIColor redColor];
        }
        NSRange range = [aText rangeOfString:keyword];
        [content addAttribute:NSForegroundColorAttributeName value:keywordColor range:range];
    }
    return content;
}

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
                                              scale:(BOOL)scale
{
    NSString *aTitle = @"";
    if (title == nil || ![title isKindOfClass:[NSString class]]) {
        
    }else{
        aTitle = title;
    }

    if (color == nil) {
        color = [UIColor blackColor];
    }
    
    NSRange range = NSMakeRange(0, aTitle.length);
    
    NSMutableAttributedString *contentAs = [[NSMutableAttributedString alloc] initWithString:aTitle];
    
    if (font) {
        [contentAs addAttribute:NSFontAttributeName value:font range:range];
    }
    
    if (color) {
        [contentAs addAttribute:NSForegroundColorAttributeName value:color range:range];
    }
    return contentAs;
}


+ (void)drawLineOfDashByCAShapeLayer:(UIView *)lineView
                          lineLength:(CGFloat)lineLength
                         lineSpacing:(CGFloat)lineSpacing
                           lineColor:(UIColor *)lineColor
                       lineDirection:(BOOL)isHorizonal {
    
    CAShapeLayer *shapeLayer = [CAShapeLayer layer];
    
    [shapeLayer setBounds:lineView.bounds];
    
    if (isHorizonal) {
        
        [shapeLayer setPosition:CGPointMake(CGRectGetWidth(lineView.frame) / 2, CGRectGetHeight(lineView.frame))];
        
    } else{
        [shapeLayer setPosition:CGPointMake(CGRectGetWidth(lineView.frame) / 2, CGRectGetHeight(lineView.frame)/2)];
    }
    
    [shapeLayer setFillColor:[UIColor clearColor].CGColor];
    //  设置虚线颜色为blackColor
    [shapeLayer setStrokeColor:lineColor.CGColor];
    //  设置虚线宽度
    if (isHorizonal) {
        [shapeLayer setLineWidth:CGRectGetHeight(lineView.frame)];
    } else {
        
        [shapeLayer setLineWidth:CGRectGetWidth(lineView.frame)];
    }
    [shapeLayer setLineJoin:kCALineJoinRound];
    //  设置线宽，线间距
    [shapeLayer setLineDashPattern:[NSArray arrayWithObjects:[NSNumber numberWithInt:lineLength], [NSNumber numberWithInt:lineSpacing], nil]];
    //  设置路径
    CGMutablePathRef path = CGPathCreateMutable();
    CGPathMoveToPoint(path, NULL, 0, 0);
    
    if (isHorizonal) {
        CGPathAddLineToPoint(path, NULL,CGRectGetWidth(lineView.frame), 0);
    } else {
        CGPathAddLineToPoint(path, NULL, 0, CGRectGetHeight(lineView.frame));
    }
    
    [shapeLayer setPath:path];
    CGPathRelease(path);
    //  把绘制好的虚线添加上来
    [lineView.layer addSublayer:shapeLayer];
}

@end
