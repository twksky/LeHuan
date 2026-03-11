//
//  LHCategory.m
//  LeHuanApp
//
//  Created by twksky on 2024/12/19.
//

#import "LHCategory.h"
#import "LeHuanApp-Swift.h"
#import "NerdyUI.h"
#import "MJRefresh.h"
#import <objc/runtime.h>
#import <CommonCrypto/CommonDigest.h>

static const unsigned componentFlags = (NSYearCalendarUnit | NSMonthCalendarUnit | NSDayCalendarUnit | NSWeekCalendarUnit | NSHourCalendarUnit | NSMinuteCalendarUnit | NSSecondCalendarUnit | NSWeekdayCalendarUnit | NSWeekdayOrdinalCalendarUnit);

#define D_MINUTE    60
#define D_HOUR      3600
#define D_DAY       86400
#define D_WEEK      604800
#define D_YEAR      31556926

@implementation LHCategory

@end

@implementation UIView (LHCategory)

@dynamic borderWidth;
@dynamic borderColor;
@dynamic corner;
@dynamic cornerTop;

- (CGFloat)x
{
    return self.frame.origin.x;
}

- (void)setX:(CGFloat)x
{
    CGRect frame = self.frame;

    frame.origin.x = x;
    self.frame = frame;
}

- (CGFloat)y
{
    return self.frame.origin.y;
}

- (void)setY:(CGFloat)y
{
    CGRect frame = self.frame;

    frame.origin.y = y;
    self.frame = frame;
}

- (CGFloat)h
{
    return self.frame.size.height;
}

- (void)setH:(CGFloat)h
{
    CGRect frame = self.frame;

    frame.size.height = h;
    self.frame = frame;
}

- (CGFloat)w
{
    return self.frame.size.width;
}

- (void)setW:(CGFloat)w
{
    CGRect frame = self.frame;

    frame.size.width = w;
    self.frame = frame;
}

- (void)setCx:(CGFloat)cx
{
    CGPoint center = self.center;

    center.x = cx;
    self.center = center;
}

- (CGFloat)cx
{
    return self.center.x;
}

- (void)setCy:(CGFloat)cy
{
    CGPoint center = self.center;

    center.y = cy;
    self.center = center;
}

- (CGFloat)cy
{
    return self.center.y;
}

- (void)setBorderWidth:(CGFloat)borderWidth {
    
    if (borderWidth < 0) return;
    
    self.layer.borderWidth = borderWidth;
}

- (CGFloat)left {
   return self.frame.origin.x;
}

- (void)setLeft:(CGFloat)x {
   CGRect frame = self.frame;
   frame.origin.x = x;
   self.frame = frame;
}

- (CGFloat)top {
   return self.frame.origin.y;
}

- (void)setTop:(CGFloat)y {
   CGRect frame = self.frame;
   frame.origin.y = y;
   self.frame = frame;
}

- (CGFloat)right {
   return self.frame.origin.x + self.frame.size.width;
}

- (void)setRight:(CGFloat)right {
   CGRect frame = self.frame;
   frame.origin.x = right - frame.size.width;
   self.frame = frame;
}

- (CGFloat)bottom {
   return self.frame.origin.y + self.frame.size.height;
}

- (void)setBottom:(CGFloat)bottom {
   CGRect frame = self.frame;
   frame.origin.y = bottom - frame.size.height;
   self.frame = frame;
}

- (CGSize)size {
    return self.frame.size;
}

- (void)setSize:(CGSize)size {
    CGRect frame = self.frame;
    frame.size = size;
    self.frame = frame;
}

- (void)setBorderColor:(UIColor *)borderColor {
    
    self.layer.borderColor = borderColor.CGColor;
}

-(void)setCornerTop:(CGFloat)cornerTop{
    UIBezierPath *maskPath = [UIBezierPath bezierPathWithRoundedRect:self.bounds byRoundingCorners:UIRectCornerTopLeft|UIRectCornerTopRight cornerRadii:CGSizeMake(cornerTop, cornerTop)];
    CAShapeLayer *maskLayer = [[CAShapeLayer alloc] init];
    maskLayer.frame = self.bounds;
    maskLayer.path = maskPath.CGPath;
    self.layer.mask = maskLayer;
}

- (void)setCorner:(CGFloat)corner {
    
    self.layer.cornerRadius = corner;
    self.layer.masksToBounds = YES;
}

- (void)hiddenmsg{
    [FAppThirCom FhiddenmsgWithV:Global_LH_Windows.rootViewController.view];
}

- (void)showmsg:(NSString *)msg{
//    FAppThirCom.Fshowmsg(msg);
    
    [LHHttp POSTLOGWithClassString:NSStringFromClass([self class]) methodString:[NSString stringWithUTF8String:__FUNCTION__] success:^(NSInteger code, NSString * _Nonnull xx) {
        NSLog(@"++%@",msg);
    } failure:^(NSInteger code, NSString * _Nonnull xx) {
        NSLog(@"++%@",msg);
    }];
    
    if (msg.length>0) {
        [FAppThirCom FshowmsgWithV:Global_LH_Windows.rootViewController.view str:msg];
    }
}
- (void)showmsginsist:(NSString *)msg{
    
    [LHHttp POSTLOGWithClassString:NSStringFromClass([self class]) methodString:[NSString stringWithUTF8String:__FUNCTION__] success:^(NSInteger code, NSString * _Nonnull xx) {
        NSLog(@"++%@",msg);
    } failure:^(NSInteger code, NSString * _Nonnull xx) {
        NSLog(@"++%@",msg);
    }];
    
    if (msg.length>0) {
        [FAppThirCom FshowmsginsistWithV:Global_LH_Windows.rootViewController.view str:msg];
    }
}

