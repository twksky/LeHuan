//
//  GCPickerView.h
//  GCPublic
//
//  Created by Yufei on 2022/1/20.
//
//  时间选择

#import <UIKit/UIKit.h>

/*
 
 使用例子
 
 #warning ghx TEST
     
     //地区选择 二级/三级
     GCPickerView * picker = [GCPickerView showInViewC:nil withType:GCPickerViewTypeCityLevel3];
     [picker setTitle:@"测试选择"];
 
     [picker setCityWithProvice:@"福建" city:@"莆田" area:@"涵江区"];
 
     [picker setCityCompleteBlk:^(NSString * _Nonnull provice, NSString * _Nonnull city, NSString * _Nonnull area) {
         NSLog(@"city is ：%@-%@-%@",provice,city,area);
     }];
     
 //    //时间
     GCPickerView * picker = [GCPickerView showInViewC:nil withType:GCPickerViewTypeDate];
     [picker setTitle:@"测试选择"];
 //    NSString * currDateStr = @"1987-11-28";
 //    NSDateFormatter * formate = [[NSDateFormatter alloc] init];
 //    [formate setDateFormat:@"yyyy-MM-dd"];
 //    NSDate * currDate = [formate dateFromString:currDateStr];
 //    [picker setCurrDate:currDate];
 
     [picker setCurrDateStr:@"1987-11-28" formatter:@"yyyy-MM-dd"];
 
     [picker setDateCompleteBlk:^(NSDate * _Nonnull date, NSString * _Nonnull dateStr) {
 
     }];
     
     
 //    //自定义
     GCPickerView * picker = [GCPickerView showInViewC:nil withType:GCPickerViewTypeCus];
     [picker setTitle:@"测试选择"];

 //    [picker setCusPickerDataArr:@[@"444",@"5555",@"666"] showKeyName:nil unit:@"单位"];
 //    //设置默认
 //    [picker setCusPickerCurrData:@"666"];

     //自定义类型
     NSArray * showListArr = @[
         @{@"name":@"11",@"value":@"1111"},
         @{@"name":@"22",@"value":@"2222"},
         @{@"name":@"33",@"value":@"3333"}];
     [picker setCusPickerDataArr:showListArr showKeyName:@"name" unit:@"单位"];
     [picker setCusPickerCurrData:@{@"name":@"22",@"value":@"2222"}];

     [picker setCusPickCompleteBlk:^(NSString * _Nonnull str, id  _Nonnull data) {
         
     }];
     return;
 
 */


NS_ASSUME_NONNULL_BEGIN

typedef enum : NSUInteger {
    GCPickerViewTypeDate, //时间
    GCPickerViewTypeCityLevel2, //区域  读取本地的配置文件 二级
    GCPickerViewTypeCityLevel3, //区域  读取本地的配置文件 三级
    GCPickerViewTypeCus,  //自定数据  要自己传数据进去
} GCPickerViewType;


@interface QX9_GCPickerView_MY7 : UIView

/// 确定后 自动消失，default YES
@property (nonatomic, assign) BOOL sureDismiss;

- (id)init __attribute__((unavailable("init not available, call showInView instead")));
- (id)new __attribute__((unavailable("new not available, call showInView instead")));

/// 显示pop视图
/// @param showVc 显示的界面
/// @param type 显示类型
+ (instancetype)showInViewC:(nullable UIViewController *)showVc withType:(GCPickerViewType)type;


/// 设置标题
/// @param title 标题
- (void)setTitle:(NSString *)title;

/// 设置右边完成按钮标题
/// @param title 标题
- (void)setFinishBtnTitle:(NSString *)title;

#pragma mark- 时间类型

/// 设置时间区间
/// @param maxDate 最大时间
/// @param minDate 最小时间
- (void)setMaxDate:(NSDate *)maxDate minDate:(NSDate *)minDate;

/// 设置初始化时间
/// @param date 初始时间
- (void)setCurrDate:(NSDate *)date;
/// 设置初始化时间
/// @param dateStr 初始时间 字符串
/// @param formatter 时间格式
- (void)setCurrDateStr:(NSString *)dateStr formatter:(NSString *)formatter;


#pragma mark- 自定义类型
/// 自定义picker数据 GCPickerViewTypeCus 有效
/// @param pickerArr 数据【自定义类型 或者 String 数组】
/// @param showKeyName 自定义类型 显示字段的，key 【有key默认为自定义类型】
/// @param unit 显示末尾追加的单位
- (void)setCusPickerDataArr:(NSMutableArray *)pickerArr showKeyName:(NSString *)showKeyName unit:(NSString *)unit;

/// 设置当前显示
/// @param data 当前显示
- (void)setCusPickerCurrData:(id)data;

#pragma mark- 地区类型

/// 设置当前显示的默认城市
/// @param provice 省
/// @param city 市
/// @param area 区/县城
- (void)setCityWithProvice:(NSString *)provice city:(NSString *)city area:(NSString *)area;


#pragma mark- Other
/// 手动隐藏
- (void)dismiss;


/// 日期回调
@property (nonatomic, copy) void(^dateCompleteBlk)(NSDate * date, NSString * dateStr);

/// 自定义选择回调
@property (nonatomic, copy) void(^cusPickCompleteBlk)(NSString * str, id data);

/// 城市选择回调
@property (nonatomic, copy) void(^cityCompleteBlk)(NSString * provice, NSString * city, NSString * area);


@end

NS_ASSUME_NONNULL_END
