//
//  NSAttributedString+Extension.m
//  GCReport
//
//  Created by pst on 2022/2/21.
//

#import "NSAttributedString+Extension.h"

@implementation NSAttributedString (Extension)


/**
* 字符串中前后两段 字体/颜色不一样 例如：10.00元
*/
+(NSAttributedString *)gc_attributedString1:(NSString *)string1 color1:(UIColor *)color1 font1:(UIFont *)font1 string2:(NSString *)string2 color2:(UIColor *)color2 font2:(UIFont *)font2{
    string1 = string1.length ? string1 : @"";
    string2 = string2.length ? string2 : @"";
    // string1
    NSAttributedString *attrString1 = [[NSAttributedString alloc] initWithString:string1 attributes:@{NSFontAttributeName: font1, NSForegroundColorAttributeName: color1}];
    // string2
    NSAttributedString *attrString2 = [[NSAttributedString alloc] initWithString:string2 attributes:@{NSFontAttributeName: font2, NSForegroundColorAttributeName: color2}];
    // 拼接
    NSMutableAttributedString *attr = [[NSMutableAttributedString alloc] initWithAttributedString:attrString1];
    [attr appendAttributedString:attrString2];
    return attr;
}
@end
