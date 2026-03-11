//
//  NSString+Extension.h
//  GCIM-GCIM
//
//  Created by HuanZheng on 2022/1/18.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSString (Extension)
/// 获取中文首字母
- (NSString *)gc_getFirstLetter;
/// url 编码
+ (NSString *)gc_URLEncodedString:(NSString *)str;
///  url解码
+ (NSString *)gc_URLDecodedString:(NSString *)str;
/// 手机号是否有效
+(BOOL)gc_checkPhoneValid:(NSString *)phone;

// 获取随机数(from - to，例如：0 - 9，包含to（9）)
+(int)gc_getRandomNumber:(int)from to:(int)to;
/// 计算size
- (CGSize)sizeThatFits:(CGSize)size font:(UIFont *)font lineBreakMode:(NSLineBreakMode)lineBreakMode;

/// 获取阿里云图片的压缩图片地址
/// @param quality 质量系数 0-100 之间，否则之间返回原地址
- (NSString *)gc_imageUrlWithQuality:(int)quality;

#pragma mark- 输入限制
/// 计算包含表情的字符串 【表情长度1】
/// @param string 字符串
+ (NSInteger)getStringLengthWithString:(NSString *)string;

//截取字符前多少位，处理emoji表情问题，正常表情至少2位，把表情转为1位，看起来显示的就是
////🐒🐒🐒🐒 + 截取3 = 🐒🐒🐒
+ (NSString *)subStringWithEmoji:(NSString *)emojiString
                    limitLength:(NSInteger)limitLength;


/**
 判断数据库 like的时候包含escape

 @param keyWord like的内容
 @return 新keyword
 */
+ (NSString *)checkDataBaseHaveEscapeWithString:(NSString *)keyWord;

#pragma mark- 数字显示
/// 四色五入保留一位小时 1500 ->1.5k
/// @param num 数量
+ (NSString *)getNumWithNum:(int64_t)num;

//动态点赞、评论、转发数据转换
+ (NSString *)gc_momentCountStrWithCount:(NSUInteger)count;
/// 价格显示
/// @param price 服务端返回的价格 （单位分）
+ (NSString *)gc_moneyStringWithPrice:(int32_t)price;

/// 积分显示
/// @param point 服务端返回的价格 最多保留两位
+ (NSString *)gc_pointStringWithPoint:(int64_t)point;

/// 格式化银行卡号，4位分割显示（xxxx xxxx xxxx xxxx）
/// @param bankcardNum 银行卡号
/// @param desensitization 是否进行脱敏（19位保留最后3位，16位保留最后4位）
+ (NSString *)gc_formatBankCardNum:(NSString *)bankcardNum desensitization:(BOOL)desensitization;

#pragma mark - 获取内部版本号
// 获取内部版本号
+(NSString *)gc_innerVersion;

// 去掉末尾的 字符（省，市）
+(NSString *)gc_subStringWithFullString:(NSString *)fullString LastString:(NSString *)lastString;

// 判断是否为json字符串
+ (BOOL)isJsonString:(NSString *)jsonString;

// 获取显示的职业
-(NSString *)gc_getShowProfession;

- (NSString *)md5;

+ (NSString *)gc_64moneyStringWithPrice:(int64_t)price;

+ (NSString *)cleanSpecialTextWithString:(NSString *)string;


+ (NSString *)getDistanceString:(CGFloat)distance;


/// 将字符串转成json字符串
/// - Parameter str: str description
+ (NSString *)stringToJsonStrWithStr:(NSString *)str;


+ (NSDictionary *)getUrlParamesWithNoHttp:(NSString *)parametersString;

+ (NSString *)floatToString:(float)number;

+ (BOOL)isHasChineseChar:(NSString *)string;


- (NSString *)replaceAvatar;

@end

NS_ASSUME_NONNULL_END
