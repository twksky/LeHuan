//
//  GCMomentSexAgeView.h
//  GCIM
//
//  Created by HuanZheng on 2022/1/19.
//
// 动态-列表-性别+年龄展示

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentSexAgeView_MY7 : UIView

/// 刷新View
/// @param age 年龄
/// @param isMale 是否为男性
- (void)reloadWithAge:(NSString *)age isMale:(BOOL)isMale;

@end

NS_ASSUME_NONNULL_END
