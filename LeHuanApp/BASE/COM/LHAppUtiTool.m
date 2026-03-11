//
//  LHAppUtiTool.m
//  LeHuanApp
//
//  Created by twksky on 2024/12/21.
//

#import "LHAppUtiTool.h"


@implementation LHAppUtiTool

+ (id)lh_db_JsonDataToObjectFunc:(NSData *)jsonD
{
    if ((jsonD == nil) || ([jsonD length] == 0)) {
        return nil;
    }
    
    NSError *error = nil;
    id      jsonObject = [NSJSONSerialization JSONObjectWithData:jsonD options:NSJSONReadingAllowFragments error:&error];
    
    if ((jsonObject != nil) && (error == nil)) {
        return jsonObject;
    } else {
        
        return nil;
    }
}

+ (id)lh_db_JsonStringToObjectFunc:(NSString *)jsonStr
{
    
    
    if (jsonStr == nil) {
        return nil;
    }
    
    NSData *jsonD = [jsonStr dataUsingEncoding:NSUTF8StringEncoding];
    
    id jsonObject = [LHAppUtiTool lh_db_JsonDataToObjectFunc:jsonD];
    
    if (jsonObject != nil) {
        return jsonObject;
    }
    
    return nil;
}

+ (UIImage *)scale:(UIImage *)image toSize:(CGSize)size
{
    UIGraphicsBeginImageContext(size);
    [image drawInRect:CGRectMake(0, 0, size.width, size.height)];
    UIImage *scaledImage = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return scaledImage;
}

+ (NSTimeInterval)timeStampWithBirday:(NSString *)birday{
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    NSLocale        *locale = [[NSLocale alloc] initWithLocaleIdentifier:@"en_US_POSIX"];
    
    [formatter setLocale:locale];
    
    [formatter setDateFormat:@"yyyy-MM-dd"];
    NSDate *date = [formatter dateFromString:birday];
    NSTimeInterval stamp = [date timeIntervalSince1970]*1000;
    return stamp;
}

+ (NSString *)birdayWithTimeStamp:(CGFloat)timeStamp{
    if (timeStamp == 0) {
        return nil;
    }
    // 格式化时间
    NSDateFormatter* formatter = [[NSDateFormatter alloc] init];
    formatter.timeZone = [NSTimeZone timeZoneWithName:@"shanghai"];
    [formatter setDateStyle:NSDateFormatterMediumStyle];
    [formatter setTimeStyle:NSDateFormatterShortStyle];
    [formatter setDateFormat:@"yyyy-MM-dd"];
    
    // 毫秒值转化为秒
    NSDate* date = [NSDate dateWithTimeIntervalSince1970:timeStamp/ 1000.0];
    NSString* dateString = [formatter stringFromDate:date];
    return dateString;
}

+(int)ageWithTimeStamp:(CGFloat)timeStamp{
    NSString *birth = [LHAppUtiTool birdayWithTimeStamp:timeStamp];
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc]init];
    [dateFormatter setDateFormat:@"yyyy-MM-dd"];
    //生日
    NSDate *birthDay = [dateFormatter dateFromString:birth];
    //当前时间
    NSString *currentDateStr = [dateFormatter stringFromDate:[NSDate date]];
    NSDate *currentDate = [dateFormatter dateFromString:currentDateStr];
    NSLog(@"currentDate %@ birthDay %@",currentDateStr,birth);
    NSTimeInterval time=[currentDate timeIntervalSinceDate:birthDay];
    int age = ((int)time)/(3600*24*365);
    return age;
}

+ (int)ageWithBirday:(NSString *)birday
{
    if (!birday || [birday isEqualToString:@""]) {
        return 0;
    }
    
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    NSLocale        *locale = [[NSLocale alloc] initWithLocaleIdentifier:@"en_US_POSIX"];
    
    [formatter setLocale:locale];
    
    [formatter setDateFormat:@"yyyy-MM-dd"];
    NSDate *date = [formatter dateFromString:birday];
    
    
    NSTimeInterval  selectDate = [date timeIntervalSinceNow];
    return (int)-(selectDate / (365.25 * 24 * 3600));
}

