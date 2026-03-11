//
//  GCPickerView.m
//  GCPublic
//
//  Created by Yufei on 2022/1/20.
//

#import "QX9_GCPickerView_MY7.h"
#import "QX9_GCCustomPopView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCModuleService.h>
#import "AttributedStringCommon.h"

@interface QX9_GCPickerView_MY7 ()<UIPickerViewDataSource,UIPickerViewDelegate,UITextFieldDelegate>


/// 弹窗view
@property (nonatomic, weak) QX9_GCCustomPopView_MY7 * popView;

/// 显示视图
@property (nonatomic, strong) UIViewController * showFromVC;

/// 标题
@property (nonatomic, strong) UILabel * titleLab;

/// 完成按钮
@property (nonatomic, strong) UIButton * completeBtn;

/// 取消按钮
@property (nonatomic, strong) UIButton * cancelBtn;

/// 自定义选择器
@property (nonatomic, strong) UIPickerView *pickerView;

/// 时间选择器
@property (nonatomic, strong) UIDatePicker * pickerDate;

/// 显示类型
@property (nonatomic, assign) GCPickerViewType type;


/// 自定义数据使用[一维数组]
@property (nonatomic, strong) NSMutableArray * pickerArray;
/// 自定义类型显示的字段key
@property (nonatomic, copy) NSString * showKeyName;
/// 末尾单位
@property (nonatomic, copy) NSString * unit;


// 城市选择器多级联动的数据
/// 分级查询值的key
@property (nonatomic, strong) NSArray <NSString *> * cityKeys;
/** 省 **/
@property (strong,nonatomic)NSArray *provinceList;
/** 市 **/
@property (strong,nonatomic)NSArray *cityList;
/** 区 **/
@property (strong,nonatomic)NSArray *areaList;
/** 第一级选中的下标 **/
@property (assign, nonatomic)NSInteger selectOneRow;
/** 第二级选中的下标 **/
@property (assign, nonatomic)NSInteger selectTwoRow;
/** 第三级选中的下标 **/
@property (assign, nonatomic)NSInteger selectThreeRow;

@end

@implementation QX9_GCPickerView_MY7

+ (instancetype)showInViewC:(nullable UIViewController *)showVc withType:(GCPickerViewType)type {
    
    QX9_GCPickerView_MY7 * showView = [[QX9_GCPickerView_MY7 alloc] initUniqueInstanceWithType:type];
    showView.sureDismiss = YES;
    QX9_GCCustomPopView_MY7 *popView = [QX9_GCCustomPopView_MY7 popViewWithContainer:showView];
    
    __weak typeof(showView) weakShowView = showView;
    [popView dismissCompleteWithBlk:^{
        
        if ([QX9_GCCustomPopView_MY7 getCurrentVC].navigationController.viewControllers.count == 1 && ![weakShowView.showFromVC isKindOfClass:[UIWindow class]]) {
            [QX9_GCCustomPopView_MY7 getTabBarVC].tabBar.hidden = NO;
        }
    }];
    
    if (!showVc) {
        UIWindow * window = [UIApplication sharedApplication].delegate.window;
        [popView showToView:window];
        showView.showFromVC = (UIViewController *)window;
    } else {
        
        [popView showToView:showVc.view];
        //tab 视图 隐藏
        if ([QX9_GCCustomPopView_MY7 getCurrentVC].navigationController.viewControllers.count == 1 && ![weakShowView.showFromVC isKindOfClass:[UIWindow class]]) {
            [QX9_GCCustomPopView_MY7 getTabBarVC].tabBar.hidden = YES;
        }
        
    }
    showView.popView =  popView;
    
    return showView;
}

/// 设置标题
/// @param title 标题
- (void)setTitle:(NSString *)title {
    self.titleLab.text = title;
}
/// 设置右边完成按钮标题
/// @param title 标题
- (void)setFinishBtnTitle:(NSString *)title{
    [self.completeBtn setTitle:title forState:0];
}

#pragma mark- 时间类型

