//
//  MWAlerterMaker.m
//  MWAlerter
//
//  Created by apple on 2022/1/22.
//

#import "MWAlerterMaker.h"
#import "MWAlerter.h"
#import "MWAlerterWeakProxy.h"
#import <objc/runtime.h>

@interface MWAlerterMaker ()

/** 弹窗类型 */
@property (nonatomic, assign) MWAlerterType alerterType;

/** style */
@property (nonatomic, strong) MWAlerterStyle  *style;

/** MWAlerter */
@property (nonatomic, weak) MWAlerter         *alerter;

@end

static char * const MWAlerterProxyKey = "MWAlerterProxyKey";

@implementation MWAlerterMaker
//- (void)dealloc {
//    LHLog(@"-------------------------- MWAlerterMaker dealloc --------------------------");
//}
#pragma mark - 构造方法
/// 基础方法
- (instancetype)initWithType:(MWAlerterType)type {
    if (self = [super init]) {
        _alerterType = type;
        _hideWhenClear = YES;
        _hideWhenTouchBtn = YES;
        _hideWhenTouchItem = YES;
        _hideWhenTouchOutside = YES;
        _responseTouchOutside = YES;
    }
    return self;
}

/// 构造方法：自定义弹窗
+ (instancetype)alertCustomView:(UIView *)view alertOption:(MWAlerterOption)option hideWhenTouchOutside:(BOOL)hideWhenTouchOutside {
    MWAlerterMaker *maker = [[MWAlerterMaker alloc] initWithType:MWAlerterTypeCustom];
    maker.style.alerterOption = option;
    if ([MWAlerter.delegate respondsToSelector:@selector(makeDefaultAlerterStyle:forAlerterType:)]) {
        [MWAlerter.delegate makeDefaultAlerterStyle:maker.style forAlerterType:maker.alerterType];
    }
    maker.hideWhenTouchOutside = hideWhenTouchOutside;
    maker.style.customView = view;
    return maker;
}

/// 通用按钮中间弹窗
+ (instancetype)alertTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterHandler)leftAction rightTitle:(NSString *)rightTitle rightAction:(MWAlerterHandler)rightAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside {

    MWAlerterMaker *maker = [[MWAlerterMaker alloc] initWithType:MWAlerterTypeCenterNormal];
    if ([MWAlerter.delegate respondsToSelector:@selector(makeDefaultAlerterStyle:forAlerterType:)]) {
        [MWAlerter.delegate makeDefaultAlerterStyle:maker.style forAlerterType:maker.alerterType];
    }
    maker.hideWhenTouchOutside = hideWhenTouchOutside;
    maker.style.margin = UIEdgeInsetsMake(100, 60.5, 100, 60.5);
    maker.style.title = title;
    maker.style.msg = msg;
    maker.style.leftTitle = leftTitle;
    maker.style.leftAction = leftAction;
    maker.style.rightTitle = rightTitle;
    maker.style.rightAction = rightAction;

    
    
    
    //maker.style.dismissBtnStyle = MWAlerterDismissBtnStyleRightTop;
    return maker;
}


