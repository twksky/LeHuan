//
//  NSDate+Extension.m
//  GCPublic
//
//  Created by alfie on 2022/1/19.
//

#import "NSDate+Extension.h"
#import "GCPublic.h"

@implementation NSDate (Extension)


#pragma mark -- 获取毫秒时间戳
+ (int64_t)timeInterval {
    NSString *result = [NSString stringWithFormat:@"%.0f",NSDate.date.timeIntervalSince1970 * 1000];
    
    return [result longLongValue];
}


#pragma mark -- 日期转字符串
- (NSString *)stringWithDateFormat:(NSString *)dateFormat {

    NSDateFormatter *dateformatter = [[NSDateFormatter alloc] init];
    dateformatter.timeZone =  [[NSTimeZone alloc] initWithName:@"Asia/Shanghai"];
    dateformatter.dateFormat = dateFormat;
    if ([dateFormat containsString:@"EEEE"]) {
        dateformatter.weekdaySymbols = @[@"周日", @"周一", @"周二", @"周三", @"周四", @"周五", @"周六"];
    }
    return [dateformatter stringFromDate:self];
}


/// 时间戳转日期字符串
+ (NSString *)stringFromTimeInterval:(int64_t)timeInterval formatString:(NSString *)formatString {
    int64_t time = timeInterval > 9999999999 ? timeInterval/1000.0 : timeInterval;
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:time];
    return [date stringWithDateFormat:formatString];
}

/// 时间戳(毫秒)转日期字符串yyyy-MM-dd
+(NSString *)stringYMDFromTimeInterval:(int64_t)timeInterval{
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:timeInterval/1000];
    NSDateFormatter *formatter = [[NSDateFormatter alloc]init];
    [formatter setDateFormat:@"yyyy-MM-dd"];
    [formatter setTimeZone:[NSTimeZone timeZoneWithName:@"Asia/Beijing"]];
    NSString* dateString = [formatter stringFromDate:date];
    return dateString;
}

/// 时间戳(毫秒)转日期字符串yyyy/MM/dd HH:mm:ss
+(NSString *)stringYMDHMSFromTimeInterval:(int64_t)timeInterval{
    int64_t time = timeInterval > 9999999999 ? timeInterval/1000.0 : timeInterval;
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:time];
    NSDateFormatter *formatter = [[NSDateFormatter alloc]init];
    [formatter setDateFormat:@"yyyy/MM/dd HH:mm:ss"];
    [formatter setTimeZone:[NSTimeZone timeZoneWithName:@"Asia/Beijing"]];
    NSString* dateString = [formatter stringFromDate:date];
    return dateString;
}

/// 时间戳(毫秒)转日期字符串yy/MM/dd HH:mm:ss
+(NSString *)stringYYMDHMSFromTimeInterval:(int64_t)timeInterval{
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:timeInterval/1000];
    NSDateFormatter *formatter = [[NSDateFormatter alloc]init];
    [formatter setDateFormat:@"yy/MM/dd HH:mm:ss"];
    [formatter setTimeZone:[NSTimeZone timeZoneWithName:@"Asia/Beijing"]];
    NSString* dateString = [formatter stringFromDate:date];
    return dateString;
}

/// 时间戳(毫秒)转日期字符串MM-dd HH:mm
+(NSString *)stringMDHMFromTimeInterval:(int64_t)timeInterval{
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:timeInterval/1000];
    NSDateFormatter *formatter = [[NSDateFormatter alloc]init];
    [formatter setDateFormat:@"MM-dd HH:mm"];
    [formatter setTimeZone:[NSTimeZone timeZoneWithName:@"Asia/Beijing"]];
    NSString* dateString = [formatter stringFromDate:date];
    return dateString;
}


