//
//  UIViewController+MWAlerter.h
//  MWAlerter
//
//  Created by apple on 2022/1/21.
//
//  控制器分类，用于快速构造父视图在控制器上的弹窗

#import "MWAlerterStyle.h"
#import "MWAlerterDefines.h"

@interface UIViewController (MWAlerter)

/*!
 * @brief 构造方法：自定义弹窗
 *
 * @param view      要弹出的自定义View
 * @param option    弹窗方式
 * @param hideWhenTouchOutside 点击View以外的范围是否隐藏弹窗
 */
- (MWAlerter *)alertCustomView:(UIView *)view alertOption:(MWAlerterOption)option hideWhenTouchOutside:(BOOL)hideWhenTouchOutside;

/*!
 * @brief 构造方法：通用按钮弹窗
 * @note  支持显示一个或两个按钮，左右按钮样式不同，可通过style自定义
 *
 * @param title 标题，支持NSString，NSAttributeString
 * @param msg   副标题，支持NSString，NSAttributeString
 * @param leftTitle   左边按钮标题，支持NSString，NSAttributeString
 * @param leftAction  点击左边按钮回调，默认隐藏弹窗
 * @param rightTitle  右边按钮标题，支持NSString，NSAttributeString
 * @param rightAction 点击右边按钮回调，默认隐藏弹窗
 * @param hideWhenTouchOutside   点击弹窗以外的范围是否隐藏弹窗
 */
- (MWAlerter *)alertTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterHandler)leftAction rightTitle:(NSString *)rightTitle rightAction:(MWAlerterHandler)rightAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside;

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
- (MWAlerter *)alertSheetTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterHandler)leftAction rightTitle:(NSString *)rightTitle rightAction:(MWAlerterHandler)rightAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside;

/*!
 * @brief 构造方法：底部带取消样式的列表选项弹窗
 * @note  底部自动创建取消按钮，点击后隐藏弹窗，如果想自定义文字，可通过代理进行默认配置，或通过style自定义
 *
 * @param title      标题
 * @param items      列表选项
 * @param itemAction 点击列表的回调
 */
- (MWAlerter *)alertSheetTitle:(id)title items:(NSArray *)items itemAction:(MWAlerterSelectedItemHandler)itemAction;

/*!
 * @brief 构造方法：自定义底部弹窗
 *
 * @param title 标题，支持NSString，NSAttributeString
 * @param msg   副标题，支持NSString，NSAttributeString
 * @param leftTitle    左边按钮标题，支持NSString，NSAttributeString
 * @param leftAction   点击左边按钮回调，默认隐藏弹窗
 * @param rightTitle   右边按钮标题，支持NSString，NSAttributeString
 * @param rightAction  点击右边按钮回调，默认隐藏弹窗
 * @param items        传数组为列表选项，也可传入一个自定义的UIView
 * @param itemAction   点击列表选项的的回调，如果items是自定义View，则itemAction无效
 * @param bottomTitle  自定义底部按钮标题，支持NSString，NSAttributeString
 * @param bottomAction 点击底部按钮回调，默认隐藏弹窗
 * @param hideWhenTouchOutside    点击View以外的范围是否隐藏弹窗
 */
- (MWAlerter *)alertCustomSheetTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterHandler)leftAction rightTitle:(NSString *)rightTitle rightAction:(MWAlerterHandler)rightAction items:(id)items itemAction:(MWAlerterSelectedItemHandler)itemAction bottomTitle:(NSString *)bottomTitle bottomAction:(MWAlerterHandler)bottomAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside;

@end