/// 通用按钮中间弹窗，有关闭按钮
+ (instancetype)alertTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterHandler)leftAction rightTitle:(NSString *)rightTitle dismissImage:(UIImage *)image dismissBtnStyle:(MWAlerterDismissBtnStyle)dismissStyle  rightAction:(MWAlerterHandler)rightAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside {

    MWAlerterMaker *maker = [[MWAlerterMaker alloc] initWithType:MWAlerterTypeCenterNormal];
    if ([MWAlerter.delegate respondsToSelector:@selector(makeDefaultAlerterStyle:forAlerterType:)]) {
        [MWAlerter.delegate makeDefaultAlerterStyle:maker.style forAlerterType:maker.alerterType];
    }
    maker.hideWhenTouchOutside = hideWhenTouchOutside;
    maker.style.margin = UIEdgeInsetsMake(100, 60.5, 100, 60.5);
    maker.style.title = title;
    maker.style.msg = msg;
    maker.style.leftTitle = leftTitle;
    maker.style.leftAction = leftAction;
    maker.style.rightTitle = rightTitle;
    maker.style.rightAction = rightAction;
    maker.style.dismissBtnStyle = dismissStyle;
    maker.style.dismissImage = image;
    return maker;
}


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
//+ (instancetype)alertInputTextView:(void (^)(UITextView *textView))textViewConfiguration title:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterInputTextViewHandler)leftAction rightTitle:(NSString *)rightTitle rightAction:(MWAlerterInputTextViewHandler)rightAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside {
//    UITextView *textView = UITextView.new;
//    MWAlerterMaker *maker = [MWAlerterMaker alertTitle:title msg:msg leftTitle:leftTitle leftAction:^(MWAlerter *alerter) {
//        if (leftAction) leftAction(alerter, textView);
//    } rightTitle:rightTitle rightAction:^(MWAlerter *alerter) {
//        if (rightAction) rightAction(alerter, textView);
//    } hideWhenTouchOutside:hideWhenTouchOutside];
//    if (textViewConfiguration) textViewConfiguration(textView);
////    MWAlerterSupplementItem *item = [MWAlerterSupplementItem ]
//    textView.frame = CGRectMake(0, 0, Screen_W - 67.5*2 - 52, 46);
//    textView.backgroundColor = GMColor_Text7;
//    textView.module.placeholderLb.text = @"Please enter";
//    textView.module.placeholderLb.textColor = GMColor_Text5;
//    [textView.module.placeholderLb mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.centerY.offset(0);
//        make.left.offset(12);
//    }];
//    textView.font = textView.module.placeholderLb.font = GMFont_Regular(13);
//    textView.textColor = GMColor_Text1;
//    [textView roundCornerRadius:10 borderWidth:0 borderColor:nil];
//    if (textViewConfiguration) textViewConfiguration(textView);
//    MWAlerterSupplementItem *item = [MWAlerterSupplementItem supplementWithContent:textView position:(MWAlerterSupplementPositionBelowMsg) action:nil];
//    item.margin = UIEdgeInsetsMake(18, 0, 20, 0);
//    maker.observeKeyboardEnable = YES;
//    [maker.supplementItems addObject:item];
//    return maker;
//}

/// 构造方法：通用按钮底部弹窗
+ (instancetype)alertSheetTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterHandler)leftAction rightTitle:(NSString *)rightTitle rightAction:(MWAlerterHandler)rightAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside {
    MWAlerterMaker *maker = [[MWAlerterMaker alloc] initWithType:MWAlerterTypeBottomNormal];
    if ([MWAlerter.delegate respondsToSelector:@selector(makeDefaultAlerterStyle:forAlerterType:)]) {
        [MWAlerter.delegate makeDefaultAlerterStyle:maker.style forAlerterType:maker.alerterType];
    }
    maker.hideWhenTouchOutside = hideWhenTouchOutside;
    maker.style.title = title;
    maker.style.msg = msg;
    maker.style.leftTitle = leftTitle;
    maker.style.leftAction = leftAction;
    maker.style.rightTitle = rightTitle;
    maker.style.rightAction = rightAction;
    return maker;
}

/// 构造方法：底部带取消样式的列表选项弹窗
+ (instancetype)alertSheetTitle:(id)title items:(NSArray *)items itemAction:(MWAlerterSelectedItemHandler)itemAction {

    MWAlerterMaker *maker = [[MWAlerterMaker alloc] initWithType:MWAlerterTypeBottomSheet];
    if ([MWAlerter.delegate respondsToSelector:@selector(makeDefaultAlerterStyle:forAlerterType:)]) {
        [MWAlerter.delegate makeDefaultAlerterStyle:maker.style forAlerterType:maker.alerterType];
    }
    maker.style.margin = UIEdgeInsetsMake(100, 0, 0, 0);
    maker.style.title = title;
    maker.style.items = items;
    maker.style.itemAction = itemAction;
    return maker;
}