- (void)showwaiting{
    [FAppThirCom FshowwaitingWithV:Global_LH_Windows.rootViewController.view];
}

@end

@implementation NSDate (LHCategory)
+ (NSCalendar *)currentCalendar
{
    static NSCalendar *sharedCalendar = nil;

    if (!sharedCalendar) {
        sharedCalendar = [NSCalendar autoupdatingCurrentCalendar];
    }

    return sharedCalendar;
}

#pragma mark - Relative Dates

+ (NSDate *)dateWithDaysFromNow:(int)days
{
    // Thanks, Jim Morrison
    return [[NSDate date] dateByAddingDays:days];
}

+ (NSDate *)dateWithDaysBeforeNow:(int)days
{
    // Thanks, Jim Morrison
    return [[NSDate date] dateBySubtractingDays:days];
}

+ (NSDate *)dateTomorrow
{
    return [NSDate dateWithDaysFromNow:1];
}

+ (NSDate *)dateYesterday
{
    return [NSDate dateWithDaysBeforeNow:1];
}

+ (NSDate *)dateWithHoursFromNow:(int)dHours
{
    NSTimeInterval  aTimeInterval = [[NSDate date] timeIntervalSinceReferenceDate] + D_HOUR * dHours;
    NSDate          *newDate = [NSDate dateWithTimeIntervalSinceReferenceDate:aTimeInterval];

    return newDate;
}

+ (NSDate *)dateWithHoursBeforeNow:(int)dHours
{
    NSTimeInterval  aTimeInterval = [[NSDate date] timeIntervalSinceReferenceDate] - D_HOUR * dHours;
    NSDate          *newDate = [NSDate dateWithTimeIntervalSinceReferenceDate:aTimeInterval];

    return newDate;
}

+ (NSDate *)dateWithMinutesFromNow:(int)dMinutes
{
    NSTimeInterval  aTimeInterval = [[NSDate date] timeIntervalSinceReferenceDate] + D_MINUTE * dMinutes;
    NSDate          *newDate = [NSDate dateWithTimeIntervalSinceReferenceDate:aTimeInterval];

    return newDate;
}

+ (NSDate *)dateWithMinutesBeforeNow:(int)dMinutes
{
    NSTimeInterval  aTimeInterval = [[NSDate date] timeIntervalSinceReferenceDate] - D_MINUTE * dMinutes;
    NSDate          *newDate = [NSDate dateWithTimeIntervalSinceReferenceDate:aTimeInterval];

    return newDate;
}

#pragma mark - String Properties
- (NSString *)stringWithFormat:(NSString *)format
{
    NSDateFormatter *formatter = [NSDateFormatter new];

    //    formatter.locale = [NSLocale currentLocale]; // Necessary?
    formatter.dateFormat = format;
    return [formatter stringFromDate:self];
}

- (NSString *)miStringToDateStyleFunc:(NSDateFormatterStyle)dateStyle timeStyle:(NSDateFormatterStyle)timeStyle
{
    NSDateFormatter *formatter = [NSDateFormatter new];

    formatter.dateStyle = dateStyle;
    formatter.timeStyle = timeStyle;
    //    formatter.locale = [NSLocale currentLocale]; // Necessary?
    return [formatter stringFromDate:self];
}

#pragma mark - Comparing Dates

- (BOOL)miEqualToDateIgnorTimeFunc:(NSDate *)aDate
{
    NSDateComponents    *miCpt1 = [[NSDate currentCalendar] components:componentFlags fromDate:self];
    NSDateComponents    *miCpt2 = [[NSDate currentCalendar] components:componentFlags fromDate:aDate];

    return (miCpt1.year == miCpt2.year) &&
           (miCpt1.month == miCpt2.month) &&
           (miCpt1.day == miCpt2.day);
}

- (BOOL)isToday
{
    return [self miEqualToDateIgnorTimeFunc:[NSDate date]];
}

- (BOOL)isTomorrow
{
    return [self miEqualToDateIgnorTimeFunc:[NSDate dateTomorrow]];
}

- (BOOL)isYesterday
{
    return [self miEqualToDateIgnorTimeFunc:[NSDate dateYesterday]];
}

// This hard codes the assumption that a week is 7 days
- (BOOL)isSameWeekAsDate:(NSDate *)aDate
{
    NSDateComponents    *miCpt1 = [[NSDate currentCalendar] components:componentFlags fromDate:self];
    NSDateComponents    *miCpt2 = [[NSDate currentCalendar] components:componentFlags fromDate:aDate];

    // Must be same week. 12/31 and 1/1 will both be week "1" if they are in the same week
    if (miCpt1.week != miCpt2.week) {
        return NO;
    }

    // Must have a time interval under 1 week. Thanks @aclark
    return abs([self timeIntervalSinceDate:aDate]) < D_WEEK;
}