/// 设置时间区间
/// @param maxDate 最大时间
/// @param minDate 最小时间
- (void)setMaxDate:(NSDate *)maxDate minDate:(NSDate *)minDate {
    self.pickerDate.minimumDate = minDate;
    self.pickerDate.maximumDate = maxDate;
}

/// 设置初始化时间
/// @param date 初始时间
- (void)setCurrDate:(NSDate *)date {
    [self.pickerDate setDate:date animated:YES];
}
/// 设置初始化时间
/// @param dateStr 初始时间 字符串
/// @param formatter 时间格式
- (void)setCurrDateStr:(NSString *)dateStr formatter:(NSString *)formatter {
    NSDateFormatter * formate = [[NSDateFormatter alloc] init];
    [formate setDateFormat:formatter];
    NSDate * currDate = [formate dateFromString:dateStr];
    
    [self.pickerDate setDate:currDate animated:YES];
}

#pragma mark- 自定义类型
/// 自定义picker数据 GCPickerViewTypeCus 有效
/// @param pickerArr 数据【自定义类型 或者 String 数组】
/// @param showKeyName 自定义类型 显示字段的，key
/// @param unit 显示末尾追加的单位
- (void)setCusPickerDataArr:(NSMutableArray *)pickerArr showKeyName:(NSString *)showKeyName unit:(NSString *)unit {
    if (self.type == GCPickerViewTypeCus) {
        self.pickerArray = pickerArr;
        self.showKeyName = showKeyName;
        self.unit = unit;
        [self.pickerView reloadAllComponents];
    }
    
}

/// 设置当前显示
/// @param data 当前显示
- (void)setCusPickerCurrData:(id)data {
    NSInteger currIndex = 0;
    if ([data isKindOfClass:[NSString class]]) {
        NSString * currData = (NSString *)data;
        currIndex = [self.pickerArray indexOfObject:currData];
        if (currIndex == NSNotFound) {
            currIndex = 0;
        }
    } else {
        if (self.showKeyName.length) {
            NSString * currDataShowStr = [data valueForKey:self.showKeyName];
            NSPredicate * pre = [NSPredicate predicateWithFormat:@"%K = %@",self.showKeyName,currDataShowStr];
            
            NSArray * resultArr = [self.pickerArray filteredArrayUsingPredicate:pre];
            BOOL hasData = resultArr.count?YES:NO;
            if (hasData) {
                id currData = [resultArr firstObject];
                currIndex = [self.pickerArray indexOfObject:currData];
                if (currIndex == NSNotFound) {
                    currIndex = 0;
                }
            }
        }
    }
    [self.pickerView selectRow:currIndex inComponent:0 animated:YES];
    [self pickerView:self.pickerView didSelectRow:currIndex inComponent:0];
}