- (UIViewController *)_topViewController:(UIViewController *)vc {
    if ([vc isKindOfClass:[UINavigationController class]]) {
        return [self _topViewController:[(UINavigationController *)vc topViewController]];
    } else if ([vc isKindOfClass:[UITabBarController class]]) {
        return [self _topViewController:[(UITabBarController *)vc selectedViewController]];
    } else {
        return vc;
    }
    return nil;
}

+ (NSString *)miFuncTimeAndTimeToIntervString:(NSString *)timeString
{
    // 格式化时间
    NSDateFormatter* formatter = [[NSDateFormatter alloc] init];
    formatter.timeZone = [NSTimeZone timeZoneWithName:@"shanghai"];
    [formatter setDateStyle:NSDateFormatterMediumStyle];
    [formatter setTimeStyle:NSDateFormatterShortStyle];
    [formatter setDateFormat:@"yyyy-MM-dd HH:mm"];
    
    // 毫秒值转化为秒
    NSDate* date = [NSDate dateWithTimeIntervalSince1970:[timeString doubleValue]/ 1000.0];
    NSString* dateString = [formatter stringFromDate:date];
    return dateString;
}

+ (NSString *)miFuncTimeAndTimeToIntervStringss:(NSString *)timeString
{
    // 格式化时间
    NSDateFormatter* formatter = [[NSDateFormatter alloc] init];
    formatter.timeZone = [NSTimeZone timeZoneWithName:@"shanghai"];
    [formatter setDateStyle:NSDateFormatterMediumStyle];
    [formatter setTimeStyle:NSDateFormatterShortStyle];
    [formatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
    
    // 毫秒值转化为秒
    NSDate* date = [NSDate dateWithTimeIntervalSince1970:[timeString doubleValue]/ 1000.0];
    NSString* dateString = [formatter stringFromDate:date];
    return dateString;
}

+ (NSString *)miFuncTimeAndTimeToIntervStringChinese:(NSString *)timeString{
    // 格式化时间
    NSDateFormatter* formatter = [[NSDateFormatter alloc] init];
    formatter.timeZone = [NSTimeZone timeZoneWithName:@"shanghai"];
    [formatter setDateStyle:NSDateFormatterMediumStyle];
    [formatter setTimeStyle:NSDateFormatterShortStyle];
    [formatter setDateFormat:@"yyyy年MM月dd日 HH:mm:ss"];
    
    // 毫秒值转化为秒
    NSDate* date = [NSDate dateWithTimeIntervalSince1970:[timeString doubleValue]/ 1000.0];
    NSString* dateString = [formatter stringFromDate:date];
    return dateString;
}

+ (NSString *)timeAssiWithTimeIntervalToStringChineseFunc:(NSString *)timeString{
    // 格式化时间
    NSDateFormatter* formatter = [[NSDateFormatter alloc] init];
    formatter.timeZone = [NSTimeZone timeZoneWithName:@"shanghai"];
    [formatter setDateStyle:NSDateFormatterMediumStyle];
    [formatter setTimeStyle:NSDateFormatterShortStyle];
    [formatter setDateFormat:@"MM月dd日 HH:mm"];
    
    // 毫秒值转化为秒
    NSDate* date = [NSDate dateWithTimeIntervalSince1970:[timeString doubleValue]/ 1000.0];
    NSString* dateString = [formatter stringFromDate:date];
    return dateString;
}

+ (NSString *)miFuncTimeAndTimeToIntervStringWithoutHour:(NSString *)timeString
{
    // 格式化时间
    NSDateFormatter* formatter = [[NSDateFormatter alloc] init];
    formatter.timeZone = [NSTimeZone timeZoneWithName:@"shanghai"];
    [formatter setDateStyle:NSDateFormatterMediumStyle];
    [formatter setTimeStyle:NSDateFormatterShortStyle];
    [formatter setDateFormat:@"yyyy-MM-dd"];
    
    // 毫秒值转化为秒
    NSDate* date = [NSDate dateWithTimeIntervalSince1970:[timeString doubleValue]/ 1000.0];
    NSString* dateString = [formatter stringFromDate:date];
    return dateString;
}

// 只压缩尺寸,不压缩质量,需要再压质量的,自己调UIImageJPEGRepresentation(squareImage, 0.6);方法压缩
+ (UIImage *)miimageCompress:(UIImage *)image
{
    // 压缩大图
    CGFloat imageWidth = 320 * 2;
    CGSize  bigNewSize;
    
    bigNewSize = CGSizeMake(imageWidth, imageWidth * image.size.height / image.size.width);
    
    UIGraphicsBeginImageContext(bigNewSize);
    [image drawInRect:CGRectMake(0, 0, bigNewSize.width, bigNewSize.height + 1)];
    UIImage *bigNewImage = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    
    return bigNewImage;
}

+ (NSString *)nowDateString
{
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc]init];
    
    dateFormatter.locale = [NSLocale currentLocale];
    dateFormatter.dateFormat = @"yyyy-MM-dd HH:mm:ss";
    return [dateFormatter stringFromDate:[NSDate date]];
}