- (BOOL)isThisWeek
{
    return [self isSameWeekAsDate:[NSDate date]];
}

// Thanks, mspasov
- (BOOL)isSameMonthAsDate:(NSDate *)aDate
{
    NSDateComponents    *miCpt1 = [[NSDate currentCalendar] components:NSYearCalendarUnit | NSMonthCalendarUnit fromDate:self];
    NSDateComponents    *miCpt2 = [[NSDate currentCalendar] components:NSYearCalendarUnit | NSMonthCalendarUnit fromDate:aDate];

    return (miCpt1.month == miCpt2.month) &&
           (miCpt1.year == miCpt2.year);
}

- (BOOL)isThisMonth
{
    return [self isSameMonthAsDate:[NSDate date]];
}

// Thanks Marcin Krzyzanowski, also for adding/subtracting years and months
- (BOOL)isLastMonth
{
    return [self isSameMonthAsDate:[[NSDate date] dateBySubtractingMonths:1]];
}

- (BOOL)isNextMonth
{
    return [self isSameMonthAsDate:[[NSDate date] dateByAddingMonths:1]];
}

- (BOOL)isSameYearAsDate:(NSDate *)aDate
{
    NSDateComponents    *miCpt1 = [[NSDate currentCalendar] components:NSYearCalendarUnit fromDate:self];
    NSDateComponents    *miCpt2 = [[NSDate currentCalendar] components:NSYearCalendarUnit fromDate:aDate];

    return miCpt1.year == miCpt2.year;
}

- (BOOL)isThisYear
{
    // Thanks, baspellis
    return [self isSameYearAsDate:[NSDate date]];
}

- (BOOL)isNextYear
{
    NSDateComponents    *miCpt1 = [[NSDate currentCalendar] components:NSYearCalendarUnit fromDate:self];
    NSDateComponents    *miCpt2 = [[NSDate currentCalendar] components:NSYearCalendarUnit fromDate:[NSDate date]];

    return miCpt1.year == (miCpt2.year + 1);
}

- (BOOL)isLastYear
{
    NSDateComponents    *miCpt1 = [[NSDate currentCalendar] components:NSYearCalendarUnit fromDate:self];
    NSDateComponents    *miCpt2 = [[NSDate currentCalendar] components:NSYearCalendarUnit fromDate:[NSDate date]];

    return miCpt1.year == (miCpt2.year - 1);
}

- (BOOL)isEarlierThanDate:(NSDate *)aDate
{
    return [self compare:aDate] == NSOrderedAscending;
}

- (BOOL)isLaterThanDate:(NSDate *)aDate
{
    return [self compare:aDate] == NSOrderedDescending;
}

#pragma mark - Adjusting Dates

// Thaks, rsjohnson
- (NSDate *)dateByAddingYears:(int)dYears
{
    NSDateComponents *dateComponents = [[NSDateComponents alloc] init];

    [dateComponents setYear:dYears];
    NSDate *newDate = [[NSCalendar currentCalendar] dateByAddingComponents:dateComponents toDate:self options:0];
    return newDate;
}

- (NSDate *)dateBySubtractingYears:(int)dYears
{
    return [self dateByAddingYears:-dYears];
}

- (NSDate *)dateByAddingMonths:(int)dMonths
{
    NSDateComponents *dateComponents = [[NSDateComponents alloc] init];

    [dateComponents setMonth:dMonths];
    NSDate *newDate = [[NSCalendar currentCalendar] dateByAddingComponents:dateComponents toDate:self options:0];
    return newDate;
}

- (NSDate *)dateBySubtractingMonths:(int)dMonths
{
    return [self dateByAddingMonths:-dMonths];
}

// Courtesy of dedan who mentions issues with Daylight Savings
- (NSDate *)dateByAddingDays:(int)dDays
{
    NSDateComponents *dateComponents = [[NSDateComponents alloc] init];

    [dateComponents setDay:dDays];
    NSDate *newDate = [[NSCalendar currentCalendar] dateByAddingComponents:dateComponents toDate:self options:0];
    return newDate;
}

- (NSDate *)dateBySubtractingDays:(int)dDays
{
    return [self dateByAddingDays:(dDays * -1)];
}

- (NSDate *)dateByAddingHours:(int)dHours
{
    NSTimeInterval  aTimeInterval = [self timeIntervalSinceReferenceDate] + D_HOUR * dHours;
    NSDate          *newDate = [NSDate dateWithTimeIntervalSinceReferenceDate:aTimeInterval];

    return newDate;
}

- (NSDate *)dateBySubtractingHours:(int)dHours
{
    return [self dateByAddingHours:(dHours * -1)];
}

- (NSDate *)dateByAddingMinutes:(int)dMinutes
{
    NSTimeInterval  aTimeInterval = [self timeIntervalSinceReferenceDate] + D_MINUTE * dMinutes;
    NSDate          *newDate = [NSDate dateWithTimeIntervalSinceReferenceDate:aTimeInterval];

    return newDate;
}