#pragma mark- 地区类型
/// 设置当前显示的默认城市
/// @param provice 省
/// @param city 市
/// @param area 区/县城
- (void)setCityWithProvice:(NSString *)provice city:(NSString *)city area:(NSString *)area {
    
    NSString * keyProvice = (self.cityKeys.count > 0)?self.cityKeys[0]:nil;
    NSString * keyCity = (self.cityKeys.count > 1)?self.cityKeys[1]:nil;
    NSString * keyArea = (self.cityKeys.count > 2)?self.cityKeys[2]:nil;
    
    //省
    if (keyProvice.length && provice.length) {
        NSPredicate * preProvice = [NSPredicate predicateWithFormat:@"%K = %@",keyProvice,provice];
        
        NSArray * resultArr = [self.provinceList filteredArrayUsingPredicate:preProvice];
        BOOL hasData = resultArr.count?YES:NO;
        if (hasData) {
            id currData = [resultArr firstObject];
            NSInteger proviceIndex = [self.provinceList indexOfObject:currData];
            if (proviceIndex == NSNotFound) {
                proviceIndex = 0;
            }
            [self.pickerView selectRow:proviceIndex inComponent:0 animated:YES];
            [self pickerView:self.pickerView didSelectRow:proviceIndex inComponent:0];
            
            //市
            if (city.length) {
                NSPredicate * preCity = keyCity.length?
                [NSPredicate predicateWithFormat:@"%K = %@",keyCity,city]:
                [NSPredicate predicateWithFormat:@"SELF == %@",city];
                
                NSArray * resultArr = [self.cityList filteredArrayUsingPredicate:preCity];
                BOOL hasData = resultArr.count?YES:NO;
                if (hasData) {
                    id currData = [resultArr firstObject];
                    NSInteger cityIndex = [self.cityList indexOfObject:currData];
                    if (cityIndex == NSNotFound) {
                        cityIndex = 0;
                    }
                    [self.pickerView selectRow:cityIndex inComponent:1 animated:YES];
                    [self pickerView:self.pickerView didSelectRow:cityIndex inComponent:1];
                    
                }
                
                //区
                if (area.length) {
                    NSPredicate * preArea = keyArea.length?
                    [NSPredicate predicateWithFormat:@"%K = %@",keyArea,city]:
                    [NSPredicate predicateWithFormat:@"SELF == %@",area];
                    
                    NSArray * resultArr = [self.areaList filteredArrayUsingPredicate:preArea];
                    BOOL hasData = resultArr.count?YES:NO;
                    if (hasData) {
                        id currData = [resultArr firstObject];
                        NSInteger areaIndex = [self.areaList indexOfObject:currData];
                        if (areaIndex == NSNotFound) {
                            areaIndex = 0;
                        }
                        [self.pickerView selectRow:areaIndex inComponent:2 animated:YES];
                        
                    }
                }
            }
            
        }
    }
    
}


#pragma mark- CityData
/**
 *  读取城市文件
 */
- (void)getCityListJSON{

    NSBundle *bundle = [GCModuleService assetsBundle]; //[NSBundle mainBundle]

    NSString * path = nil;
    if (self.type == GCPickerViewTypeCityLevel2) {
        self.cityKeys = @[@"state",@""];
        path = [bundle pathForResource:@"city" ofType:@"plist"]; //两级
      
       
    } else {
        self.cityKeys = @[@"state",@"city",@""];
        path = [bundle pathForResource:@"area" ofType:@"plist"]; //三级
    }
    NSMutableArray * provinceList = [[NSMutableArray alloc] initWithContentsOfFile:path];
    self.provinceList = provinceList;
    
}
- (void)getCitydate:(NSInteger)row{

    NSMutableArray *cityList = [[NSMutableArray alloc] init];
    for (NSArray *cityArr in self.provinceList[row][@"cities"]) {
        [cityList addObject:cityArr];
    }
    self.cityList = cityList;
    
    
}
- (void)getAreaDate:(NSInteger)row{
    
    NSMutableArray *areaList = [[NSMutableArray alloc] init];
    for (NSArray *cityDict in self.cityList[row][@"areas"]) {
        [areaList addObject:cityDict];
    }
    self.areaList = areaList;
    
}

- (NSString *)valueInArr:(NSArray *)arr index:(NSInteger)index {
    int keyIndex = 0;
    if (arr == self.provinceList) {
        keyIndex = 0;
    }
    if (arr == self.cityList) {
        keyIndex = 1;
    }
    if (arr == self.areaList) {
        keyIndex = 2;
    }
    return  (self.cityKeys[keyIndex].length)?
    arr[index][self.cityKeys[keyIndex]]:
    arr[index];
}

- (void)dismiss {
    [self.popView dismiss];
}


#pragma mark- init
-(instancetype)initUniqueInstanceWithType:(GCPickerViewType)type {
    self = [super init];
    self.type = type;
    self.frame = CGRectMake(0, 0, Screen_W,Screen_W);
    self.backgroundColor = [UIColor whiteColor];
    self.layer.cornerRadius = 10;
    self.clipsToBounds = YES;
    
   
    [self setupView];
    if (type == GCPickerViewTypeCityLevel2 || type == GCPickerViewTypeCityLevel3) {
        [self getCityListJSON];
        [self getCitydate:0];// 默认显示数据
        
        if (type == GCPickerViewTypeCityLevel3) {
            [self getAreaDate:0];
        }
        [self.pickerView reloadAllComponents];
    }
    
    return self;
}