#pragma mark -- 获取转化的时间格式
+ (NSString *)stringFromTimeInterval:(int64_t)timeInterval dateFormat:(GCDateFormat)dateFormat {
    
    int64_t time = timeInterval > 9999999999 ? timeInterval/1000.0 : timeInterval;
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:time];
    NSDateFormatter *dateformatter = [[NSDateFormatter alloc] init];

    NSCalendar *calendar = NSCalendar.currentCalendar;
    int unit = NSCalendarUnitDay | NSCalendarUnitMonth | NSCalendarUnitYear;
    NSDateComponents *currentComponents = [calendar components:unit fromDate:[NSDate date]];
    NSDateComponents *dateComponents = [calendar components:unit fromDate:date];
    NSDateComponents *components =  [calendar components:NSCalendarUnitYear|NSCalendarUnitMonth|NSCalendarUnitDay|NSCalendarUnitWeekday fromDate:date];
    NSTimeInterval todayTime = [[calendar dateFromComponents:currentComponents] timeIntervalSince1970];
    
    switch (dateFormat) {
        case GCDateFormatYMDHM: {
            dateformatter.timeZone =  [[NSTimeZone alloc] initWithName:@"Asia/Shanghai"];
            dateformatter.dateFormat = @"yyyy/MM/dd HH:mm";
            return [dateformatter stringFromDate:date];
        }
            
        case GCDateFormatWeakDay: {
            dateformatter.timeZone =  [[NSTimeZone alloc] initWithName:@"Asia/Shanghai"];
            dateformatter.weekdaySymbols = @[@"周日", @"周一", @"周二", @"周三", @"周四", @"周五", @"周六"];
            dateformatter.dateFormat = @"EEEE";
            return [dateformatter stringFromDate:date];
        }
            
        case GCDateFormatXingqiDay: {
            NSArray *weekdays = @[[NSNull null], @"星期日", @"星期一", @"星期二", @"星期三", @"星期四", @"星期五", @"星期六"];
            NSCalendar *calendar = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian];
            calendar.timeZone = [[NSTimeZone alloc] initWithName:@"Asia/Shanghai"];
            NSDateComponents *components = [calendar components:NSCalendarUnitWeekday fromDate:date];
            return weekdays[components.weekday];
        }
            
        case GCDateFormatAccuracyLow: {
            if (currentComponents.year == dateComponents.year && currentComponents.month == dateComponents.month && currentComponents.day == dateComponents.day) {
                return @"今天";
            }
            else if((currentComponents.day-dateComponents.day) < 7) {
                NSTimeInterval distance = ServerTimestamp/1000 - time;
                if (distance < 3600 *24 * 7) {
                    return @"一周内";
                }
            }
            return @"更早";
        }
            
        case GCDateFormatAccuracyMiddle: {
            NSTimeInterval distance = todayTime - time;
            if (currentComponents.year == dateComponents.year) {
                if (currentComponents.month == dateComponents.month) {
                    if (currentComponents.day == dateComponents.day) {
                        dateformatter.dateFormat = @"HH:mm";
                        return [dateformatter stringFromDate:date];
                    } else if (distance <= 60 * 60 * 24) {
                        dateformatter.dateFormat = @"HH:mm";
                        return [NSString stringWithFormat:@"昨天 %@", [dateformatter stringFromDate:date]];
                    } else if (distance <= 60 * 60 * 24 * 6) {
                        dateformatter.dateFormat = @"HH:mm";
                        NSArray *weekdays = @[[NSNull null], @"星期日", @"星期一", @"星期二", @"星期三", @"星期四", @"星期五", @"星期六"];
                        NSCalendar *calendar = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian];
                        calendar.timeZone = [[NSTimeZone alloc]initWithName:@"Asia/Shanghai"];
                        NSDateComponents *components = [calendar components:NSCalendarUnitWeekday fromDate:date];
                        return [NSString stringWithFormat:@"%@ %@", weekdays[components.weekday], [dateformatter stringFromDate:date]];
                    }
                }
                dateformatter.dateFormat = @"MM月dd日 HH:mm";
                return [dateformatter stringFromDate:date];
            }
            dateformatter.dateFormat = @"yyyy年MM月dd日";
            return [dateformatter stringFromDate:date];
        }
        
        case GCDateFormatAccuracyHigh: {
            
            NSTimeInterval distance = ServerTimestamp/1000 - time;
            if (distance <= 60) {
                return @"刚刚";
            } else if (distance < 3600) {
                return [NSString stringWithFormat:@"%d分钟前", (int)(distance/60)];
            } else if (distance < 3600 * 24) {
                return [NSString stringWithFormat:@"%d小时前", (int)(distance/3600)];
            } else if (currentComponents.year == dateComponents.year && currentComponents.month == dateComponents.month && (currentComponents.day - dateComponents.day == 1)) {
                return @"昨天";
            }
            dateformatter.dateFormat = @"yyyy-MM-dd";
            return [dateformatter stringFromDate:date];
        }

        case GCDateFormatMomentList: {
            NSTimeInterval distance = ServerTimestamp/1000 - time;
            if (distance <= 3600) {
                return @"刚刚";
            } else if (distance < 3600 * 24) {
                return [NSString stringWithFormat:@"%d小时前", (int)(distance/3600)];
            } else if (distance >= 3600 * 24 && distance < 3600 * 48) {
                dateformatter.dateFormat = @"HH:mm";
                NSString *hm =[dateformatter stringFromDate:date];
                return [NSString stringWithFormat:@"昨天 %@", hm];;
            } else if (distance < 3600 * 96) {
                return [NSString stringWithFormat:@"%d天前", (int)(distance/(3600 * 24.f))];
            } else if (currentComponents.year == dateComponents.year) {
                dateformatter.dateFormat = @"MM-dd";
                return [dateformatter stringFromDate:date];
            }
            dateformatter.dateFormat = @"yyyy-MM-dd";
            return [dateformatter stringFromDate:date];
        }
            
        case GCDateFormatMomentDetail: {
            NSTimeInterval distance = ServerTimestamp/1000 - time;
            if (distance <= 60) {
                return @"刚刚";
            } else if (currentComponents.year == dateComponents.year && currentComponents.month == dateComponents.month && currentComponents.day == dateComponents.day) {
                dateformatter.dateFormat = @"今天HH:mm";
                return [dateformatter stringFromDate:date];
            } else if (currentComponents.year == dateComponents.year) {
                dateformatter.dateFormat = @"MM-dd HH:mm";
                return [dateformatter stringFromDate:date];
            }
            dateformatter.dateFormat = @"yyyy-MM-dd HH:mm";
            return [dateformatter stringFromDate:date];
        }
            
        case GCDateFormatPersonalMoment: {
            if (currentComponents.year == dateComponents.year && currentComponents.month == dateComponents.month && currentComponents.day == dateComponents.day) {
                return @"今天";
            }
            dateformatter.dateFormat = @"MM/dd";
            return [dateformatter stringFromDate:date];
        }
        case GCDateFormatConversation: {
            NSTimeInterval distance = todayTime - time;
            if (currentComponents.month == dateComponents.month) {
                if (currentComponents.day == dateComponents.day) {
                    dateformatter.dateFormat = @"HH:mm";
                    return [dateformatter stringFromDate:date];
                } else if (distance <= 60 * 60 * 24) {
                    return @"昨天";
                } else if (distance <= 60 * 60 * 24 * 6) {
                    NSArray *weekdays = @[[NSNull null], @"星期日", @"星期一", @"星期二", @"星期三", @"星期四", @"星期五", @"星期六"];
                    NSCalendar *calendar = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian];
                    calendar.timeZone = [[NSTimeZone alloc]initWithName:@"Asia/Shanghai"];
                    NSDateComponents *components = [calendar components:NSCalendarUnitWeekday fromDate:date];
                    return [NSString stringWithFormat:@"%@", weekdays[components.weekday]];
                }
            }
            dateformatter.dateFormat = @"yyyy/MM/dd";
            return [dateformatter stringFromDate:date];
        }
            break;
        case GCDateFormatChat: {
            NSTimeInterval distance = todayTime - time;
            if (currentComponents.day == dateComponents.day) {
                dateformatter.dateFormat = @"HH:mm";
                return [dateformatter stringFromDate:date];
            } else if (distance <= 60 * 60 * 24) {
                dateformatter.dateFormat = @"HH:mm";
                return [NSString stringWithFormat:@"昨天 %@",[dateformatter stringFromDate:date]];
            } else {
                if (currentComponents.year == dateComponents.year) {
                    dateformatter.dateFormat = @"MM月dd日 HH:mm";
                } else {
                    dateformatter.dateFormat = @"yyyy-MM-dd";
                }
                return [dateformatter stringFromDate:date];
            }
        }
            
        default: {
            if (currentComponents.year != dateComponents.year) {
                dateformatter.dateFormat = @"yyyy-MM-dd";
            } else {
                if (currentComponents.day==dateComponents.day) {
                    dateformatter.AMSymbol = @"上午";
                    dateformatter.PMSymbol = @"下午";
                    dateformatter.dateFormat = @"aaa hh:mm";
                    
                } else if((currentComponents.day-dateComponents.day)==1) {
                    dateformatter.AMSymbol = @"上午";
                    dateformatter.PMSymbol = @"下午";
                    dateformatter.dateFormat = @"昨天 aaahh:mm";
                    
                } else {
                    if ((currentComponents.day-dateComponents.day) <=7) {
                        
                        dateformatter.AMSymbol = @"上午";
                        dateformatter.PMSymbol = @"下午";
                        
                        switch (components.weekday) {
                            case 1:
                                dateformatter.dateFormat = @"星期日 aaahh:mm";
                                break;
                            case 2:
                                dateformatter.dateFormat = @"星期一 aaahh:mm";
                                break;
                            case 3:
                                dateformatter.dateFormat = @"星期二 aaahh:mm";
                                break;
                            case 4:
                                dateformatter.dateFormat = @"星期三 aaahh:mm";
                                break;
                            case 5:
                                dateformatter.dateFormat = @"星期四 aaahh:mm";
                                break;
                            case 6:
                                dateformatter.dateFormat = @"星期五 aaahh:mm";
                                break;
                            case 7:
                                dateformatter.dateFormat = @"星期六 aaahh:mm";
                                break;
                            default:
                                break;
                        }
                    }else {
                        dateformatter.dateFormat = @"MM-dd hh:mm";
                    }
                }
            }
            return [dateformatter stringFromDate:date];
        }
    }
}