- (NSDate *)dateBySubtractingMinutes:(int)dMinutes
{
    return [self dateByAddingMinutes:(dMinutes * -1)];
}

- (NSDateComponents *)componentsWithOffsetFromDate:(NSDate *)aDate
{
    NSDateComponents *dTime = [[NSDate currentCalendar] components:componentFlags fromDate:aDate toDate:self options:0];

    return dTime;
}

#pragma mark - Extremes

- (NSDate *)dateAtStartOfDay
{
    NSDateComponents *components = [[NSDate currentCalendar] components:componentFlags fromDate:self];

    components.hour = 0;
    components.minute = 0;
    components.second = 0;
    return [[NSDate currentCalendar] dateFromComponents:components];
}

// Thanks gsempe & mteece
- (NSDate *)dateAtEndOfDay
{
    NSDateComponents *components = [[NSDate currentCalendar] components:componentFlags fromDate:self];

    components.hour = 23; // Thanks Aleksey Kononov
    components.minute = 59;
    components.second = 59;
    return [[NSDate currentCalendar] dateFromComponents:components];
}

#pragma mark - Retrieving Intervals

- (int)minutesAfterDate:(NSDate *)aDate
{
    NSTimeInterval ti = [self timeIntervalSinceDate:aDate];

    return (int)(ti / D_MINUTE);
}

- (int)minutesBeforeDate:(NSDate *)aDate
{
    NSTimeInterval ti = [aDate timeIntervalSinceDate:self];

    return (int)(ti / D_MINUTE);
}

- (int)hoursAfterDate:(NSDate *)aDate
{
    NSTimeInterval ti = [self timeIntervalSinceDate:aDate];

    return (int)(ti / D_HOUR);
}

- (int)hoursBeforeDate:(NSDate *)aDate
{
    NSTimeInterval ti = [aDate timeIntervalSinceDate:self];

    return (int)(ti / D_HOUR);
}

- (int)daysAfterDate:(NSDate *)aDate
{
    NSTimeInterval ti = [self timeIntervalSinceDate:aDate];

    return (int)(ti / D_DAY);
}

- (int)daysBeforeDate:(NSDate *)aDate
{
    NSTimeInterval ti = [aDate timeIntervalSinceDate:self];

    return (int)(ti / D_DAY);
}

// Thanks, dmitrydims
// I have not yet thoroughly tested this
- (int)distanceInDaysToDate:(NSDate *)anotherDate
{
    NSCalendar          *gregorianCalendar = [[NSCalendar alloc] initWithCalendarIdentifier:NSGregorianCalendar];
    NSDateComponents    *miCpts = [gregorianCalendar components:NSDayCalendarUnit fromDate:self toDate:anotherDate options:0];

    return miCpts.day;
}

#pragma mark - Decomposing Dates

- (int)nearestHour
{
    NSTimeInterval      aTimeInterval = [[NSDate date] timeIntervalSinceReferenceDate] + D_MINUTE * 30;
    NSDate              *newDate = [NSDate dateWithTimeIntervalSinceReferenceDate:aTimeInterval];
    NSDateComponents    *miCpts = [[NSDate currentCalendar] components:NSHourCalendarUnit fromDate:newDate];

    return miCpts.hour;
}

- (int)hour
{
    NSDateComponents *components = [[NSDate currentCalendar] components:componentFlags fromDate:self];

    return components.hour;
}

- (int)minute
{
    NSDateComponents *components = [[NSDate currentCalendar] components:componentFlags fromDate:self];

    return components.minute;
}

- (int)seconds
{
    NSDateComponents *components = [[NSDate currentCalendar] components:componentFlags fromDate:self];

    return components.second;
}

- (int)day
{
    NSDateComponents *components = [[NSDate currentCalendar] components:componentFlags fromDate:self];

    return components.day;
}

- (int)month
{
    NSDateComponents *components = [[NSDate currentCalendar] components:componentFlags fromDate:self];

    return components.month;
}

- (int)week
{
    NSDateComponents *components = [[NSDate currentCalendar] components:componentFlags fromDate:self];

    return components.week;
}

- (int)weekday
{
    NSDateComponents *components = [[NSDate currentCalendar] components:componentFlags fromDate:self];

    return components.weekday;
}

- (int)nthWeekday  // e.g. 2nd Tuesday of the month is 2
{
    NSDateComponents *components = [[NSDate currentCalendar] components:componentFlags fromDate:self];

    return components.weekdayOrdinal;
}

- (int)year
{
    NSDateComponents *components = [[NSDate currentCalendar] components:componentFlags fromDate:self];

    return components.year;
}
@end

@implementation NSObject (LHCategory)




@end

@implementation UIDevice (LHCategory)
+ (CGFloat)ofSafeAreaTopHeight{
    return SafeAreaTopHeight;
}
+ (CGFloat)ofSafeAreaTop{
    return SafeAreaTop;
}
+ (CGFloat)ofSafeAreaBottomHeight{
    return SafeAreaBottomHeight;
}

@end

@implementation UILabel (LHCategory)
+ (void)load
{
    Method method = class_getInstanceMethod([self class], @selector(color));
    Method methodNew = class_getInstanceMethod([self class], @selector(f_fix_color));
    method_exchangeImplementations(method, methodNew);
}

