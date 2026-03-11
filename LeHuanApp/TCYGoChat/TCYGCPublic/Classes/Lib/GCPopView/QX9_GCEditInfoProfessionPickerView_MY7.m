//
//  GCEditInfoProfessionPickerView.m
//  GCPublic
//
//  Created by pst on 2022/2/8.
//

#import "QX9_GCEditInfoProfessionPickerView_MY7.h"
#import "GCDefines_UI.h"

@interface QX9_GCEditInfoProfessionPickerView_MY7 ()<UIPickerViewDataSource,UIPickerViewDelegate>
/** 选择器 */
@property (nonatomic, strong) UIPickerView *pickerView;
/** 数据源 */
@property (nonatomic, strong) NSMutableArray *dataSourceArr;

/** 职业类型Arr */
@property (nonatomic, strong) NSArray *professionArr;
/** 岗位Arr */
@property (nonatomic, strong) NSArray *jobArr;
/** 职业类型 */
@property (nonatomic, strong) NSString *professionSelString;
/** 岗位 */
@property (nonatomic, strong) NSString *jobSelString;

@end

@implementation QX9_GCEditInfoProfessionPickerView_MY7

/**
 *  自定义初始化
 *  frame：frame
 *  dataSourceArr：数据源 NSMutableArray<NSString *> *）
 *  selectString：选择的数据；
 */
- (instancetype)initWithFrame:(CGRect)frame dataSourceArr:(NSMutableArray *)dataSourceArr selectString:(NSString *)selectString{
    self = [super initWithFrame:frame];
    if (self) {
        self.dataSourceArr = dataSourceArr;
        self.selectString = selectString;
        [self configSubviews];
    }
    return self;
}
#pragma mark -- UI

-(void)configSubviews{
    [self setDefSelectRowAndComponent];
    [self pickerView];
}

// 设置默认选中的行列
-(void)setDefSelectRowAndComponent{
    NSArray *selArr = [self.selectString componentsSeparatedByString:@"-"];
    if (selArr.count == 2) {
        NSString *firstStr = selArr[0];
        NSString *secondStr = selArr[1];
        NSArray *cityArr = [NSArray new];
        self.professionSelString = firstStr;
        self.jobSelString = secondStr;
        self.selectString = [NSString stringWithFormat:@"%@-%@",self.professionSelString,self.jobSelString];
        // 第0列
        self.professionArr = self.dataSourceArr;
        int firstIndex = 0;
        for (int i = 0; i < self.dataSourceArr.count; i ++) {
            NSDictionary *dataDic = self.dataSourceArr[i];
            NSString *dataDicName = dataDic[@"name"];
            cityArr = dataDic[@"city"];
            if ([dataDicName isEqualToString:firstStr]) {
                firstIndex = i;
                break;
            }
        }
        // 第1列
        for (int j = 0; j < cityArr.count; j++) {
            NSDictionary *cityDic = cityArr[j];
            NSString *cityName = cityDic[@"name"];
            if ([cityName isEqualToString:secondStr]) {
                self.jobArr = cityArr;
                [self.pickerView selectRow:firstIndex inComponent:0 animated:NO];
                [self.pickerView selectRow:j inComponent:1 animated:NO];
                break;
            }
        }
    }
    else{
        self.professionArr = self.dataSourceArr;// 职业
        NSDictionary *dataDic = [self.dataSourceArr firstObject];
        self.jobArr = dataDic[@"city"];// 岗位
        NSDictionary *jobDic = [self.jobArr firstObject];
        self.professionSelString = dataDic[@"name"];
        self.jobSelString = jobDic[@"name"];
        self.selectString = [NSString stringWithFormat:@"%@-%@",self.professionSelString,self.jobSelString];
        // 选中0行0列
        [self.pickerView selectRow:0 inComponent:0 animated:NO];
    }
    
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

- (NSArray *)professionArr{
    if (!_professionArr) {
        _professionArr = [NSArray new];
    }
    return _professionArr;
}
-(NSArray *)jobArr{
    if (!_jobArr) {
        _jobArr = [NSArray new];
    }
    return _jobArr;
}

#pragma mark -- UIPickerViewDataSource,UIPickerViewDelegate

//显示列
- (NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView {
    return 2;
}
//每列显示行
- (NSInteger)pickerView:(UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component {
    if (component == 0) {
        return self.professionArr.count;
    }
    else if (component == 1){
        return self.jobArr.count;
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
        NSDictionary *dic = self.professionArr[row];
        NSString *name = dic[@"name"];
        return name;
    }
    else{
        NSDictionary *dic = self.jobArr[row];
        NSString *name = dic[@"name"];
        return name;
    }
    
}
- (void)pickerView:(UIPickerView *)pickerView didSelectRow:(NSInteger)row inComponent:(NSInteger)component{
    
    if (component == 0) {
        //选中第一组第row行
        NSDictionary *dic = self.professionArr[row];
        self.jobArr = dic[@"city"];
        [pickerView selectRow:row inComponent:0 animated:YES];
        // 选中的字符串
        self.professionSelString = dic[@"name"];
        NSDictionary *jobDic = [self.jobArr firstObject];
        self.jobSelString = jobDic[@"name"];
        self.selectString = [NSString stringWithFormat:@"%@-%@",self.professionSelString,self.jobSelString];
        [pickerView reloadComponent:1];
    }
    else{
        //选中第二组第row行
        [pickerView selectRow:row inComponent:1 animated:YES];
        
        // 选中的字符串
        NSDictionary *jobDic = self.jobArr[row];
        self.jobSelString = jobDic[@"name"];
        self.selectString = [NSString stringWithFormat:@"%@-%@",self.professionSelString,self.jobSelString];
    }
    
}

@end
