//
//  MWAlerter.h
//  MWAlerter
//
//  Created by apple on 2020/12/24.
//
//  弹窗管理类
//  Version 3.0.1
//  1、弹窗重构，持续迭代中...
//  2、修复iOS14底部列表分割线问题

#import <Foundation/Foundation.h>
#import "UIViewController+MWAlerter.h"
#import "MWAlerterMaker.h"
#import "MWMenuItem.h"
#import "MWAlerterDelegate.h"
#import "UIView+MWAlerter.h"

@interface MWAlerter : NSObject

/*!
 * @brief 设置MWAlerter的代理
 */
@property (class) Class <MWAlerterDelegate> delegate;

/*!
 * @brief 获取指定Id的弹窗，如果不存在返回nil
 */
+ (instancetype)getAlerterId:(int64_t)alerterId;


#pragma mark - 显示
/*!
 * @brief Push弹窗
 *
 * @param maker 自定义的Maker
 * @return 返回maker对应的MWAlerter实例
 * @discussion
 * 当MWAlerter对象使用push操作，会立即弹出maker弹窗，并隐藏MWAlerter对象
 * 当被push出的maker弹窗隐藏后，MWAlerter对象会重新显示出来
 * 弹窗的关系类似导航控制器，如果多次push，则按先进先出的规则处理
 */
- (instancetype)pushAlerterMaker:(MWAlerterMaker *)maker;

/*!
 * @brief 构造方法：maker弹窗
 *
 * @param maker 自定义的Maker
 */
+ (instancetype)alertMaker:(MWAlerterMaker *)maker;

/*!
 * @brief 构造方法：自定义弹窗
 *
 * @param view      要弹出的自定义View
 * @param option    弹窗方式
 * @param hideWhenTouchOutside 点击View以外的范围是否隐藏弹窗
 */
+ (instancetype)alertCustomView:(UIView *)view alertOption:(MWAlerterOption)option hideWhenTouchOutside:(BOOL)hideWhenTouchOutside;

/*!
 * @brief 构造方法：通用按钮中间弹窗
 * @note  支持显示一个或两个按钮，左右按钮样式不同
 *
 * @param title 标题，支持NSString，NSAttributeString，UIView
 * @param msg   副标题，支持NSString，NSAttributeString，UIView
 * @param leftTitle   左边按钮标题，支持NSString，NSAttributeString
 * @param leftAction  点击左边按钮回调，默认隐藏弹窗
 * @param rightTitle  右边按钮标题，支持NSString，NSAttributeString
 * @param rightAction 点击右边按钮回调，默认隐藏弹窗
 * @param hideWhenTouchOutside 点击弹窗以外的范围是否隐藏弹窗
 */
+ (instancetype)alertTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterHandler)leftAction rightTitle:(NSString *)rightTitle rightAction:(MWAlerterHandler)rightAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside;


+ (instancetype)alertTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterHandler)leftAction rightTitle:(NSString *)rightTitle dismissImage:(UIImage *)image dismissBtnStyle:(MWAlerterDismissBtnStyle)dismissStyle  rightAction:(MWAlerterHandler)rightAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside;

/*!
 * @brief 构造方法：通用按钮底部弹窗
 * @note  支持显示一个或两个按钮，左右按钮样式不同
 *
 * @param title 标题，支持NSString，NSAttributeString，UIView
 * @param msg   副标题，支持NSString，NSAttributeString，UIView
 * @param leftTitle   左边按钮标题，支持NSString，NSAttributeString
 * @param leftAction  点击左边按钮回调，默认隐藏弹窗
 * @param rightTitle  右边按钮标题，支持NSString，NSAttributeString
 * @param rightAction 点击右边按钮回调，默认隐藏弹窗
 * @param hideWhenTouchOutside 点击弹窗以外的范围是否隐藏弹窗
 */
+ (instancetype)alertSheetTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterHandler)leftAction rightTitle:(NSString *)rightTitle rightAction:(MWAlerterHandler)rightAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside;

