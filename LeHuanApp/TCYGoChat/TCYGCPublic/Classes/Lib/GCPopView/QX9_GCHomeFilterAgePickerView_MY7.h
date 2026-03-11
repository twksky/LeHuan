//
//  GCHomeFilterAgePickerView.h
//  GCPublic
//
//  Created by pst on 2022/2/12.
//
//  首页过滤年龄选择器
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHomeFilterAgePickerView_MY7 : UIView

/**
 *  自定义初始化
 *  frame：frame
 *  minAge：最小年龄
 *  maxAge：最大年龄
 *  区间 18-80
 */
- (instancetype)initWithFrame:(CGRect)frame minAge:(int)minAge maxAge:(int)maxAge;

/** 当前选中minAge */
@property (nonatomic, assign) int minAge;
/** 当前选中maxAge */
@property (nonatomic, assign) int maxAge;

@end

NS_ASSUME_NONNULL_END