/// 获取时间戳对应日期的0点时间戳
+ (int64_t)zeroHourTimestampFromTime:(int64_t)timestamp {
    int64_t time = timestamp > 9999999999 ? timestamp/1000.0 : timestamp;
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:time];
    NSCalendar *calendar = NSCalendar.currentCalendar;
    NSDateComponents *components = [calendar components:NSCalendarUnitYear|NSCalendarUnitMonth|NSCalendarUnitDay fromDate:date];
    NSDate *zeroDate = [calendar dateFromComponents:components];
    return zeroDate.timeIntervalSince1970 * 1000;
}


#pragma mark - 是否今天
+ (BOOL)isToday:(int64_t)timeInterval {
    if (!timeInterval) return NO;
    int64_t time = timeInterval > 9999999999 ? timeInterval/1000.0 : timeInterval;
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:time];
    NSCalendar *calendar = [ NSCalendar currentCalendar];
    int unit = NSCalendarUnitDay | NSCalendarUnitMonth |  NSCalendarUnitYear;
    NSDateComponents *currentComponents = [calendar components:unit fromDate:[NSDate date]];
    NSDateComponents *dateComponents = [calendar components:unit fromDate:date];
    return (currentComponents.year == dateComponents.year && currentComponents.day == dateComponents.day);
}


