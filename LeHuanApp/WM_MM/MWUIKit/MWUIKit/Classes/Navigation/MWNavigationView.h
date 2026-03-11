//
//  MWNavigationView.h
//  MWUIKit
//
//  Created by apple on 2022/1/12.
//
//  自定义导航栏

#import <UIKit/UIKit.h>

@interface MWNavigationView : UIView

/// 设置默认分割线颜色
@property (class) UIColor  *lineColor;

/// 是否显示分割线
@property (nonatomic, assign) BOOL  showLine;

/// 分割线
- (UIView *)lineView;

@end



