//
//  GCEditInfoSinglePickerView.h
//  GCPublic
//
//  Created by pst on 2022/2/8.
//
//  编辑资料单列pickerview选择器
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCEditInfoSinglePickerView_MY7 : UIView
/**
 *  自定义初始化 
 *  frame：frame
 *  dataSourceArr：数据源 NSMutableArray<NSString *> *）
 *  selectString：选择的数据;
 */
- (instancetype)initWithFrame:(CGRect)frame dataSourceArr:(NSMutableArray *)dataSourceArr selectString:(NSString *)selectString;
/** 当前选中的数据 */
@property (nonatomic, strong) NSString *selectString;
@end

NS_ASSUME_NONNULL_END