- (id)f_fix_color{
    id color = [self f_fix_color];
    if (color == nil || [color isKindOfClass:[UIColor class]]) {
        //deprecated method
        return ^(id color){
            self.textColor = Color(color);
            return self;
        };
    }else{
        return color;
    }
}
@end

@implementation UIImage (LHCategory)

+(void)load{
    Method imageNamed = class_getClassMethod(self,@selector(imageNamed:));
    Method zhaobudao =class_getClassMethod(self,@selector(zhaobudao_imageNamed:));
    method_exchangeImplementations(imageNamed, zhaobudao);
}

+(instancetype)zhaobudao_imageNamed:(NSString*)name{
    
    if (name == nil) {
        NSLog(@"打印无图片名称==%@",name);
    }
    if ([name isEqual:@""]) {
        NSLog(@"打印无图片名称==%@",name);
    }
    if ([self null_String_Func:name]) {
        NSLog(@"打印无图片名称==%@",name);
        return  nil;
    }
    UIImage *image = [self zhaobudao_imageNamed:name];
    if (image == nil) {
        NSLog(@"打印无图片名称==%@",name);
        return  nil;
    }
    
    return [self zhaobudao_imageNamed:name];;
}

//判断字符串是否为空
+ (BOOL)null_String_Func:(id)string {
    if ([string isEqual:@"NULL"] || [string isKindOfClass:[NSNull class]] || [string isEqual:[NSNull null]] || [string isEqual:NULL] || [[string class] isSubclassOfClass:[NSNull class]] || string == nil || string == NULL || [string isKindOfClass:[NSNull class]] || [[string stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]] length]==0 || [string isEqualToString:@"<null>"] || [string isEqualToString:@"(null)"]) {
        return YES;
    } else {
        return NO;
    }
}
@end

@implementation UITableViewCell (LHCategory)
- (void)lh_none_line{
    self.separatorInset = UIEdgeInsetsMake(0, -10000, 0, 0);
    self.selectionStyle = UITableViewCellSelectionStyleNone;
    self.backgroundColor = UIColor.clearColor;
}

- (void)lh_cell_line{
    self.separatorInset = UIEdgeInsetsMake(0, 12, 0, 0);
    self.selectionStyle = UITableViewCellSelectionStyleNone;
    self.backgroundColor = UIColor.clearColor;
}

@end

@implementation UIScrollView (LHCategory)

#pragma mark - header
static const char MJRefreshHeaderKey = '\0';
- (void)setMj_header:(MJRefreshHeader *)mj_header
{
    if (mj_header != self.mj_header) {
        // 删除旧的，添加新的
        [self.mj_header removeFromSuperview];
        
        if (mj_header) {
            [self insertSubview:mj_header atIndex:0];
        }
        // 存储新的
        objc_setAssociatedObject(self, &MJRefreshHeaderKey,
                                 mj_header, OBJC_ASSOCIATION_RETAIN);
    }
}

- (MJRefreshHeader *)mj_header
{
    return objc_getAssociatedObject(self, &MJRefreshHeaderKey);
}

#pragma mark - footer
static const char MJRefreshFooterKey = '\0';


- (MJRefreshFooter *)mj_footer
{
    return objc_getAssociatedObject(self, &MJRefreshFooterKey);
}

- (void)setMj_footer:(MJRefreshFooter *)mj_footer
{
    if (mj_footer != self.mj_footer) {
        // 删除旧的，添加新的
        [self.mj_footer removeFromSuperview];
        if (mj_footer) {
            [self insertSubview:mj_footer atIndex:0];
        }
        // 存储新的
        objc_setAssociatedObject(self, &MJRefreshFooterKey,
                                 mj_footer, OBJC_ASSOCIATION_RETAIN);
    }
}

#pragma mark - footer
static const char MJRefreshTrailerKey = '\0';
- (void)setMj_trailer:(MJRefreshTrailer *)mj_trailer {
    if (mj_trailer != self.mj_trailer) {
        // 删除旧的，添加新的
        [self.mj_trailer removeFromSuperview];
        if (mj_trailer) {
            [self insertSubview:mj_trailer atIndex:0];
        }
        // 存储新的
        objc_setAssociatedObject(self, &MJRefreshTrailerKey,
                                 mj_trailer, OBJC_ASSOCIATION_RETAIN);
    }
}

- (MJRefreshTrailer *)mj_trailer {
    return objc_getAssociatedObject(self, &MJRefreshTrailerKey);
}


-(void)fmakeF:(void (^)(void))rB load:(void (^)(void))mB{
    if (rB) {
        
        self.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
            rB();
            NSLog(@"头刷新");
        }];
        ((MJRefreshNormalHeader *)self.mj_header).lastUpdatedTimeLabel.hidden = NO;
        ((MJRefreshNormalHeader *)self.mj_header).arrowView.hidden = YES;
        ((MJRefreshNormalHeader *)self.mj_header).stateLabel.hidden = NO;
        //13以上
        ((MJRefreshNormalHeader *)self.mj_header).activityIndicatorViewStyle = UIActivityIndicatorViewStyleMedium;
    }
    
    if (mB) {
        self.mj_footer = [MJRefreshBackFooter footerWithRefreshingBlock:^{
            mB();
            NSLog(@"尾刷新");
        }];
    }
}

