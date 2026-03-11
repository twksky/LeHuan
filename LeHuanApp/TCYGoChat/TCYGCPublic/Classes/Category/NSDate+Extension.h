//
//  NSDate+Extension.h
//  GCPublic
//
//  Created by alfie on 2022/1/19.
//
//  日期分类

#import <Foundation/Foundation.h>

#pragma mark -- 时间显示方式
typedef NS_ENUM(NSUInteger, GCDateFormat) {
    GCDateFormatYMDHM,          ///< 2022-07-02 00:00
    GCDateFormatWeakDay,        ///< 周几
    GCDateFormatXingqiDay,      ///< 星期几
    GCDateFormatAccuracyLow,    ///< 低级精度 距离当前时间，今天，一周内，更早
    GCDateFormatAccuracyMiddle, ///< 中级精度 距离当前时间，今天，昨天，2019-02-11
    GCDateFormatAccuracyHigh,   ///< 高级精度 距离当前时间，刚刚，5分钟前，1小时前，今天，昨天，2019-01-22
    GCDateFormatMomentList,     ///< 动态列表的展示规则
    GCDateFormatMomentDetail,   ///< 动态详情的展示规则
    GCDateFormatPersonalMoment, ///< 个人动态日期
    GCDateFormatConversation,   ///< 聊天列表
    GCDateFormatChat,           ///<聊天界面
};


@interface NSDate (Extension)

/// 获取当前毫秒时间戳 13位
+ (int64_t)timeInterval;

/// NSDate日期转字符串
- (NSString *)stringWithDateFormat:(NSString *)dateFormat;

/// 时间戳转日期字符串
+ (NSString *)stringFromTimeInterval:(int64_t)timeInterval formatString:(NSString *)formatString;

/// 获取转化的时间格式
+ (NSString *)stringFromTimeInterval:(int64_t)timeInterval dateFormat:(GCDateFormat)dateFormat;

/// 时间戳(毫秒)转日期字符串yyyy-MM-dd
+(NSString *)stringYMDFromTimeInterval:(int64_t)timeInterval;

/// 时间戳(毫秒)转日期字符串yyyy/MM/dd HH:mm:ss
+(NSString *)stringYMDHMSFromTimeInterval:(int64_t)timeInterval;

/// 时间戳(毫秒)转日期字符串yy/MM/dd HH:mm:ss
+(NSString *)stringYYMDHMSFromTimeInterval:(int64_t)timeInterval;

/// 时间戳(毫秒)转日期字符串MM-dd HH:mm
+(NSString *)stringMDHMFromTimeInterval:(int64_t)timeInterval;

/// 当前时间戳是否为今天
+ (BOOL)isToday:(int64_t)timeInterval;

/// 是否是今年
+ (BOOL)isThisYear:(int64_t)timeInterval;

/// 通过时间戳计算年龄
/// @param timestap 时间戳（毫秒级）
+ (NSString *)getAgeWithTimeStap:(long long)timestap;

/// 时间戳转字符串
/// @param timestamp 时间戳
/// @param formate 格式 yyyy-MM-dd HH:mm:ss
+ (NSString *)timeWithTimestamp:(long long)timestamp formate:(NSString *)formate;

/// 时间戳转字符串
/// @param timestamp 时间戳
/// @reture MM-dd HH:mm
+ (NSString *)timeYDWithTimestamp:(long long)timestamp;

/// 时间戳转字符串
/// @param timestamp 时间戳
/// @reture mm:ss (例如：72:40)
+ (NSString *)timeMSWithTimestamp:(long long)timestamp;

/// 获取生日选择的最大日期
+(NSDate *)gc_getMaxDate;

/// 获取生日选择的最小日期
+(NSDate *)gc_getMinDate;

/// 获取时间戳对应日期的0点时间戳
+ (int64_t)zeroHourTimestampFromTime:(int64_t)timestamp;

/// 字符串转时间戳
/// - Parameter timeString: timeString description
+ (int64_t)dateStringToTimeStamp:(NSString *)timeString;

@end

