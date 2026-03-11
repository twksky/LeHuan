//
//  NSString+Localizable.h
//  MWAssets
//
//  Created by alfie on 2020/12/2.
//
//  字符串国际化

#import <Foundation/Foundation.h>

@interface NSString (Localizable)

/// 获取当前语言的国际化字符串
- (NSString *)localizable;

/// 获取指定某个语言的国际化字符串
- (NSString *)localizableForLanguage:(NSString *)language;

/// 获取所有支持语言的的国际化字符串
- (NSArray *)localizableStrings;

/// 判断字符串是否相同
- (BOOL)mw_isEqualToString:(NSString *)string;

/// 判断字符串是否包含另一个字符串
- (BOOL)mw_containsString:(NSString *)string;

/// 字符串替换
- (NSString *)mw_stringByReplacingOccurrencesOfString:(NSString *)target withString:(NSString *)replacement;

/// 字符串查找
- (NSRange)mw_rangeOfString:(NSString *)searchString;

@end