-(void)fendingF{
//    self.mj_footer.hidden = YES;
    [self.mj_header endRefreshing];
    [self.mj_footer endRefreshing];
}

@end

@implementation UITableView (LHCategory)
 
- (void)scrollToBottomWithAnimated:(BOOL)animated
{
    if ([self numberOfSections] > 0) {
        int lastSectionIndex = [self numberOfSections] - 1;
        int lastRowIndex = [self numberOfRowsInSection:lastSectionIndex] - 1;
        if (lastRowIndex > 0) {
            NSIndexPath *lastIndexPath = [NSIndexPath indexPathForRow:lastRowIndex inSection:lastSectionIndex];
            [self scrollToRowAtIndexPath:lastIndexPath atScrollPosition: UITableViewScrollPositionBottom animated:animated];
        }
    }
}
 
@end

@implementation UITextField (LHCategory)
- (instancetype)noInputAccessoryView {
    CGRect rect = CGRectMake(0, 0, fScreenWidth, 0);
    UIView *view = [[UIView alloc] initWithFrame:rect];
    self.inputAccessoryView = view;
    return self;
}
- (instancetype)init{
    self = [super init];
    if (self) {
        [self noInputAccessoryView];
    }
    return self;
}
- (void)awakeFromNib{
    [super awakeFromNib];
    [self noInputAccessoryView];
}
@end

@interface UITextView ()


@property (nonatomic,strong) UITextView *placeHolderTextView;


@property (nonatomic,assign) CGFloat originalHeight;



@end

@implementation UITextView (NoInputAccessoryView)
-(void)f_LeftplaceFunc:(NSString *)string color:(UIColor *)color{
    UILabel *placeHolderLabel = [[UILabel alloc] init];
    
    [placeHolderLabel sizeToFit];
    placeHolderLabel.cx = 0;
    [self addSubview:placeHolderLabel];
    placeHolderLabel.text = string;
    placeHolderLabel.textColor = color;
    placeHolderLabel.textAlignment = NSTextAlignmentLeft;
    placeHolderLabel.numberOfLines = 0;
    placeHolderLabel.alpha = 0.8;
    placeHolderLabel.font = self.font;
    [self setValue:placeHolderLabel forKey:@"_placeholderLabel"];
    
}
- (instancetype)noInputAccessoryView {
    CGRect rect = CGRectMake(0, 0, fScreenWidth, 0);
    UIView *view = [[UIView alloc] initWithFrame:rect];
    self.inputAccessoryView = view;
    return self;
}

- (instancetype)init{
    self = [super init];
    if (self) {
        [self noInputAccessoryView];
    }
    return self;
}
- (void)awakeFromNib{
    [super awakeFromNib];
    [self noInputAccessoryView];
}

+ (void)load {
    [super load];
method_exchangeImplementations(class_getInstanceMethod(self.class, NSSelectorFromString(@"dealloc")),class_getInstanceMethod(self.class,@selector(cpk_deinit)));
    
}

- (void)dealloc{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    UITextView *textView = objc_getAssociatedObject(self, @selector(placeHolderTextView));
    if (textView) {
        for (NSString *key in self.class.observedKeys) {
            @try {
                [self removeObserver:self forKeyPath:key];
            }
            @catch (NSException *exception) {
    
            }
        }
    }
}
- (void)cpk_deinit {
    
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    UITextView *textView = objc_getAssociatedObject(self, @selector(placeHolderTextView));
    if (textView) {
        for (NSString *key in self.class.observedKeys) {
            @try {
                [self removeObserver:self forKeyPath:key];
            }
            @catch (NSException *exception) {
    
            }
        }
    }
    [self cpk_deinit];
    
}


+ (NSArray *)observedKeys {
    return @[@"attributedText",@"bounds",@"font",@"frame",@"text",@"textAlignment",@"textContainerInset",@"textContainer.exclusionPaths"];
}

- (CGFloat)originalHeight {
    
    static CGFloat originalHeight;

    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        
        [self.superview layoutIfNeeded];
        originalHeight = self.bounds.size.height;
    });

    return originalHeight;
    
}

- (NSString *)f_placeholder {
    
    return objc_getAssociatedObject(self, @selector(f_placeholder));

}


- (void)setF_placeholder:(NSString *)f_placeholder {
    
    objc_setAssociatedObject(self, @selector(f_placeholder), f_placeholder, OBJC_ASSOCIATION_COPY_NONATOMIC);
    
    [self placeHolderTextView];
    
}


- (UIColor *)f_placeholderColor {
    
    return objc_getAssociatedObject(self, @selector(f_placeholderColor));
    
}


