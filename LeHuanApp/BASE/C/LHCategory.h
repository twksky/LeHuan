//
//  LHCategory.h
//  LeHuanApp
//
//  Created by twksky on 2024/12/19.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

@interface LHCategory : NSObject

@end

@interface UIView (LHCategory)

@property (nonatomic, assign)IBInspectable CGFloat borderWidth;

@property (nonatomic, strong)IBInspectable UIColor *borderColor;

@property (nonatomic, assign)IBInspectable CGFloat corner;

@property (nonatomic, assign)IBInspectable CGFloat cornerTop;
//
@property(nonatomic, assign) CGFloat    x;
@property(nonatomic, assign) CGFloat    y;
@property(nonatomic, assign) CGFloat    w;
@property(nonatomic, assign) CGFloat    h;
@property(nonatomic, assign) CGFloat    cx;
@property(nonatomic, assign) CGFloat    cy;
//
@property(nonatomic) CGFloat left;

@property(nonatomic) CGFloat top;

@property(nonatomic) CGFloat right;

@property(nonatomic) CGFloat bottom;

@property(nonatomic) CGSize size;

- (void)hiddenmsg;
- (void)showmsg:(NSString *)msg;
- (void)showmsginsist:(NSString *)msg;
- (void)showwaiting;

@end

@interface NSDate (LHCategory)
+ (NSCalendar *)currentCalendar;

- (NSString *)miStringToDateStyleFunc:(NSDateFormatterStyle)dateStyle timeStyle:(NSDateFormatterStyle)timeStyle;
- (NSString *)stringWithFormat:(NSString *)format;

- (BOOL)isToday;
- (BOOL)isYesterday;

- (BOOL)isSameWeekAsDate:(NSDate *)aDate;
- (BOOL)isThisWeek;

- (BOOL)isSameMonthAsDate:(NSDate *)aDate;
- (BOOL)isThisMonth;
- (BOOL)isNextMonth;
- (BOOL)isLastMonth;

- (BOOL)isSameYearAsDate:(NSDate *)aDate;
- (BOOL)isThisYear;

// Decomposing dates
@property (readonly) int  nearestHour;
@property (readonly) int  hour;
@property (readonly) int  minute;
@property (readonly) int  seconds;
@property (readonly) int  day;
@property (readonly) int  month;
@property (readonly) int  week;
@property (readonly) int  weekday;
@property (readonly) int  nthWeekday;
@property (readonly) int  year;
@end

@interface NSObject (LHCategory)



@end

@interface UIDevice (LHCategory)
+ (CGFloat)ofSafeAreaTopHeight;
+ (CGFloat)ofSafeAreaBottomHeight;
+ (CGFloat)ofSafeAreaTop;

@end

@interface UILabel (LHCategory)

@end

@interface UIImage (LHCategory)

@end

@interface UITableViewCell (LHCategory)
- (void)lh_none_line;
- (void)lh_cell_line;
@end

@interface UIScrollView (LHCategory)

-(void)fmakeF:(void (^)(void))rB load:(void (^)(void))mB;

-(void)fendingF;

@end

@interface UITableView (LHCategory)

- (void)scrollToBottomWithAnimated:(BOOL)animated;

@end

@interface UITextField (LHCategory)
- (instancetype)noInputAccessoryView;
- (instancetype)init;
- (void)awakeFromNib;
@end

@interface UITextView (LHCategory)
-(void)f_LeftplaceFunc:(NSString *)string color:(UIColor *)color;
- (instancetype)noInputAccessoryView;
- (instancetype)init;
//- (instancetype)initWithFrame:(CGRect)frame;
- (void)awakeFromNib;
@property (nonatomic,copy) NSString *f_placeholder;

@property (nonatomic,copy) UIColor *f_placeholderColor;

@property (nonatomic,strong) UIFont *f_placeholderFont;

@property (nonatomic,assign) NSUInteger f_maxNumberOfLines;

@property (nonatomic,assign) BOOL f_autoLineBreak;
@end

@interface UIButton (LHCategory)

/** 点击时间间隔: 单位（秒） */
@property (nonatomic, assign) NSTimeInterval ftapInterval;

@end

@interface NSString (LHCategory)

-(NSString *)localized;

- (NSString *)lh_isPhone;

//字符串扩张！很有用
- (CGSize)miSizeWithMaxWidthFun:(CGFloat)width andFont:(UIFont *)font;

- (NSString *)md5;

- (NSString *)lh_b_64_decoStringAct;

+ (NSInteger)getStringLengthWithString:(NSString *)string;

@end

@interface UIResponder (GXRouter)

// router message and the responder who you want will respond this method
- (void)routerEventWithName:(NSString *)eventName userInfo:(NSDictionary *)userInfo;

@end