#pragma mark - 是否今年
+ (BOOL)isThisYear:(int64_t)timeInterval {
    int64_t time = timeInterval > 9999999999 ? timeInterval/1000.0 : timeInterval;
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:time];
    NSCalendar *calendar = [ NSCalendar currentCalendar];
    int unit = NSCalendarUnitDay | NSCalendarUnitMonth |  NSCalendarUnitYear;
    NSDateComponents *currentComponents = [calendar components:unit fromDate:[NSDate date]];
    NSDateComponents *dateComponents = [calendar components:unit fromDate:date];
    return currentComponents.year == dateComponents.year;
}


#pragma mark - 通过时间戳计算年龄

/// 通过时间戳计算年龄
/// @param timestap 时间戳（毫秒级）
+ (NSString *)getAgeWithTimeStap:(long long)timestap {
    NSDate *currentDate = [NSDate dateWithTimeIntervalSince1970:ServerTimestamp/1000];;
    NSDate *birthDate = [NSDate dateWithTimeIntervalSince1970:timestap / 1000];
    NSCalendar *calendar = NSCalendar.currentCalendar;
    int unit = NSCalendarUnitYear;
    NSDateComponents *currentComponents = [calendar components:unit fromDate:currentDate];
    NSDateComponents *birthComponents = [calendar components:unit fromDate:birthDate];
    NSInteger age = currentComponents.year - birthComponents.year;
    return [NSString stringWithFormat:@"%ld",age > 0 ? age : 0];
}

