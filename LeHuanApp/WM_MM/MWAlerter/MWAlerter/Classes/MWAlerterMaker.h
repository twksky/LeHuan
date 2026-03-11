//
//  MWAlerterMaker.h
//  MWAlerter
//
//  Created by apple on 2022/1/22.
//
//  弹窗自定义构造

#import <Foundation/Foundation.h>
#import "MWAlerterStyle.h"
#import "MWAlerterSupplementItem.h"

@interface MWAlerterMaker : NSObject

- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new  NS_UNAVAILABLE;

/*!
 * @brief 构造方法：自定义弹窗
 *
 * @param view      要弹出的自定义View
 * @param option    弹窗方式
 * @param hideWhenTouchOutside 点击View以外的范围是否隐藏弹窗
 */
+ (instancetype)alertCustomView:(UIView *)view alertOption:(MWAlerterOption)option hideWhenTouchOutside:(BOOL)hideWhenTouchOutside;

/*!
 * @brief 通用按钮中间弹窗
 * @note  支持显示两个按钮，如果只需要显示一个按钮，可以任意设置 左按钮/右按钮
 *
 * @param title 标题，支持NSString，NSAttributeString
 * @param msg   副标题，支持NSString，NSAttributeString
 * @param leftTitle 左边按钮标题，支持NSString，NSAttributeString
 * @param leftAction 点击左边按钮回调
 * @param rightTitle 右边按钮标题，支持NSString，NSAttributeString
 * @param rightAction 点击右边按钮回调
 * @param hideWhenTouchOutside 点击弹窗以外的范围  是否隐藏弹窗
 */
+ (instancetype)alertTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterHandler)leftAction rightTitle:(NSString *)rightTitle rightAction:(MWAlerterHandler)rightAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside;



/*!
 * @brief 通用按钮中间弹窗
 * @note  支持显示两个按钮，如果只需要显示一个按钮，可以任意设置 左按钮/右按钮
 *
 * @param title 标题，支持NSString，NSAttributeString
 * @param msg   副标题，支持NSString，NSAttributeString
 * @param leftTitle 左边按钮标题，支持NSString，NSAttributeString
 * @param leftAction 点击左边按钮回调
 * @param rightTitle 右边按钮标题，支持NSString，NSAttributeString
 * @param dismissImage 关闭按钮
 * @param dismissBtnStyle 关闭按钮位置
 * @param rightAction 点击右边按钮回调
 * @param hideWhenTouchOutside 点击弹窗以外的范围  是否隐藏弹窗
 */
+ (instancetype)alertTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterHandler)leftAction rightTitle:(NSString *)rightTitle dismissImage:(UIImage *)image dismissBtnStyle:(MWAlerterDismissBtnStyle)dismissStyle  rightAction:(MWAlerterHandler)rightAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside;

 /*!
  * @brief 输入框样式的弹窗
  * @note  支持显示两个按钮，如果只需要显示一个按钮，可以任意设置 左按钮/右按钮
  *
  * @param title 标题，支持NSString，NSAttributeString
  * @param msg   副标题，支持NSString，NSAttributeString
  * @param leftTitle 左边按钮标题，支持NSString，NSAttributeString
  * @param leftAction 点击左边按钮回调
  * @param rightTitle 右边按钮标题，支持NSString，NSAttributeString
  * @param rightAction 点击右边按钮回调
  * @param hideWhenTouchOutside 点击弹窗以外的范围  是否隐藏弹窗
  */
//+ (instancetype)alertInputTextView:(void (^)(UITextView *textView))textViewConfiguration title:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterInputTextViewHandler)leftAction rightTitle:(NSString *)rightTitle rightAction:(MWAlerterInputTextViewHandler)rightAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside;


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
 * @note  底部自动创建取消按钮，点击后隐藏弹窗，如果想自定义文字，可通过代理进行默认配置，或通过style自定义
 *
 * @param title      标题
 * @param items      列表选项
 * @param itemAction 点击列表的回调
 */
+ (instancetype)alertSheetTitle:(id)title items:(NSArray *)items itemAction:(MWAlerterSelectedItemHandler)itemAction;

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
+ (instancetype)alertCustomSheetTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterHandler)leftAction rightTitle:(NSString *)rightTitle rightAction:(MWAlerterHandler)rightAction items:(id)items itemAction:(MWAlerterSelectedItemHandler)itemAction bottomTitle:(NSString *)bottomTitle bottomAction:(MWAlerterHandler)bottomAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside;

/*!
 * @brief 构造方法：控制器弹窗，从下往上位移出现
 *
 * @param childVc 要弹出的子控制器
 * @param parentVc 要添加的父控制器
 * @param cornerRadius 子控制器的圆角
 * @param height 子控制器的高度
 */
+ (instancetype)alertChildVc:(UIViewController *)childVc cornerRadius:(CGFloat)cornerRadius height:(CGFloat)height toParentVc:(UIViewController *)parentVc;

/** 弹窗的父视图，默认Window */
@property (nonatomic, weak) UIView            *superView;

/** 设置引用对象，如果引用对象被释放，则alerter会立刻释放 */
@property (nonatomic, weak) id                referenceObj;

/** 是否开启键盘监听，默认NO */
@property (nonatomic, assign) BOOL            observeKeyboardEnable;

/** 监听键盘位移偏移量 */
@property (nonatomic, assign) CGFloat         keyboardOffset;

/** 是否响应自定义视图外部的触摸事件，默认YES */
@property (nonatomic, assign) BOOL            responseTouchOutside;

/** 点击弹窗以外的范围  是否隐藏弹窗 */
@property (nonatomic, assign) BOOL            hideWhenTouchOutside;

/** 点击按钮后自动隐藏弹窗，默认true */
@property (nonatomic, assign) BOOL            hideWhenTouchBtn;

/** 点击item后自动隐藏弹窗，默认true */
@property (nonatomic, assign) BOOL            hideWhenTouchItem;

/** MWAlerter调用Clear方法时是否隐藏弹窗，默认true */
@property (nonatomic, assign) BOOL            hideWhenClear;

/** 设置优先级的临界值，当有 >= hideLevel 的弹窗在展示时，则自己会被忽略，如果已展示则直接被隐藏 */
@property (nonatomic, assign) int64_t         hideLevel;

/** 弹窗的优先级，优先级越高，展示越前，默认为0 */
@property (nonatomic, assign) int64_t         level;

/** 弹窗Id，用于去重，相同id的弹窗会被过滤，必须设置大于0才有效 */
@property (nonatomic, assign) int64_t         alerterId;

/** 弹窗类别，用于隐藏一组弹窗 */
@property (nonatomic, assign) int64_t         alerterCategory;

/** 自定义视图 */
@property (nonatomic, strong) NSMutableArray <MWAlerterSupplementItem *> *supplementItems;

/** 自定义弹窗点击空白处的回调 */
@property (nonatomic, copy) MWAlerterHandler  touchOutsideHandle;

/** 拦截弹窗手势是否启动 */
@property (nonatomic, copy) MWAlerterGestureRecognizerHandler  gestureRecognizerShouldBegin;

/** 弹窗即将隐藏回调 */
@property (nonatomic, copy) MWAlerterHideHandler willHideHandle;

/** 弹窗已经隐藏回调 */
@property (nonatomic, copy) MWAlerterHideHandler didHideHandle;

/// 获取Style
- (MWAlerterStyle *)style;

/// 获取弹窗类型
- (MWAlerterType)alerterType;


@end