#pragma mark UI
- (void)setupView {
    
    [self addSubview:self.completeBtn];
    [self.completeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(16);
        make.right.offset(-16);
        make.width.mas_equalTo(50);
        make.height.mas_equalTo(30);
    }];
    
    [self addSubview:self.titleLab];
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.completeBtn);
        make.centerX.offset(0);
        make.width.mas_equalTo(@(Screen_W - 50*2 - 16*2 - 16*2));
        make.height.mas_equalTo(30);
    }];
    
    UIView * previousView = nil;
    if (self.type == GCPickerViewTypeDate) {
        
        [self addSubview:self.pickerDate];
        [self.pickerDate mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.completeBtn.mas_bottom).offset(20);
            make.left.right.offset(0);
            make.height.mas_equalTo(188);
        }];
        previousView = self.pickerDate;
        
    } else if (self.type == GCPickerViewTypeCus) {
        
        [self addSubview:self.pickerView];
        [self.pickerView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.completeBtn.mas_bottom).offset(20);
            make.left.right.offset(0);
            make.height.mas_equalTo(188);
        }];
        previousView = self.pickerView;
    } else if (self.type == GCPickerViewTypeCityLevel2 || self.type == GCPickerViewTypeCityLevel3) {
        
        [self addSubview:self.pickerView];
        [self.pickerView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.completeBtn.mas_bottom).offset(20);
            make.left.right.offset(0);
            make.height.mas_equalTo(188);
        }];
        previousView = self.pickerView;
    } else {
        [self addSubview:self.pickerView];
        [self.pickerView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.completeBtn.mas_bottom).offset(20);
            make.left.right.offset(0);
            make.height.mas_equalTo(188);
        }];
        previousView = self.pickerView;
    }
    
    [self addSubview:self.cancelBtn];
    [self.cancelBtn mas_makeConstraints:^(MASConstraintMaker *make) {
    
        make.top.equalTo(previousView.mas_bottom).offset(26);
        make.left.offset(16);
        make.right.offset(-16);
        make.height.mas_equalTo(50);
        make.bottom.offset(- 10 - SafeArea_H);
    }];
    
    
}

