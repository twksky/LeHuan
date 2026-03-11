//
//  GCExpSliderView.h
//  AFBrowser
//
//  Created by Yufei on 2022/2/10.
//
// 经验值进度条

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCExpSliderView_MY7 : UIView


/// 设置文本显示数据
/// @param leftText 左边
/// @param rightText 右边
/// @param centerText 中间
- (void)setLeftText:(NSString *)leftText rightText:(NSString *)rightText centerText:(NSString *)centerText;
/// 设置显示进度 0-1
/// @param value 进度值
- (void)setValue:(CGFloat)value;


/// 设置渐变进度颜色
/// @param colorArr 颜色
/// @param localArr 位置
- (void)setValueColorArr:(NSArray *)colorArr localArr:(NSArray *)localArr;

@end

NS_ASSUME_NONNULL_END
