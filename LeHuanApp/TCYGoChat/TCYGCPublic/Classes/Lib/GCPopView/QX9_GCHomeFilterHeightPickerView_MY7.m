//
//  GCHomeFilterHeightPickerView.m
//  GCPublic
//
//  Created by pst on 2022/2/12.
//

#import "QX9_GCHomeFilterHeightPickerView_MY7.h"
#import "GCDefines_UI.h"

@interface QX9_GCHomeFilterHeightPickerView_MY7 ()<UIPickerViewDataSource,UIPickerViewDelegate>
/** 选择器 */
@property (nonatomic, strong) UIPickerView *pickerView;
/** minHeightArr */
@property (nonatomic, strong) NSMutableArray *minHeightArr;
/** maxHeightArr */
@property (nonatomic, strong) NSMutableArray *maxHeightArr;

@end

@implementation QX9_GCHomeFilterHeightPickerView_MY7

/**
 *  自定义初始化
 *  frame：frame
 *  minHeight：最小身高
 *  maxHeight：最大身高
 *  区间 150-200
 */
- (instancetype)initWithFrame:(CGRect)frame minHeight:(int)minHeight maxHeight:(int)maxHeight{
    self = [super initWithFrame:frame];
    if (self) {
        self.minHeight = minHeight;
        self.maxHeight = maxHeight;
        [self configSubviews];
    }
    return self;
}
#pragma mark -- UI

-(void)configSubviews{
    // 设置初始最大身高
    [self setMaxArrWithminHeight:self.minHeight maxHeight:self.maxHeight];
    // 设置默认选中
    [self setDefaultSelectIndex];
}

#pragma mark -- action
// 设置初始化默认选中
-(void)setDefaultSelectIndex{
    if (self.minHeight == 0 && self.maxHeight == 0) {
        [self.pickerView selectRow:0 inComponent:0 animated:NO];
        [self.pickerView selectRow:0 inComponent:1 animated:NO];
    }
    else{
        // 例如：18 - 20
        NSInteger min = [self.minHeightArr indexOfObject:[NSString stringWithFormat:@"%dcm",self.minHeight]];
        NSInteger max = [self.maxHeightArr indexOfObject:[NSString stringWithFormat:@"%dcm",self.maxHeight]];
        [self.pickerView selectRow:min inComponent:0 animated:NO];
        [self.pickerView selectRow:max inComponent:1 animated:NO];
    }
}

// 设置最大身高数组
-(void)setMaxArrWithminHeight:(int)minHeight maxHeight:(int)maxHeight{
    self.minHeight = minHeight;
    self.maxHeight = maxHeight;
    [self.maxHeightArr removeAllObjects];
    if (self.minHeight == 0 && self.maxHeight == 0) {
        [self.maxHeightArr addObject:@"不限"];
    }
    else{
        for (int i = self.minHeight; i <= 200; i ++) {
            NSString *tempStr = [NSString stringWithFormat:@"%dcm",i];
            [self.maxHeightArr addObject:tempStr];
        }
    }
    NSLog(@"%@",self.maxHeightArr);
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

- (NSMutableArray *)minHeightArr {
    if (!_minHeightArr) {
        _minHeightArr = [[NSMutableArray alloc] init];
        [_minHeightArr addObject:@"不限"];
        for (int i = 150; i <= 200; i++) {
            NSString *tempStr = [NSString stringWithFormat:@"%dcm",i];
            [_minHeightArr addObject:tempStr];
        }
        return _minHeightArr;
    }
    return _minHeightArr;
}
- (NSMutableArray *)maxHeightArr {
    if (!_maxHeightArr) {
        _maxHeightArr = [[NSMutableArray alloc] init];
    }
    return _maxHeightArr;
}
#pragma mark -- UIPickerViewDataSource,UIPickerViewDelegate

//显示列
- (NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView {
    return 2;
}
//每列显示行
- (NSInteger)pickerView:(UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component {
    if (component == 0) {
        return self.minHeightArr.count;
    }
    else if (component == 1){
        return self.maxHeightArr.count;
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
        NSString *name = self.minHeightArr[row];
        return name;
    }
    else{
        NSString *name = self.maxHeightArr[row];
        return name;
    }
    
}
- (void)pickerView:(UIPickerView *)pickerView didSelectRow:(NSInteger)row inComponent:(NSInteger)component{
    
    if (component == 0) {
        NSString *name = self.minHeightArr[row];
        //选中第一组第0行
        if ([name isEqualToString:@"不限"]) {
            [self setMaxArrWithminHeight:0 maxHeight:0];
        }
        else{
            NSString *minStr = [name stringByReplacingOccurrencesOfString:@"cm" withString:@""];
            int min = [minStr intValue];
            // 最大身高小于最小身高
            int max = self.maxHeight;
            if (max < min) {
                max = min;
            }
            // 更新最大身高数组
            [self setMaxArrWithminHeight:min maxHeight:max];
        }
        NSInteger maxIndex = 0;
        if ([self.maxHeightArr containsObject:[NSString stringWithFormat:@"%dcm",self.maxHeight]]) {
            maxIndex = [self.maxHeightArr indexOfObject:[NSString stringWithFormat:@"%dcm",self.maxHeight]];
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
        NSString *maxStr = [self.maxHeightArr objectAtIndex:row];
        if ([maxStr isEqualToString:@"不限"]) {
            self.maxHeight = 0;
        }
        else{
            maxStr = [maxStr stringByReplacingOccurrencesOfString:@"" withString:@"cm"];
            self.maxHeight = [maxStr intValue];
        }
    }
    
}
@end
