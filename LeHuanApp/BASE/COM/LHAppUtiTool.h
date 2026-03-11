//
//  LHAppUtiTool.h
//  LeHuanApp
//
//  Created by twksky on 2024/12/21.
//

#import <Foundation/Foundation.h>
#import <YYText.h>

@interface LHAppUtiTool : NSObject

+ (id)lh_db_JsonDataToObjectFunc:(NSData *)jsonD;
+ (id)lh_db_JsonStringToObjectFunc:(NSString *)jsonStr;

+ (NSTimeInterval)timeStampWithBirday:(NSString *)birday;
+ (NSString *)birdayWithTimeStamp:(CGFloat)timeStamp;
+ (int)ageWithTimeStamp:(CGFloat)timeStamp;

+ (int)ageWithBirday:(NSString *)birday;

+ (NSString *)miFuncTimeAndTimeToIntervString:(NSString *)timeString;//

+ (NSString *)miFuncTimeAndTimeToIntervStringss:(NSString *)timeString;

+ (NSString *)miFuncTimeAndTimeToIntervStringWithoutHour:(NSString *)timeString;

+ (NSString *)miFuncTimeAndTimeToIntervStringChinese:(NSString *)timeString;//

+ (NSString *)timeAssiWithTimeIntervalToStringChineseFunc:(NSString *)timeString;//

+ (UIImage *)miimageCompress:(UIImage *)image;

+ (NSString *)nowDateString;//现在时间

+ (BOOL)tongyitianTime1:(NSString *)time1 time2:(NSString *)time2;//同一天吗？

+ (NSDate *)dateFromString:(NSString *)dateStr;

// 软件版本
+ (int)applicationOfVersion;

// 软件版本
+ (NSString *)applicationOfVersionString;

+ (CGFloat)lh_db_GetLabelHeightToText:(NSString *)text width:(CGFloat)width font: (CGFloat)font;
+ (CGFloat)lh_db_GetWidthToText:(NSString *)text height:(CGFloat)height font:(CGFloat)font;

+ (NSString *)timeOfReceviceMessageWithDate:(NSString *)date;

+ (NSString *)miMsgTimeFunc:(long long) time;
+ (NSString *)miDateToTimeForGushiFunc:(NSString *) createTimeString;

+ (BOOL)showMiChatTimeToNowTimeFunc:(long long)now last:(long long)last;

+ (YYTextSimpleEmoticonParser *)emojiParserFunc;

+ (NSString *)getNowTimeTimestamp;

+ (UIImage *)miFuncOnylineWithToImgWithStatus:(NSString *)status;
+ (UIColor *)lh_db_onlineMiColor:(NSString *)status;

+ (long long)miCurrenTimeToStringFunc;

+ (NSString *)miChinaToDateFunc:(int)time;

+ (CGSize)miFuncToSizeFontWi:(UIFont *)font Str:(NSString *)str withMaxWidth:(CGFloat)maxWidth;

+ (void)playOutside;

+ (NSString *)getDeviceStringFunc;
+ (NSString *)getIDFAWithMacFunc;

@end