+ (NSDate *)dateFromString:(NSString *)dateStr
{
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc]init];
    
    dateFormatter.locale = [NSLocale currentLocale];
    dateFormatter.dateFormat = @"yyyy-MM-dd HH:mm:ss";
    
    return [dateFormatter dateFromString:dateStr];
}

#pragma mark - 获取软件版本
+ (int)applicationOfVersion
{
    NSString *applicationOfVersion = [self applicationOfVersionString];
    
    applicationOfVersion = [applicationOfVersion stringByReplacingOccurrencesOfString:@"." withString:@""];
    return applicationOfVersion.integerValue;
}

// 读取版本信息
+ (NSString *)applicationOfVersionString
{
    NSString *applicationOfVersionString = [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleShortVersionString"];
    
    return applicationOfVersionString;
}

+ (CGFloat)lh_db_GetLabelHeightToText:(NSString *)text width:(CGFloat)width font: (CGFloat)font
{
    CGRect rect = [text boundingRectWithSize:CGSizeMake(width, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:font]} context:nil];
    
    return rect.size.height;
}
//根据高度度求宽度  text 计算的内容  Height 计算的高度 font字体大小
+ (CGFloat)lh_db_GetWidthToText:(NSString *)text height:(CGFloat)height font:(CGFloat)font{
    
    CGRect rect = [text boundingRectWithSize:CGSizeMake(MAXFLOAT, height)
                                     options:NSStringDrawingUsesLineFragmentOrigin
                                  attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:font]}
                                     context:nil];
    return rect.size.width;
}

/*处理接受到的消息的时间显示**/
+ (NSString *)timeOfReceviceMessageWithDate:(NSString *)date
{
    NSString *dateString = [[NSString alloc] init];
    
    @try {
        NSDateFormatter *df = [[NSDateFormatter alloc] init];
        NSLocale        *locale = [[NSLocale alloc] initWithLocaleIdentifier:@"zh_CN"];
        [df setLocale:locale];
        df.dateFormat = @"yyyy-MM-dd HH:mm:ss";
        NSDate *msgDate = [df dateFromString:date];
        
        // 消息的年月日
        NSDateComponents    *messageComponents = [[NSCalendar currentCalendar] components:NSDayCalendarUnit | NSMonthCalendarUnit | NSYearCalendarUnit | NSWeekdayCalendarUnit fromDate:msgDate];
        int           messageDay = [messageComponents day];
        int           messageMonth = [messageComponents month];
        NSDateFormatter     *dateFormatter = [[NSDateFormatter alloc] init];
        
        if ([msgDate isToday]) {// 今天收到的消息
            dateFormatter.dateFormat = @"HH:mm";
            dateString = [dateFormatter stringFromDate:msgDate];
        } else if ([msgDate isYesterday]) {// 昨天收到的消息
            dateFormatter.dateFormat = @"HH:mm";
            dateString = [NSString stringWithFormat:@"昨天 %@", [dateFormatter stringFromDate:msgDate]];
        } else if (![msgDate isYesterday] && [msgDate isThisWeek]) {// 昨天之前但是本周内收到的消息
            df.dateFormat = @"EEEE HH:mm";
            dateString = [df stringFromDate:msgDate];
        } else if ([msgDate isThisYear] && ![msgDate isThisWeek]) {// 本周以前但是今年内收到的消息
            dateFormatter.dateFormat = [NSString stringWithFormat:@"%@月%@日 HH:mm", messageMonth > 9 ? @"MM" : @"M", messageDay > 9 ? @"dd" : @"d"];
            dateString = [dateFormatter stringFromDate:msgDate];
        } else if (![msgDate isThisYear]) {// 今年之前收到的消息
            dateFormatter.dateFormat = [NSString stringWithFormat:@"yyyy年%@月%@日 HH:mm", messageMonth > 9 ? @"MM" : @"M", messageDay > 9 ? @"dd" : @"d"];
            dateString = [dateFormatter stringFromDate:msgDate];
        }
    } @catch(NSException *exception) {
        dateString = @"时间格式错误";
    } @finally {}
    
    return dateString;
}

