//
//  UILabel+MWExtension.m
//  MWUIKit
//
//  Created by apple on 2022/1/12.
//

#import "UILabel+MWExtension.h"

@implementation UILabel (MWExtension)

/// 计算size
- (CGSize)sizeForBoundingSize:(CGSize)size {
    if (self.text.length) {
        return [self.text boundingRectWithSize:size
                                                 options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading
                                              attributes:@{NSFontAttributeName : self.font}
                                                 context:nil].size;
    } else if (self.attributedText.length) {
        return [self.attributedText boundingRectWithSize:size options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading context:nil].size;
    }
    return CGSizeZero;
}

- (void)attributeWithSubString:(NSString *)subString font:(UIFont *)font color:(UIColor *)color {
    
    if (!subString.length) return;
    NSMutableAttributedString *attributedStr;
    NSRange range;
    if (self.attributedText.length) {
        attributedStr = [[NSMutableAttributedString alloc] initWithAttributedString:self.attributedText];
        range = [attributedStr.string rangeOfString:subString];
    } else if (self.text.length) {
        attributedStr = [[NSMutableAttributedString alloc] initWithString:self.text];
        range = [[attributedStr string] rangeOfString:subString];
    } else {
        attributedStr = [[NSMutableAttributedString alloc] initWithString:subString];
        range = [[attributedStr string] rangeOfString:subString];
    }
    if (color) [attributedStr addAttribute:NSForegroundColorAttributeName value:color range:range];
    if (font) [attributedStr addAttribute:NSFontAttributeName value:font range:range];
    self.attributedText = attributedStr;
}

- (instancetype)makeText:(NSString *)text {
    self.text = text;
    return self;
}

- (instancetype)makeAttributedText:(NSAttributedString *)attributedText {
    self.attributedText = attributedText;
    return self;
}

- (instancetype)makeTextColor:(UIColor *)color {
    self.textColor = color;
    return self;
}

- (instancetype)makeBackgroundColor:(UIColor *)color {
    self.layer.backgroundColor = color.CGColor;
    return self;
}

- (instancetype)makeFont:(UIFont *)font {
    self.font = font;
    return self;
}

- (instancetype)makeAlignment:(NSTextAlignment)alignment {
    self.textAlignment = alignment;
    return self;
}

- (instancetype)makeNumberOfLines:(NSInteger)lines {
    self.numberOfLines = lines;
    return self;
}

- (instancetype)makeLineBreakMode:(NSLineBreakMode)lineBreakMode {
    self.lineBreakMode = lineBreakMode;
    return self;
}

@end