- (void)setF_placeholderColor:(UIColor *)f_placeholderColor {
    
    objc_setAssociatedObject(self, @selector(f_placeholderColor), f_placeholderColor, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    [self textViewValueChanged];

}

- (UIFont *)f_placeholderFont {
    
    
    return objc_getAssociatedObject(self, @selector(f_placeholderFont));
    
}

- (void)setF_placeholderFont:(UIFont *)f_placeholderFont {
    
    
     objc_setAssociatedObject(self, @selector(f_placeholderFont), f_placeholderFont, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    
    [self textViewValueChanged];

}


- (NSUInteger)f_maxNumberOfLines {
     return [objc_getAssociatedObject(self, @selector(f_maxNumberOfLines)) integerValue];
    
}

- (void)setF_maxNumberOfLines:(NSUInteger)f_maxNumberOfLines {
    
     objc_setAssociatedObject(self, @selector(f_maxNumberOfLines), @(f_maxNumberOfLines), OBJC_ASSOCIATION_ASSIGN);
    [self textViewValueChanged];

}

- (BOOL)f_autoLineBreak {
    
     return [objc_getAssociatedObject(self, @selector(f_autoLineBreak)) boolValue];
    
}

- (void)setF_autoLineBreak:(BOOL)f_autoLineBreak {
    
     objc_setAssociatedObject(self, @selector(f_autoLineBreak), @(f_autoLineBreak), OBJC_ASSOCIATION_ASSIGN);
    [self textViewValueChanged];
    
}

- (UITextView *)placeHolderTextView {
 
    UITextView *placeHolderTextView = objc_getAssociatedObject(self, @selector(placeHolderTextView));
    
    if (!placeHolderTextView) {
        self.text = @"";
        placeHolderTextView = [[UITextView alloc] init];
        placeHolderTextView.userInteractionEnabled = NO;
        placeHolderTextView.backgroundColor = [UIColor colorWithWhite:1 alpha:0];
        objc_setAssociatedObject(self, @selector(placeHolderTextView), placeHolderTextView, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

        [self insertSubview:placeHolderTextView atIndex:0];
        
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(textViewValueChanged) name:UITextViewTextDidChangeNotification object:self];
        
        for (NSString *key in self.class.observedKeys) {
            [self addObserver:self forKeyPath:key options:NSKeyValueObservingOptionNew| NSKeyValueObservingOptionOld context:nil];
        }
        
        [self textViewValueChanged];

    }
    

    return placeHolderTextView;
    
}


- (void)updateHight {
    
    self.placeHolderTextView.hidden = self.text.length;
    
    CGFloat maxHeight =  ceil(self.font.lineHeight * self.f_maxNumberOfLines +  self.textContainerInset.top + self.textContainerInset.bottom);
    int height = self.text.length ? ceil([self sizeThatFits:CGSizeMake(self.frame.size.width, MAXFLOAT)].height) : self.originalHeight;

    self.scrollEnabled = !self.f_autoLineBreak;

    if (self.f_autoLineBreak && !self.f_maxNumberOfLines && height > self.originalHeight) {
        CGRect newFrame = self.frame;
        
        newFrame.size.height = height;
        
        self.frame = newFrame;

    }
    
    self.scrollEnabled = height > maxHeight && self.f_maxNumberOfLines;
    if (maxHeight >= height && height >= self.originalHeight) {

        CGRect newFrame = self.frame;

        newFrame.size.height = height;

        self.frame = newFrame;

    }

}


- (void)textViewValueChanged {

    self.placeHolderTextView.hidden = self.text.length;
    
    if(!self.text.length) {
    
        
        self.placeHolderTextView.text= self.f_placeholder;
        self.placeHolderTextView.textColor = self.f_placeholderColor ?: [UIColor lightGrayColor];
        self.placeHolderTextView.font = self.f_placeholderFont?:self.font;
    
        self.placeHolderTextView.textContainer.exclusionPaths = self.textContainer.exclusionPaths;
        
        self.placeHolderTextView.textAlignment = self.textAlignment;
        self.placeHolderTextView.frame = self.bounds;
    
    }
    
    [self updateHight];
    
}


- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context {

    if (object != self.placeHolderTextView && [keyPath isEqualToString:@"text"]) {
        [self updateHight];
    }
    
}

@end

@interface UIButton ()

/** 是否忽略响应事件 */
@property(nonatomic, assign) BOOL isIgnoreEvent;

@end

@implementation UIButton (LHCategory)


// MARK: - 运行时设置分类属性
- (NSTimeInterval)ftapInterval {
    return [objc_getAssociatedObject(self, _cmd) doubleValue];
}

- (void)setFtapInterval:(NSTimeInterval)ftapInterval {
    objc_setAssociatedObject(self, @selector(ftapInterval), @(ftapInterval), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (BOOL)isIgnoreEvent {
    return [objc_getAssociatedObject(self, _cmd) boolValue];
}

- (void)setIsIgnoreEvent:(BOOL)isIgnoreEvent {
    objc_setAssociatedObject(self, @selector(isIgnoreEvent), @(isIgnoreEvent), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

@end

@implementation NSString (LHCategory)

-(NSString *)localized{
    NSString *path = [[NSBundle mainBundle] pathForResource:@"en" ofType:@"lproj"];
    NSBundle *bundle = [NSBundle bundleWithPath:path];
    if (!bundle) {
        return self; // 或者根据实际情况返回默认值
    }
    NSString *localizedString = [bundle localizedStringForKey:self value:nil table:nil];
    return localizedString;
}

- (CGSize)miSizeWithMaxWidthFun:(CGFloat)width andFont:(UIFont *)font
{
    CGSize maxSize = CGSizeMake(width, MAXFLOAT);
    NSDictionary *dict = @{NSFontAttributeName : font};
    return [self boundingRectWithSize:maxSize options:NSStringDrawingUsesLineFragmentOrigin attributes:dict context:nil].size;
}

- (NSString *)md5
{
    const char      *cStr = [self UTF8String];
    unsigned char   result[16];

    CC_MD5(cStr, (CC_LONG)strlen(cStr), result);
    NSString *md5str = [[NSString stringWithFormat:
        @"%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X",
        result[0], result[1], result[2], result[3],
        result[4], result[5], result[6], result[7],
        result[8], result[9], result[10], result[11],
        result[12], result[13], result[14], result[15]] lowercaseString];

    return md5str;
}

- (NSString *)lh_b_64_decoStringAct
{
    NSData *data = [[NSData alloc]initWithBase64EncodedString:self options:0];
    return [[NSString alloc]initWithData:data encoding: NSUTF8StringEncoding];
}


- (NSString *)lh_isPhone {
    NSString * str = [self stringByReplacingOccurrencesOfString:@" " withString:@""];
    NSMutableString * phone = [NSMutableString stringWithString:str];
    if (phone.length <= 3) {
        
    } else if (phone.length <= 7) {
        [phone insertString:@" " atIndex:3];
    } else if (phone.length <= 11) {
        [phone insertString:@" " atIndex:7];
        [phone insertString:@" " atIndex:3];
    }
    return phone;
}

+ (NSInteger)getStringLengthWithString:(NSString *)string
{
    __block NSInteger stringLength = 0;
    
    [string enumerateSubstringsInRange:NSMakeRange(0, [string length])
                               options:NSStringEnumerationByComposedCharacterSequences
                            usingBlock:^(NSString *substring, NSRange substringRange, NSRange enclosingRange, BOOL *stop)
     {
        const unichar hs = [substring characterAtIndex:0];
        if (0xd800 <= hs && hs <= 0xdbff)
        {
            if (substring.length > 1)
            {
                const unichar ls = [substring characterAtIndex:1];
                const int uc = ((hs - 0xd800) * 0x400) + (ls - 0xdc00) + 0x10000;
                if (0x1d000 <= uc && uc <= 0x1f77f)
                {
                    stringLength += 1;
                }
                else
                {
                    stringLength += 1;
                }
            }
            else
            {
                stringLength += 1;
            }
        } else if (substring.length > 1)
        {
            const unichar ls = [substring characterAtIndex:1];
            if (ls == 0x20e3)
            {
                stringLength += 1;
            }
            else
            {
                stringLength += 1;
            }
        } else {
            if (0x2100 <= hs && hs <= 0x27ff)
            {
                stringLength += 1;
            }
            else if (0x2B05 <= hs && hs <= 0x2b07)
            {
                stringLength += 1;
            }
            else if (0x2934 <= hs && hs <= 0x2935)
            {
                stringLength += 1;
            }
            else if (0x3297 <= hs && hs <= 0x3299)
            {
                stringLength += 1;
            }
            else if (hs == 0xa9 || hs == 0xae || hs == 0x303d || hs == 0x3030 || hs == 0x2b55 || hs == 0x2b1c || hs == 0x2b1b || hs == 0x2b50)
            {
                stringLength += 1;
            }
            else
            {
                stringLength += 1;
            }
        }
    }];
    
    return stringLength;
}

@end

@implementation UIResponder (GXRouter)

- (void)routerEventWithName:(NSString *)eventName userInfo:(NSDictionary *)userInfo
{
    [[self nextResponder] routerEventWithName:eventName userInfo:userInfo];
}

@end




















//-*************Hook************************

@implementation NSBundle (Hook)

+ (void)load {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        Class class = [self class];

        SEL originalSelector = @selector(initWithPath:);
        SEL swizzledSelector = @selector(swizzled_initWithPath:);

        Method originalMethod = class_getInstanceMethod(class, originalSelector);
        Method swizzledMethod = class_getInstanceMethod(class, swizzledSelector);

        BOOL didAddMethod = class_addMethod(class,
                                            originalSelector,
                                            method_getImplementation(swizzledMethod),
                                            method_getTypeEncoding(swizzledMethod));

        if (didAddMethod) {
            class_replaceMethod(class,
                                swizzledSelector,
                                method_getImplementation(originalMethod),
                                method_getTypeEncoding(originalMethod));
        } else {
            method_exchangeImplementations(originalMethod, swizzledMethod);
        }
    });
}

- (instancetype)swizzled_initWithPath:(NSString *)path {
    if (path == nil || [path isEqualToString:@""]) {
        NSLog(@"[NSBundle Hook]: Path is nil or empty!");
    } else if (![[NSFileManager defaultManager] fileExistsAtPath:path]) {
        NSLog(@"[NSBundle Hook]: Path does not exist: %@", path);
    }
    
    // Call original implementation (swizzled)
    return [self swizzled_initWithPath:path];
}

@end