/*!
 * @brief 构造方法：底部带取消样式的列表选项弹窗
 * @note  底部自动创建取消按钮，点击后隐藏弹窗，如果想自定义文字，可通过代理进行默认配置，或通过maker自定义
 *
 * @param title      标题，支持NSString，NSAttributeString，UIView
 * @param items      列表选项
 * @param itemAction 点击列表的回调
 */
+ (instancetype)alertSheetTitle:(id)title items:(NSArray *)items itemAction:(MWAlerterSelectedItemHandler)itemAction;

/*!
 * @brief 构造方法：自定义底部弹窗，按钮在标题的两边，底部带一个按钮
 *
 * @param title 标题，支持NSString，NSAttributeString，UIView
 * @param msg   副标题，支持NSString，NSAttributeString，UIView
 * @param leftTitle    左边按钮标题，支持NSString，NSAttributeString
 * @param leftAction   点击左边按钮回调，默认隐藏弹窗
 * @param rightTitle   右边按钮标题，支持NSString，NSAttributeString
 * @param rightAction  点击右边按钮回调，默认隐藏弹窗
 * @param items        传数组为列表选项，也可传入一个自定义的UIView
 * @param itemAction   点击列表选项的的回调，如果items是自定义View，则itemAction无效
 * @param bottomTitle  自定义底部按钮标题，支持NSString，NSAttributeString
 * @param bottomAction 点击底部按钮回调，默认隐藏弹窗
 * @param hideWhenTouchOutside 点击弹窗以外的范围是否隐藏弹窗
 */
+ (instancetype)alertCustomSheetTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterHandler)leftAction rightTitle:(NSString *)rightTitle rightAction:(MWAlerterHandler)rightAction items:(id)items itemAction:(MWAlerterSelectedItemHandler)itemAction bottomTitle:(NSString *)bottomTitle bottomAction:(MWAlerterHandler)bottomAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside;

/*!
 * @brief 构造方法：菜单弹窗
 *
 * @param items 菜单数组
 * @param style 菜单样式，nil则为默认样式
 * @param anchorPoint 触发锚点
 */
+ (instancetype)alertMenuItems:(NSArray <MWMenuItem *> *)items style:(MWMenuStyle *)style anchorPoint:(CGPoint)anchorPoint;

/*!
 * @brief 构造方法：菜单弹窗
 *
 * @param items 菜单数组
 * @param style 菜单样式，nil则为默认样式
 * @param anchorView 触发的View，自动计算锚点
 */
+ (instancetype)alertMenuItems:(NSArray <MWMenuItem *> *)items style:(MWMenuStyle *)style anchorView:(UIView *)anchorView;

/*!
 * @brief 构造方法：控制器弹窗，从下往上位移出现
 *
 * @param childVc 要弹出的子控制器
 * @param parentVc 要添加的父控制器
 * @param cornerRadius 子控制器的圆角
 * @param height 子控制器的高度
 */
+ (instancetype)alertChildVc:(UIViewController *)childVc cornerRadius:(CGFloat)cornerRadius height:(CGFloat)height toParentVc:(UIViewController *)parentVc;


#pragma mark - 隐藏
/*!
 * @brief 清空弹窗
 * 
 * @discussion
 * 隐藏当前正在显示的所有MWAlerter
 * 应用场景：收到强制退出登录的通知，此时需要退回到登录页面并隐藏正在显示的弹窗
 */
+ (void)clear;

/*!
 * @brief 隐藏指定Id的弹窗（单个）
 */
+ (void)hideAlerterId:(int64_t)alerterId;

/*!
 * @brief 隐藏指定类别的弹窗（一组）
 */
+ (void)hideAlerterCategory:(int64_t)alerterCategory;

/*!
 * @brief 隐藏弹窗
 */
- (void)hide;

/*!
 * @brief 隐藏弹窗
 */
- (void)hideAnimate:(BOOL)animate;

#pragma mark - 更新
/*!
 * @brief 更新指定Id的弹窗
 */
+ (void)updateAlerterId:(int64_t)alerterId;

/*!
 * @brief 更新弹窗
 */
- (void)update;

@end



