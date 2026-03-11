//
//  GCIncomeItemView.h
//  GCMine
//
//  Created by Yufei on 2022/2/23.
//
// 收益项 view

#import <UIKit/UIKit.h>

/// 类型
typedef NS_ENUM(NSUInteger, GCIncomeItemViewStyle) {
    GCIncomeItemViewStyleDefault, //默认样式
    GCIncomeItemViewStyleInvite, //邀请收益样式
};


NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCIncomeItemView_MY7 : UIView

/// 显示记录按钮
@property (nonatomic, assign) BOOL showRecordBtn;

/// 样式
@property (nonatomic, assign) GCIncomeItemViewStyle viewStyle;

/// 去记录
@property (nonatomic, copy) void(^goRecordBlk)(void);
/// 初始化显示
/// @param des 描述
/// @param icon 图标
/// @param unit 单位
- (void)setDes:(NSString *)des icon:(NSString *)icon unit:(NSString *)unit;

/// 设置值
/// @param value 值
- (void)setValue:(id)value;

/// 设置值2
/// @param value 值
- (void)setValue2:(id)value;

- (instancetype)initWithFrame:(CGRect)frame style:(GCIncomeItemViewStyle)style;

- (void)setRecordBtnTitle:(NSString *)text;

@end

NS_ASSUME_NONNULL_END