+ (BOOL)tongyitianTime1:(NSString *)time1 time2:(NSString *)time2{
    NSTimeInterval createTime1 = [time1 longLongValue]/1000;
    NSTimeInterval createTime2 = [time2 longLongValue]/1000;
    NSDate *msgDate1 = [NSDate dateWithTimeIntervalSince1970:createTime1];
    NSDate *msgDate2 = [NSDate dateWithTimeIntervalSince1970:createTime2];
    return [[NSCalendar currentCalendar] isDate:msgDate1 inSameDayAsDate:msgDate2];
}

+ (NSString *)miDateToTimeForGushiFunc:(NSString *)createTimeString{

    NSTimeInterval createTime = [createTimeString longLongValue]/1000;
    
    NSString *dateString = Str(createTime);
    @try {
        NSDateFormatter *df = [[NSDateFormatter alloc] init];
        NSDate *msgDate = [NSDate dateWithTimeIntervalSince1970:createTime];
        
        // 消息的年月日
        NSDateComponents    *messageComponents = [[NSCalendar currentCalendar] components:NSDayCalendarUnit | NSMonthCalendarUnit | NSYearCalendarUnit | NSWeekdayCalendarUnit fromDate:msgDate];
        int           messageDay = [messageComponents day];
        int           messageMonth = [messageComponents month];
        NSDateFormatter     *dateFormatter = [[NSDateFormatter alloc] init];
        
        if ([msgDate isToday]) {// 今天收到的消息
            return @"今天";
        } else if ([msgDate isYesterday]) {// 昨天收到的消息
            // 本周以前但是今年内收到的消息
            dateFormatter.dateFormat = [NSString stringWithFormat:@"%@月%@日", messageMonth > 9 ? @"MM" : @"M", messageDay > 9 ? @"dd" : @"d"];
            dateString = [dateFormatter stringFromDate:msgDate];
        } else if (![msgDate isYesterday] && [msgDate isThisWeek]) {
            // 本周以前但是今年内收到的消息
            dateFormatter.dateFormat = [NSString stringWithFormat:@"%@月%@日", messageMonth > 9 ? @"MM" : @"M", messageDay > 9 ? @"dd" : @"d"];
            dateString = [dateFormatter stringFromDate:msgDate];
        } else if ([msgDate isThisYear] && ![msgDate isThisWeek]) {
            // 本周以前但是今年内收到的消息
            dateFormatter.dateFormat = [NSString stringWithFormat:@"%@月%@日", messageMonth > 9 ? @"MM" : @"M", messageDay > 9 ? @"dd" : @"d"];
            dateString = [dateFormatter stringFromDate:msgDate];
        } else if (![msgDate isThisYear]) {// 今年之前收到的消息
            dateFormatter.dateFormat = [NSString stringWithFormat:@"yyyy年%@月%@日", messageMonth > 9 ? @"MM" : @"M", messageDay > 9 ? @"dd" : @"d"];
            dateString = [dateFormatter stringFromDate:msgDate];
        }
    } @catch(NSException *exception) {
        dateString = @"时间格式错误";
    } @finally {}
    
    return dateString;
}

