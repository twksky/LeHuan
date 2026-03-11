//
//  GCHomeFilterHeightPickerView.h
//  GCPublic
//
//  Created by pst on 2022/2/12.
//
//  首页过滤身高选择器
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHomeFilterHeightPickerView_MY7 : UIView
/**
 *  自定义初始化
 *  frame：frame
 *  minHeight：最小身高
 *  maxHeight：最大身高
 *  区间 150-200
 */
- (instancetype)initWithFrame:(CGRect)frame minHeight:(int)minHeight maxHeight:(int)maxHeight;

/** 当前选中minHeight */
@property (nonatomic, assign) int minHeight;
/** 当前选中maxHeight */
@property (nonatomic, assign) int maxHeight;
@end

NS_ASSUME_NONNULL_END