/// 时间戳转字符串
/// @param timestamp 时间戳
/// @param formate 格式 yyyy-MM-dd HH:mm:ss
+ (NSString *)timeWithTimestamp:(long long)timestamp formate:(NSString *)formate {
   
    NSDateFormatter * format = [[NSDateFormatter alloc] init];
    [format setDateFormat:formate];
    [format setTimeZone:[NSTimeZone localTimeZone]];
    
    NSDate * date = [NSDate dateWithTimeIntervalSince1970:timestamp];
    
    NSDateFormatter * toFormat = [[NSDateFormatter alloc] init];
    [toFormat setDateFormat:formate];
    [toFormat setTimeZone:[NSTimeZone localTimeZone]];
    NSString * dateStr = [toFormat stringFromDate:date];
    
    return dateStr;
}


/// 时间戳转字符串
/// @param timestamp 时间戳
/// @reture MM-dd HH:mm
+ (NSString *)timeYDWithTimestamp:(long long)timestamp{
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:timestamp/1000];
    NSDateFormatter *formatter = [[NSDateFormatter alloc]init];
    [formatter setDateFormat:@"MM-dd HH:mm"];
    [formatter setTimeZone:[NSTimeZone timeZoneWithName:@"Asia/Beijing"]];
    NSString* dateString = [formatter stringFromDate:date];
    return dateString;
}
/// 时间戳转字符串
/// @param timestamp 时间戳
/// @reture mm:ss (例如：72:40)
+ (NSString *)timeMSWithTimestamp:(long long)timestamp{
    int64_t distance = timestamp / 1000;
    NSString *result;
    // 分
    int64_t minutes = distance/60;
    NSString *mintueString = minutes < 10 ? [NSString stringWithFormat:@"0%lld",minutes] : [NSString stringWithFormat:@"%lld",minutes];
    // 秒
    int32_t seconds = distance%60;
    NSString *secondString = seconds < 10 ? [NSString stringWithFormat:@"0%d",seconds] : [NSString stringWithFormat:@"%d",seconds];
    result = [NSString stringWithFormat:@"%@:%@",mintueString,secondString];
    return result;
}

/// 获取生日选择的最大日期
+(NSDate *)gc_getMaxDate{
    NSDate *sinceDate = [NSDate dateWithTimeIntervalSince1970:ServerTimestamp/1000];
    NSCalendar *calendar = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian];
    NSCalendarUnit calendarUnit = NSCalendarUnitYear;
    NSDateComponents *dateComponents = [calendar components:calendarUnit fromDate:sinceDate];
    NSInteger year = [dateComponents year];
    NSString *maximumDateString = [NSString stringWithFormat:@"%zd-12-31", year-18];
    NSDateFormatter *birthdayDateFormatter = [[NSDateFormatter alloc] init];
    birthdayDateFormatter.dateFormat = @"yyyy-MM-dd";
    NSDate *maximumDate = [birthdayDateFormatter dateFromString:maximumDateString];
    
    return maximumDate;
}

/// 获取生日选择的最小日期
+(NSDate *)gc_getMinDate{
    NSDateFormatter *birthdayDateFormatter = [[NSDateFormatter alloc] init];
    birthdayDateFormatter.dateFormat = @"yyyy-MM-dd";
    NSDate *minimumDate = [birthdayDateFormatter dateFromString:@"1950-01-01"];
    return minimumDate;
}


/// 字符串转时间戳
/// - Parameter timeString: timeString description
+ (int64_t)dateStringToTimeStamp:(NSString *)timeString
{
    
    if (timeString.length<= 0) {
        return 0;
    }
    
    NSString *dateFordateStr = @"YYYY-MM-dd";
    if (timeString.length > 10) {
        dateFordateStr = @"YYYY-MM-dd HH:mm:ss";
    }
    
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];// 创建一个时间格式化对象
    [dateFormatter setDateFormat:dateFordateStr]; //设定时间的格式
    NSDate *tempDate = [dateFormatter dateFromString:timeString];//将字符串转换为时间对象
    
    int64_t time = (long)[tempDate timeIntervalSince1970]*1000;
    
    return time;

}

@end
