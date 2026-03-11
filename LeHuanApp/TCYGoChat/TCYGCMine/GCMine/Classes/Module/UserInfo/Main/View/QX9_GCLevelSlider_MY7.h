//
//  GCLevelSlider.h
//  GCMine
//
//  Created by Yufei on 2022/1/27.
//
// 财富 魅力 等级进度条

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCLevelSlider_MY7 : UIView



/// 设置 左右view
/// @param leftV leftV
/// @param rightV rightV descriptionrightV
- (void)setLeftV:(UIView *)leftV rightV:(UIView *)rightV;

/// 设置显示进度 0-1
/// @param value 进度值
- (void)setValue:(CGFloat)value;


/// 设置渐变进度颜色
/// @param colorArr 颜色
/// @param localArr 位置
- (void)setValueColorArr:(NSArray *)colorArr localArr:(NSArray *)localArr;
@end

NS_ASSUME_NONNULL_END