/// 构造方法：自定义底部弹窗
+ (instancetype)alertCustomSheetTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterHandler)leftAction rightTitle:(NSString *)rightTitle rightAction:(MWAlerterHandler)rightAction items:(id)items itemAction:(MWAlerterSelectedItemHandler)itemAction bottomTitle:(NSString *)bottomTitle bottomAction:(MWAlerterHandler)bottomAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside {

    MWAlerterMaker *maker = [[MWAlerterMaker alloc] initWithType:MWAlerterTypeBottomSheet];
    if ([MWAlerter.delegate respondsToSelector:@selector(makeDefaultAlerterStyle:forAlerterType:)]) {
        [MWAlerter.delegate makeDefaultAlerterStyle:maker.style forAlerterType:maker.alerterType];
    }
    maker.hideWhenTouchOutside = hideWhenTouchOutside;
    maker.style.margin = UIEdgeInsetsMake(100, 0, 0, 0);
    maker.style.title = title;
    maker.style.msg = msg;
    maker.style.leftTitle = leftTitle;
    maker.style.leftAction = leftAction;
    maker.style.rightTitle = rightTitle;
    maker.style.rightAction = rightAction;
    maker.style.items = items;
    maker.style.itemAction = itemAction;
    maker.style.bottomTitle = bottomTitle;
    maker.style.bottomAction = bottomAction;
    return maker;
}

/// 构造方法：控制器弹窗，从下往上位移出现
+ (instancetype)alertChildVc:(UIViewController *)childVc cornerRadius:(CGFloat)cornerRadius height:(CGFloat)height toParentVc:(UIViewController *)parentVc {
    if (!childVc || !parentVc || height <= 0) {
        NSLog(@"【MWAlerter】alertChildVc错误，childVc = %@，parentVc = %@，height = %g --------------------------", childVc, parentVc, height);
        return nil;
    }
    MWAlerterMaker *maker = [[MWAlerterMaker alloc] initWithType:MWAlerterTypeBottomViewController];
    if ([MWAlerter.delegate respondsToSelector:@selector(makeDefaultAlerterStyle:forAlerterType:)]) {
        [MWAlerter.delegate makeDefaultAlerterStyle:maker.style forAlerterType:maker.alerterType];
    }
    maker.style.backgroundColor = nil;
    maker.style.interactiveOptions = MWAlerterInteractiveOptionDown | MWAlerterInteractiveOptionEdgeLeft;
    maker.style.item_H = height;
    maker.style.cornerRadius = cornerRadius;
    maker.style.childVc = childVc;
    maker.style.parentVc = parentVc;
    return maker;
}


#pragma mark - Setter
/// 引用对象
- (void)setReferenceObj:(id)referenceObj {
    if (_referenceObj == referenceObj) return;
    if (!self.alerter) return;
    [NSNotificationCenter.defaultCenter removeObserver:self.alerter name:@"MWAlerterNotificationProxyDealloc" object:nil];
    _referenceObj = referenceObj;
    if (!referenceObj) return;
    MWAlerterWeakProxy *proxy = MWAlerterWeakProxy.new;
    objc_setAssociatedObject(referenceObj, MWAlerterProxyKey, proxy, OBJC_ASSOCIATION_RETAIN);
    [NSNotificationCenter.defaultCenter addObserver:self.alerter selector:@selector(referenceObjDidRelease) name:@"MWAlerterNotificationProxyDealloc" object:proxy];
}

/// 键盘监听
- (void)setObserveKeyboardEnable:(BOOL)observeKeyboardEnable {
    if (_observeKeyboardEnable != observeKeyboardEnable) {
        _observeKeyboardEnable = observeKeyboardEnable;
        if (observeKeyboardEnable) {
            [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
            [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
        } else {
            [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillShowNotification object:nil];
            [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillHideNotification object:nil];
        }
    }
}


#pragma mark - Getter
- (NSMutableArray<MWAlerterSupplementItem *> *)supplementItems {
    if (!_supplementItems) {
        _supplementItems = NSMutableArray.array;
    }
    return _supplementItems;
}

- (MWAlerterStyle *)style { 
    if (!_style) {
        _style = MWAlerterStyle.new;
    }
    return _style;
}

- (MWAlerterType)alerterType {
    return _alerterType;
}


#pragma mark - 键盘监听
/// 键盘弹出
- (void)keyboardWillShow:(NSNotification *)noti {
    [self.alerter performSelector:@selector(keyboardWillShow:) withObject:noti];
}

/// 键盘收起
- (void)keyboardWillHide:(NSNotification *)noti {
    [self.alerter performSelector:@selector(keyboardWillHide:) withObject:noti];
}


@end