#pragma mark UIPickerView Delegate
-(NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView{
    if (self.type == GCPickerViewTypeCityLevel2) {
        return 2;
    }
    if ( self.type == GCPickerViewTypeCityLevel3) {
        return 3;
    }
    return 1;
}
-(NSInteger) pickerView:(UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component{
    if (self.type == GCPickerViewTypeCityLevel2 || self.type == GCPickerViewTypeCityLevel3) {
        if (component == 0) {
            return self.provinceList.count;
        }else if (component == 1){
            return self.cityList.count;
        }else if (component == 2){
            return self.areaList.count;
        }
    }
    
    return [self.pickerArray count];
}


- (UIView *)pickerView:(UIPickerView *)pickerView viewForRow:(NSInteger)row forComponent:(NSInteger)component reusingView:(nullable UIView *)view
{
    UILabel *pickLabel = (UILabel *)view;
    if(!pickLabel){
        pickLabel = [[UILabel alloc] init];
        pickLabel.minimumScaleFactor = 8;
        pickLabel.adjustsFontSizeToFitWidth = YES;
        pickLabel.textColor = UIColor.blackColor;
        pickLabel.textAlignment = NSTextAlignmentCenter;
        
    }
    pickLabel.text = [self pickerView:pickerView titleForRow:row forComponent:component];
    
    return pickLabel;
}




-(NSString*) pickerView:(UIPickerView *)pickerView titleForRow:(NSInteger)row forComponent:(NSInteger)component{
    if (self.type == GCPickerViewTypeCityLevel2 || self.type == GCPickerViewTypeCityLevel3) {
        if (component == 0) {
            return [self valueInArr:self.provinceList index:row];
        }
        if (component == 1){
            return [self valueInArr:self.cityList index:row];
        }
        if (component == 2){
            return [self valueInArr:self.areaList index:row];
        }
    }
    //自定义数据
    if (self.showKeyName.length) {
        
        return [NSString stringWithFormat:@"%@%@",[self.pickerArray objectAtIndex:row][self.showKeyName],self.unit.length?self.unit:@""];
    }
    //String数据
    return [NSString stringWithFormat:@"%@%@",[self.pickerArray objectAtIndex:row],self.unit.length?self.unit:@""];;
}


- (void)pickerView:(UIPickerView *)pickerView didSelectRow:(NSInteger)row inComponent:(NSInteger)component{
    if (self.type == GCPickerViewTypeCityLevel2 || self.type == GCPickerViewTypeCityLevel3) {
        
        static NSInteger oneRow = 0;
        static NSInteger tweRow = 0;
        static NSInteger threeRow = 0;
        if (component == 0) {
            self.selectOneRow = row;
            [self getCitydate:row];
            [pickerView reloadComponent:1];
            [pickerView selectRow:0 inComponent:1 animated:YES];
            
            if (self.type == GCPickerViewTypeCityLevel3) {
                [self getAreaDate:0];
                [pickerView reloadComponent:2];
                [pickerView selectRow:0 inComponent:2 animated:YES];
            }
           
            oneRow = row;
            tweRow = 0;
            threeRow = 0;
            
        }
        if (component == 1){
            
            self.selectTwoRow = row;
            
            if (self.type == GCPickerViewTypeCityLevel3) {
                [self getAreaDate:row];
                [pickerView reloadComponent:2];
                [pickerView selectRow:0 inComponent:2 animated:YES];
            }
            
            tweRow = row;
            threeRow = 0;
        }
        if (component == 2){
            
            self.selectThreeRow = row;
            threeRow = row;
        }
        NSMutableString *regionAddress = [[NSMutableString alloc] init];
        if (oneRow > 0) {
            [regionAddress appendFormat:@"%@省",[self valueInArr:self.provinceList index:self.selectOneRow]];
            
        }
        if (tweRow >= 0 && self.cityList.count > tweRow){
            
            [regionAddress appendFormat:@"%@市",[self valueInArr:self.cityList index:self.selectTwoRow]];
        }
        if (threeRow >= 0 && self.areaList.count > threeRow){
            [regionAddress appendFormat:@"%@",[self valueInArr:self.areaList index:self.selectThreeRow]];
        }
    } else {
        
        self.selectOneRow = row;
    }
}

#pragma mark- Event
- (void)completeAction {
#warning !!!!! bugly 存在数组越界
    if (self.type == GCPickerViewTypeDate) {
        
        NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
        [dateFormatter setDateFormat:@"yyyy-MM-dd"];
        NSString *destDateString = [dateFormatter stringFromDate:self.pickerDate.date];
        
        !self.dateCompleteBlk?:self.dateCompleteBlk(self.pickerDate.date,destDateString);
        
        if (self.sureDismiss) {
            [self dismiss];
        }
        return;
    }
    if (self.type == GCPickerViewTypeCus) {
       
        NSString * value = nil;
        id originData = nil;
        if (self.showKeyName.length) {
            
            value = [self.pickerArray objectAtIndex:self.selectOneRow][self.showKeyName];
            originData = [self.pickerArray objectAtIndex:self.selectOneRow];
        } else {
            value = self.pickerArray[self.selectOneRow];
            originData = nil;
        }
        
        !self.cusPickCompleteBlk?:self.cusPickCompleteBlk(value, originData);
        if (self.sureDismiss) {
            [self dismiss];
        }
        return;
    }
    if (self.type == GCPickerViewTypeCityLevel2 || self.type == GCPickerViewTypeCityLevel3) {
        
        NSString * provice = nil;
        NSString * city = nil;
        NSString * area = nil;
        
        if (self.selectOneRow >= 0 && self.provinceList.count > self.selectOneRow) {
            provice = [self valueInArr:self.provinceList index:self.selectOneRow];
        }
        if (self.selectTwoRow >= 0 && self.cityList.count > self.selectTwoRow){
            
            city = [self valueInArr:self.cityList index:self.selectTwoRow];

        }
        if (self.selectThreeRow >= 0 && self.areaList.count > self.selectThreeRow){
            
            area = [self valueInArr:self.areaList index:self.selectThreeRow];
        }
        
        !self.cityCompleteBlk?:self.cityCompleteBlk(provice,city,area);
        
        if (self.sureDismiss) {
            [self dismiss];
        }
        return;
    }
    
}
- (void)cancelAction {
    [self dismiss];
}
#pragma mark- UIDatePicker
//- (void)datePickerDateChanged:(UIDatePicker *)picker {
//    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
//    [dateFormatter setDateFormat:@"yyyy-MM-dd"];
//    NSString *destDateString = [dateFormatter stringFromDate:picker.date];
////    NSLog(@"Selected date=%@",destDateString);
////    dateStr = destDateString;
//}


#pragma mark- Getting
- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.textColor = GCColor_Text4;
        _titleLab.font = GCFont_Regular(14);
        _titleLab.textAlignment = NSTextAlignmentCenter;
        _titleLab.numberOfLines = 1;
    }
    return _titleLab;
}


