//
//  MWAlerterDefines.h
//  Pods
//
//  Created by apple on 2022/1/20.
//

#ifndef MWAlerterDefines_h
#define MWAlerterDefines_h

#import <UIKit/UIKit.h>

@class MWAlerter;

/*!
 * @enum MWAlerterType 弹窗类型
 */
typedef NS_ENUM(NSUInteger, MWAlerterType) {
    MWAlerterTypeMenu,           ///< 菜单弹窗
    MWAlerterTypeCustom,         ///< 自定义弹窗
    MWAlerterTypeCenterInput,    ///< 中间弹出的输入框样式弹窗
    MWAlerterTypeCenterNormal,   ///< 中间弹出的通用弹窗，两个按钮
    MWAlerterTypeBottomNormal,   ///< 底部弹出的通用弹窗，两个按钮
    MWAlerterTypeBottomSheet,    ///< 底部弹出的列表选项弹窗
    MWAlerterTypeBottomItem,     ///< 底部弹出的自定义弹窗，带按钮
    MWAlerterTypeBottomViewController, ///< 底部弹出的控制器
};

/*!
 * @enum MWAlerterHideOption 隐藏方式
 */
typedef NS_ENUM(NSUInteger, MWAlerterDismissBtnStyle) {
    MWAlerterDismissBtnStyleDisable,  ///< 默认不展示X按钮
    MWAlerterDismissBtnStyleRightTop, ///< 展示在右上角
    MWAlerterDismissBtnStyleLeftTop, ///< 展示左上角
};

/*!
 * @enum MWAlerterOption 弹出方式
 */
typedef NS_ENUM(NSUInteger, MWAlerterOption) {
    MWAlerterOptionCenter, ///< 中间弹出
    MWAlerterOptionBottom, ///< 底部弹出
    MWAlerterOptionTop,    ///< 顶部弹出
};

/// 手势交互方向
typedef NS_OPTIONS(NSUInteger, MWAlerterInteractiveOptions) {
    MWAlerterInteractiveOptionNone     = 0, ///< 无交互
    MWAlerterInteractiveOptionEdgeLeft = 1 << 0, ///< 左侧侧滑返回
    MWAlerterInteractiveOptionDown     = 1 << 1, ///< 下拉返回
};

/*!
 * @enum MWAlerterBtnConstraintAxis 按钮的排列方式
 */
typedef NS_ENUM(NSUInteger, MWAlerterBtnConstraintAxis) {
    MWAlerterBtnConstraintAxisHorizontal, ///< 默认，水平布局
    MWAlerterBtnConstraintAxisVerticalLeft, ///< 纵向布局，左按钮在上，右按钮在下
    MWAlerterBtnConstraintAxisVerticalRight, ///< 纵向布局，右按钮在上，左按钮在下
};


/*!
 * @enum MWAlerterHideReason 弹窗隐藏原因
 */
typedef NS_ENUM(NSUInteger, MWAlerterHideReason) {
    MWAlerterHideReasonByHideMethod,     ///< 开发者主动调用了hide或clear方法隐藏
    MWAlerterHideReasonByHideLevel,      ///< 设置了自动隐藏Level（当出现>=hideLevel的弹窗时触发）
    MWAlerterHideReasonByReferenceObjRelease, ///< 引用对象被释放，导致弹窗释放
    MWAlerterHideReasonByPushAlerter,    ///< Push到下一个Alerter隐藏
    MWAlerterHideReasonByOutsideClick,   ///< 点击弹窗外部区域隐藏
    MWAlerterHideReasonByLeftBtnClick,   ///< 点击左按钮隐藏
    MWAlerterHideReasonByRightBtnClick,  ///< 点击右按钮隐藏
    MWAlerterHideReasonByBottomBtnClick, ///< 点击底部按钮隐藏
    MWAlerterHideReasonByExitBtnClick,   ///< 点击X按钮隐藏
    MWAlerterHideReasonByItemClick,      ///< 点击列表Item隐藏
};


typedef void(^MWAlerterHandler)(MWAlerter *alerter);
typedef BOOL(^MWAlerterGestureRecognizerHandler)(MWAlerter *alerter, UIPanGestureRecognizer *gestureRecognizer);
//typedef void(^MWAlerterInputTextFieldHandler)(MWAlerter *alerter, UITextField *textField);
//typedef void(^MWAlerterInputTextViewHandler)(MWAlerter *alerter, UITextView *textView);
typedef void(^MWAlerterSelectedItemHandler)(MWAlerter *alerter, NSInteger index);
typedef void(^MWAlerterHideHandler)(MWAlerter *alerter, MWAlerterHideReason reason);


#endif /* MWAlerterDefines_h */
