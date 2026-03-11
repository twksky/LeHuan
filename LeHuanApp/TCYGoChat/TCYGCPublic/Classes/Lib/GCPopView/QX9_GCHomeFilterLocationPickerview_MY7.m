//
//  GCHomeFilterLocationPickerview.m
//  GCPublic
//
//  Created by pst on 2022/2/12.
//

#import "QX9_GCHomeFilterLocationPickerview_MY7.h"
#import "GCDefines_UI.h"

@interface QX9_GCHomeFilterLocationPickerview_MY7 ()<UIPickerViewDataSource,UIPickerViewDelegate>
/** 选择器 */
@property (nonatomic, strong) UIPickerView *pickerView;
/** provinceArr */
@property (nonatomic, strong) NSMutableArray *provinceArr;
/** cityArr */
@property (nonatomic, strong) NSMutableArray *cityArr;

@end
@implementation QX9_GCHomeFilterLocationPickerview_MY7

/**
 *  自定义初始化
 *  frame：frame
 *  selectString：选择的数据；
 */
- (instancetype)initWithFrame:(CGRect)frame province:(NSString *)province city:(NSString *)city{
    self = [super initWithFrame:frame];
    if (self) {
        self.province = province;
        self.city = city;
        [self configSubviews];
    }
    return self;
}
#pragma mark -- UI

-(void)configSubviews{
    [self setDefaultSelectIndex];
}
#pragma mark -- lazy
// 选择器
-(UIPickerView *)pickerView{
    if (!_pickerView) {
        _pickerView = [UIPickerView new];
        _pickerView.frame = self.bounds;
        _pickerView.dataSource = self;
        _pickerView.delegate = self;
        [self addSubview:_pickerView];
    }
    return _pickerView;
}
- (NSMutableArray *)provinceArr {
    if (!_provinceArr) {
        _provinceArr = [[NSMutableArray alloc] init];
    }
    return _provinceArr;
}
- (NSMutableArray *)cityArr {
    if (!_cityArr) {
        _cityArr = [[NSMutableArray alloc] init];
    }
    return _cityArr;
}
#pragma mark -- action

// 设置默认选中
-(void)setDefaultSelectIndex{
    [self getProvince];// 获取省份
    if ([self.province isEqualToString:@"不限"]) {
        [self getCitydateWithProvinceRow:0];// 获取城市
        [self.pickerView selectRow:0 inComponent:0 animated:NO];
    }
    else{
        for (int i = 0; i < self.provinceArr.count; i ++) {
            NSDictionary *dic = self.provinceArr[i];
            NSString *name = dic[@"state"];
//            [self.pickerView selectRow:i inComponent:0 animated:NO];
            if ([name isEqualToString:self.province]) {
                [self getCitydateWithProvinceRow:i];
                for (int j = 0; j < self.cityArr.count; j ++) {
                    NSString *city = self.cityArr[j];
                    if ([city isEqualToString:self.city]) {
                        [self.pickerView selectRow:i inComponent:0 animated:NO];
                        [self.pickerView selectRow:j inComponent:1 animated:NO];
                        break;
                    }
                }
                break;
            }
        }
        
    }
}
// 获取省份
-(void)getProvince{
    NSBundle *bundle = [GCModuleService assetsBundle]; //[NSBundle mainBundle]
    NSString *path = [bundle pathForResource:@"city" ofType:@"plist"];
    NSMutableArray * provinceList = [[NSMutableArray alloc] initWithContentsOfFile:path];
    NSDictionary *dic = @{@"state":@"不限",@"cities":@[@"不限"]};
    [provinceList insertObject:dic atIndex:0];
    self.provinceArr = provinceList;
}
// 获取城市
- (void)getCitydateWithProvinceRow:(NSInteger)row{
    NSMutableArray *cityList = [[NSMutableArray alloc] init];
    for (NSString *city in self.provinceArr[row][@"cities"]) {
        [cityList addObject:city];
    }
    NSString *name = [cityList firstObject];
    if (![self isMunicipalityWithCity:name] && ![name isEqualToString:@"不限"]) {
        [cityList insertObject:@"不限" atIndex:0];
    }
    self.cityArr = cityList;
}
// 是否是直辖市
-(BOOL)isMunicipalityWithCity:(NSString *)city{
    NSMutableArray *municipalityArr = [NSMutableArray arrayWithArray:@[@"北京",@"天津",@"上海",@"重庆",]];
    if ([municipalityArr containsObject:city]) {
        return YES;
    }
    else{
        return NO;
    }
}
#pragma mark -- UIPickerViewDataSource,UIPickerViewDelegate

//显示列
- (NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView {
    return 2;
}
//每列显示行
- (NSInteger)pickerView:(UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component {
    if (component == 0) {
        return self.provinceArr.count;
    }
    else if (component == 1){
        return self.cityArr.count;
    }
    return 0;
}
// 每列宽
- (CGFloat)pickerView:(UIPickerView *)pickerView widthForComponent:(NSInteger)component{
    CGFloat width = Screen_W/2.0;
    return width;
}
// 每行高
- (CGFloat)pickerView:(UIPickerView *)pickerView rowHeightForComponent:(NSInteger)component{
    return 34;
}
- (NSString *)pickerView:(UIPickerView *)pickerView titleForRow:(NSInteger)row forComponent:(NSInteger)component
{
    if (component == 0) {
        NSDictionary *dic = self.provinceArr[row];
        NSString *name = dic[@"state"];
        return name;
    }
    else{
        NSString *name = self.cityArr[row];
        return name;
    }
    
}
- (void)pickerView:(UIPickerView *)pickerView didSelectRow:(NSInteger)row inComponent:(NSInteger)component{
    if (component == 0) {
        [self getCitydateWithProvinceRow:row];
        NSDictionary *dic = self.provinceArr[row];
        NSString *name = dic[@"state"];
        self.province = name;
        self.city = [self.cityArr firstObject];
        [pickerView reloadComponent:1];
    }
    else{
        self.city = self.cityArr[row];
    }
}

@end