+ (NSString *)miMsgTimeFunc:(long long)time{
    
    if (time == 0) {
        return @"刚刚";
    }
    
    NSString *dateString = [[NSString alloc] init];
    @try {
        NSDateFormatter *df = [[NSDateFormatter alloc] init];
        NSDate *msgDate = [NSDate dateWithTimeIntervalSince1970:time/1000];
        
        // 消息的年月日
        NSDateComponents    *messageComponents = [[NSCalendar currentCalendar] components:NSDayCalendarUnit | NSMonthCalendarUnit | NSYearCalendarUnit | NSWeekdayCalendarUnit fromDate:msgDate];
        int           messageDay = [messageComponents day];
        int           messageMonth = [messageComponents month];
        NSDateFormatter     *dateFormatter = [[NSDateFormatter alloc] init];
        
        if ([msgDate isToday]) {// 今天收到的消息
            dateFormatter.dateFormat = @"HH:mm";
            dateString = [dateFormatter stringFromDate:msgDate];
        } else if ([msgDate isYesterday]) {// 昨天收到的消息
            dateFormatter.dateFormat = @"HH:mm";
            dateString = [NSString stringWithFormat:@"昨天 %@", [dateFormatter stringFromDate:msgDate]];
        } else if (![msgDate isYesterday] && [msgDate isThisWeek]) {// 昨天之前但是本周内收到的消息
            df.dateFormat = @"EEEE HH:mm";
            dateString = [df stringFromDate:msgDate];
        } else if ([msgDate isThisYear] && ![msgDate isThisWeek]) {// 本周以前但是今年内收到的消息
            dateFormatter.dateFormat = [NSString stringWithFormat:@"%@月%@日 HH:mm", messageMonth > 9 ? @"MM" : @"M", messageDay > 9 ? @"dd" : @"d"];
            dateString = [dateFormatter stringFromDate:msgDate];
        } else if (![msgDate isThisYear]) {// 今年之前收到的消息
            dateFormatter.dateFormat = [NSString stringWithFormat:@"yyyy年%@月%@日 HH:mm", messageMonth > 9 ? @"MM" : @"M", messageDay > 9 ? @"dd" : @"d"];
            dateString = [dateFormatter stringFromDate:msgDate];
        }
    } @catch(NSException *exception) {
        dateString = @"时间格式错误";
    } @finally {}
    
    return dateString;
}

+ (BOOL)showMiChatTimeToNowTimeFunc:(long long)now last:(long long)last
{
    if (!last) {
        return YES;
    }
    
    now = now/1000;
    last = last/1000;
    
    NSDate          *lastDate =  [NSDate dateWithTimeIntervalSince1970:last];
    NSDate          *nowDate = [NSDate dateWithTimeIntervalSince1970:now];
    NSTimeInterval  interval = [lastDate timeIntervalSinceDate:nowDate];
    return fabs(interval) >= (5 * 60.0);
}

+ (NSDate *)getCustomDateWithHour:(int)hour {
    //获取当前时间
    NSDate *currentDate = [NSDate date];
    NSCalendar *currentCalendar = [[NSCalendar alloc] initWithCalendarIdentifier:NSGregorianCalendar];
    NSDateComponents *currentComps = [[NSDateComponents alloc] init];
    
    int unitFlags = NSYearCalendarUnit | NSMonthCalendarUnit | NSDayCalendarUnit | NSWeekdayCalendarUnit | NSHourCalendarUnit | NSMinuteCalendarUnit | NSSecondCalendarUnit;
    
    currentComps = [currentCalendar components:unitFlags fromDate:currentDate];
    
    //设置当天的某个点
    NSDateComponents *resultComps = [[NSDateComponents alloc] init];
    [resultComps setYear:[currentComps year]];
    [resultComps setMonth:[currentComps month]];
    [resultComps setDay:[currentComps day]];
    [resultComps setHour:hour];
    
    NSCalendar *resultCalendar = [[NSCalendar alloc] initWithCalendarIdentifier:NSGregorianCalendar];
    return [resultCalendar dateFromComponents:resultComps];
}

