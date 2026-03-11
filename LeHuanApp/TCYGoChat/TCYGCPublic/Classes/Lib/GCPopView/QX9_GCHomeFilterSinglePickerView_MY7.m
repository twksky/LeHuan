//
//  GCHomeFilterSinglePickerView.m
//  GCPublic
//
//  Created by pst on 2022/2/11.
//

#import "QX9_GCHomeFilterSinglePickerView_MY7.h"
#import "GCDefines_UI.h"

@interface QX9_GCHomeFilterSinglePickerView_MY7 ()<UIPickerViewDataSource,UIPickerViewDelegate>
/** 选择器 */
@property (nonatomic, strong) UIPickerView *pickerView;
/** 数据源 */
@property (nonatomic, strong) NSMutableArray *dataSourceArr;

@end

@implementation QX9_GCHomeFilterSinglePickerView_MY7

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
    [self pickerView];
    
    // 刷新默认选中的行
    self.selectString = self.selectString.length ? self.selectString : [self.dataSourceArr firstObject];
    for (int i = 0; i < self.dataSourceArr.count; i ++) {
        NSString *name = self.dataSourceArr[i];
        if ([name isEqualToString:self.selectString]) {
            [self.pickerView selectRow:i inComponent:0 animated:NO];
            break;
        }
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

#pragma mark -- UIPickerViewDataSource,UIPickerViewDelegate

//显示列
- (NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView {
    return 1;
}
//每列显示行
- (NSInteger)pickerView:(UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component {
    
    return self.dataSourceArr.count;
}
// 每列宽
- (CGFloat)pickerView:(UIPickerView *)pickerView widthForComponent:(NSInteger)component{
    CGFloat width = Screen_W;
    return width;
}
// 每行高
- (CGFloat)pickerView:(UIPickerView *)pickerView rowHeightForComponent:(NSInteger)component{
    return 34;
}
- (NSString *)pickerView:(UIPickerView *)pickerView titleForRow:(NSInteger)row forComponent:(NSInteger)component
{
    NSString *name = self.dataSourceArr[row];
    return name;
    
}
- (void)pickerView:(UIPickerView *)pickerView didSelectRow:(NSInteger)row inComponent:(NSInteger)component{
    [pickerView reloadComponent:0];
    //选中第一组第row行
    [pickerView selectRow:row inComponent:0 animated:YES];
    self.selectString = self.dataSourceArr[row];
}

@end
