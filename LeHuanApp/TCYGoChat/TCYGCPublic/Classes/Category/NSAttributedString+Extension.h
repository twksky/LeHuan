//
//  NSAttributedString+Extension.h
//  GCReport
//
//  Created by pst on 2022/2/21.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSAttributedString (Extension)

/**
* 字符串中前后两段 字体/颜色不一样 例如：10.00元
*/
+(NSAttributedString *)gc_attributedString1:(NSString *)string1 color1:(UIColor *)color1 font1:(UIFont *)font1 string2:(NSString *)string2 color2:(UIColor *)color2 font2:(UIFont *)font2;
@end

NS_ASSUME_NONNULL_END