- (UIButton *)completeBtn {
    if (!_completeBtn) {
        _completeBtn = [UIButton new];
        _completeBtn.backgroundColor = GCColor_Red;
        [_completeBtn setTitle:@"完成" forState:UIControlStateNormal];
        [_completeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_completeBtn addTarget:self action:@selector(completeAction)  forControlEvents:UIControlEventTouchUpInside];
        
        _completeBtn.titleLabel.font = GCFont_Regular(14);
        _completeBtn.layer.cornerRadius = 8;
        _completeBtn.clipsToBounds = YES;
    }
    return _completeBtn;
}


- (UIButton *)cancelBtn {
    if (!_cancelBtn) {
        _cancelBtn = [UIButton new];
        _cancelBtn.backgroundColor = GCColor_Background;
        [_cancelBtn setTitle:@"取消" forState:UIControlStateNormal];
        [_cancelBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
        [_cancelBtn addTarget:self action:@selector(cancelAction)  forControlEvents:UIControlEventTouchUpInside];
        
        _cancelBtn.titleLabel.font = GCFont_Regular(16);
        _cancelBtn.layer.cornerRadius = 8;
        _cancelBtn.clipsToBounds = YES;
    }
    return _cancelBtn;
}


- (NSMutableArray *)pickerArray {
    if (!_pickerArray) {
        _pickerArray = [NSMutableArray array];
    }
    return _pickerArray;
}

- (UIDatePicker *)pickerDate {
    if (!_pickerDate) {
        _pickerDate = [[UIDatePicker alloc] init];
        [_pickerDate sizeToFit];
        _pickerDate.autoresizingMask = (UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight);
        //        [_pickerDate addTarget:self action:@selector(datePickerDateChanged:) forControlEvents:UIControlEventValueChanged];
        _pickerDate.datePickerMode = UIDatePickerModeDate;
        
        NSLocale *locale = [[NSLocale alloc]initWithLocaleIdentifier:@"zh_CN"];
        _pickerDate.locale = locale;
        
        if (@available(iOS 14.0, *)) {
            _pickerDate.preferredDatePickerStyle = UIDatePickerStyleWheels;
        }
    }
    return _pickerDate;
}

- (UIPickerView *)pickerView {
    if (!_pickerView) {
        _pickerView = [[UIPickerView alloc] init];
        [_pickerView sizeToFit];
        _pickerView.autoresizingMask = (UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight);
        _pickerView.delegate = self;
        _pickerView.dataSource = self;
        _pickerView.showsSelectionIndicator = YES;
    }
    return _pickerView;
}
@end