+ (YYTextSimpleEmoticonParser *)emojiParserFunc
{
    YYTextSimpleEmoticonParser  *parser = [YYTextSimpleEmoticonParser new];
    NSMutableDictionary         *mapper = [NSMutableDictionary new];
    
    parser.emoticonMapper = mapper;
    return parser;
}

+ (NSString *)getNowTimeTimestamp{
    
    NSDate *datenow = [NSDate date];//现在时间,你可以输出来看下是什么格式
    
    NSString *timeSp = [NSString stringWithFormat:@"%ld", (long)[datenow timeIntervalSince1970]];
    
    return timeSp;
    
}

+ (UIColor *)lh_db_onlineMiColor:(NSString *)status{
    //ONLINE:在线  lhOline_Call:热聊  ACTIVE:刚刚活跃  lhOline_Off:离线
    if ([status isEqual:@"lhOline_On"]) {
        //        return [UIImage imageNamed:@"tag_online_20"];
        return Color(@"#46DA7A");
    }
    else if ([status isEqual:@"lhOline_Call"]) {
        //        return [UIImage imageNamed:@"tag_busy_20"];
        return Color(@"#FF4A4F");
    }
    else if ([status isEqual:@"lhOline_Ac"]) {
        //        return [UIImage imageNamed:@"tag_ativite_20"];
        return Color(@"#FFAE00");
    }
    else if ([status isEqual:@"lhOline_Off"]) {
//        return [UIColor clearColor];
        return Color(@"#999999");
    }else{
        return nil;
    }
}

//
+(UIImage *)miFuncOnylineWithToImgWithStatus:(NSString *)status{
//ONLINE:在线  lhOline_Call:热聊  ACTIVE:刚刚活跃  lhOline_Off:离线
    if ([status isEqual:@"lhOline_On"]) {
//        return [UIImage imageNamed:@"tag_online_20"];
        return nil;
    }
    else if ([status isEqual:@"lhOline_Call"]) {
//        return [UIImage imageNamed:@"tag_busy_20"];
        return nil;
    }
    else if ([status isEqual:@"lhOline_Ac"]) {
//        return [UIImage imageNamed:@"tag_ativite_20"];
        return nil;
    }
    else if ([status isEqual:@"lhOline_Off"]) {
        return nil;
    }else{
        return nil;
    }
}

+ (long long)miCurrenTimeToStringFunc{
    NSDate* date = [NSDate dateWithTimeIntervalSinceNow:0];//获取当前时间0秒后的时间
    NSTimeInterval time =[date timeIntervalSince1970]*1000;// *1000 是精确到毫秒，不乘就是精确到秒
//    NSString *timeString = [NSString stringWithFormat:@"%.0f", time];
    return time;
}

+ (NSString *)miChinaToDateFunc:(int)time{
    
    NSDate * myDate=[NSDate dateWithTimeIntervalSince1970:time/1000];
    
    //设置时间格式
    
    NSDateFormatter * formatter=[[NSDateFormatter alloc]init];
    
    [formatter setDateFormat:@"yyyy年MM月dd日"];
    
    //将时间转换为字符串
    
    NSString *timeStr=[formatter stringFromDate:myDate];
    
    return timeStr;
}

+ (CGSize)miFuncToSizeFontWi:(UIFont *)font Str:(NSString *)str withMaxWidth:(CGFloat)maxWidth
{
    NSDictionary    *attribute = @{NSFontAttributeName:font};
    CGRect          rect = [str boundingRectWithSize:CGSizeMake(maxWidth, CGFLOAT_MAX)
        options     :(NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading)
        attributes  :attribute
        context     :nil];
    rect.size = CGSizeMake(rect.size.width, ceil(rect.size.height) + 1);
    return rect.size;
}

+ (void)playOutside{
}

+ (NSString *)getIDFAWithMacFunc{
    return Str([LHAppUtiTool miCurrenTimeToStringFunc]).md5;
}

+ (NSString *)getDeviceStringFunc{
    return Str([LHAppUtiTool miCurrenTimeToStringFunc]).md5;
}


@end
