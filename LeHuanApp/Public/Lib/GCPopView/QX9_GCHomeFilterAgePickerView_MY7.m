//
//  GCHomeFilterAgePickerView.m
//  GCPublic
//
//  Created by pst on 2022/2/12.
//

#import "QX9_GCHomeFilterAgePickerView_MY7.h"
#import "GCDefines_UI.h"

@interface QX9_GCHomeFilterAgePickerView_MY7 ()<UIPickerViewDataSource,UIPickerViewDelegate>
/** 选择器 */
@property (nonatomic, strong) UIPickerView *pickerView;
/** minAgeArr */
@property (nonatomic, strong) NSMutableArray *minAgeArr;
/** maxAgeArr */
@property (nonatomic, strong) NSMutableArray *maxAgeArr;
    
@end

@implementation QX9_GCHomeFilterAgePickerView_MY7

/**
 *  自定义初始化
 *  frame：frame
 *  minAge：最小年龄
 *  maxAge：最大年龄
 *  区间 18-80
 */
- (instancetype)initWithFrame:(CGRect)frame minAge:(int)minAge maxAge:(int)maxAge{
    self = [super initWithFrame:frame];
    if (self) {
        self.minAge = minAge;
        self.maxAge = maxAge;
        [self configSubviews];
    }
    return self;
}
#pragma mark -- UI

-(void)configSubviews{
    // 设置初始最大年龄
    [self setMaxArrWithMinAge:self.minAge maxAge:self.maxAge];
    // 设置默认选中
    [self setDefaultSelectIndex];
}

#pragma mark -- action
// 设置初始化默认选中
-(void)setDefaultSelectIndex{
    if (self.minAge == 0 && self.maxAge == 0) {
        [self.pickerView selectRow:0 inComponent:0 animated:NO];
        [self.pickerView selectRow:0 inComponent:1 animated:NO];
    }
    else{
        // 例如：18 - 20
        NSInteger min = [self.minAgeArr indexOfObject:[NSString stringWithFormat:@"%d岁",self.minAge]];
        NSInteger max = [self.maxAgeArr indexOfObject:[NSString stringWithFormat:@"%d岁",self.maxAge]];
        [self.pickerView selectRow:min inComponent:0 animated:NO];
        [self.pickerView selectRow:max inComponent:1 animated:NO];
    }
}

// 设置最大年龄数组
-(void)setMaxArrWithMinAge:(int)minAge maxAge:(int)maxAge{
    self.minAge = minAge;
    self.maxAge = maxAge;
    [self.maxAgeArr removeAllObjects];
    if (self.minAge == 0 && self.maxAge == 0) {
        [self.maxAgeArr addObject:@"不限"];
    }
    else{
        for (int i = self.minAge; i <= 80; i ++) {
            NSString *tempStr = [NSString stringWithFormat:@"%d岁",i];
            [self.maxAgeArr addObject:tempStr];
        }
    }
//    LHLog(@"%@",self.maxAgeArr);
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

- (NSMutableArray *)minAgeArr {
    if (!_minAgeArr) {
        _minAgeArr = [[NSMutableArray alloc] init];
        [_minAgeArr addObject:@"不限"];
        for (int i = 18; i <= 80; i++) {
            NSString *tempStr = [NSString stringWithFormat:@"%d岁",i];
            [_minAgeArr addObject:tempStr];
        }
        return _minAgeArr;
    }
    return _minAgeArr;
}
- (NSMutableArray *)maxAgeArr {
    if (!_maxAgeArr) {
        _maxAgeArr = [[NSMutableArray alloc] init];
    }
    return _maxAgeArr;
}
#pragma mark -- UIPickerViewDataSource,UIPickerViewDelegate

//显示列
- (NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView {
    return 2;
}
//每列显示行
- (NSInteger)pickerView:(UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component {
    if (component == 0) {
        return self.minAgeArr.count;
    }
    else if (component == 1){
        return self.maxAgeArr.count;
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
        NSString *name = self.minAgeArr[row];
        return name;
    }
    else{
        NSString *name = self.maxAgeArr[row];
        return name;
    }
    
}
- (void)pickerView:(UIPickerView *)pickerView didSelectRow:(NSInteger)row inComponent:(NSInteger)component{
    
    if (component == 0) {
        NSString *name = self.minAgeArr[row];
        //选中第一组第0行
        if ([name isEqualToString:@"不限"]) {
            [self setMaxArrWithMinAge:0 maxAge:0];
        }
        else{
            NSString *minStr = [name stringByReplacingOccurrencesOfString:@"岁" withString:@""];
            int min = [minStr intValue];
            // 最大年龄小于最小年龄
            int max = self.maxAge;
            if (max < min) {
                max = min;
            }
            // 更新最大年龄数组
            [self setMaxArrWithMinAge:min maxAge:max];
        }
        NSInteger maxIndex = 0;
        if ([self.maxAgeArr containsObject:[NSString stringWithFormat:@"%d岁",self.maxAge]]) {
            maxIndex = [self.maxAgeArr indexOfObject:[NSString stringWithFormat:@"%d岁",self.maxAge]];
        }
        // 选中的字符串
        [pickerView selectRow:row inComponent:0 animated:YES];
        [pickerView selectRow:maxIndex inComponent:1 animated:NO];
        [pickerView reloadComponent:1];
    }
    // 第二列
    else{
        //选中第二组第row行
        [pickerView selectRow:row inComponent:1 animated:YES];
        NSString *maxStr = [self.maxAgeArr objectAtIndex:row];
        if ([maxStr isEqualToString:@"不限"]) {
            self.maxAge = 0;
        }
        else{
            maxStr = [maxStr stringByReplacingOccurrencesOfString:@"" withString:@"岁"];
            self.maxAge = [maxStr intValue];
        }
    }
    
}
@end
