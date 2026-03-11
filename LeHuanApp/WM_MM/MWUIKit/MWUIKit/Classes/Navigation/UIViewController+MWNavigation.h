//
//  UIViewController+MWNavigation.h
//  MWUIKit
//
//  Created by apple on 2022/1/12.
//

#import <UIKit/UIKit.h>
#import "MWNavigationView.h"
#import "UINavigationController+MWNavigation.h"

/// 状态栏样式
typedef NS_OPTIONS(NSInteger, MWStatusBarStyle) {
    MWStatusBarStyleNone         = 0, ///< 不设置样式，跟随上一个页面
    MWStatusBarStyleLightContent = 1, ///< 白色状态栏
    MWStatusBarStyleDarkContent  = 2, ///< 黑色状态栏
};

/// 导航控制器 侧滑返回控制
typedef NS_OPTIONS(NSInteger, MWPopGestureRecognizerOption) {
    MWPopGestureRecognizerOptionDisable     = 0, // 关闭侧滑
    MWPopGestureRecognizerOptionaEdge       = 1, // 边缘侧滑
    MWPopGestureRecognizerOptionFullScreen  = 2, // 全屏侧滑
};


@interface UIViewController (MWNavigation)

/** 状态栏样式 */
@property (nonatomic, assign) MWStatusBarStyle              statusBarStyle;

/** 自定义导航栏 */
@property (nonatomic, strong) MWNavigationView              *navigationView;

/** 设置导航栏的tintColor，会同时修改NavigationItem和title的颜色 */
@property (nonatomic, strong) UIColor                       *navigationTintColor;

/** 是否隐藏navigationBar 默认NO */
@property (nonatomic, assign) BOOL                          hidesNavigationBar;

/** 是否移除前面同类型的控制器，默认NO */
@property (nonatomic, assign) BOOL                          removeOtherSameControllers;

/** 是否子控制器（父控制器非NavigationController和TabbarController） */
@property (nonatomic, assign) BOOL                          isChildVc;

/** 是否允许侧滑返回，默认 true */
@property (nonatomic, assign) MWPopGestureRecognizerOption  popGestureRecognizerOption;

/** 是否开启键盘监听，默认NO */
@property (nonatomic, assign) BOOL                          observeKeyboardEnable;

/** 预留偏移量 */
@property (nonatomic, assign) CGFloat                       keyboardOffset;

@end



