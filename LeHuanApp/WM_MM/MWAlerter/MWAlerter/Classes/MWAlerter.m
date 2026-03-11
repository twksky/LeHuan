//
//  MWAlerter.m
//  MWAlerter
//
//  Created by apple on 2020/12/24.
//

#import "MWAlerter.h"
#import <objc/runtime.h>
#import <Masonry/Masonry.h>
#import "MWMenuContentView.h"
#import "MWAlerterNormalView.h"
#import "MWAlerterSheetView.h"
#import "MWAlerterSheetNormalView.h"

@interface MWAlerter () <MWAlerterProtocol>

/** 隐藏原因 */
@property (nonatomic, assign) MWAlerterHideReason  hideReason;

/** 记录上一个Push的MWAlerter对象 */
@property (nonatomic, weak) MWAlerter    *prev;

/** 记录下一个Push的MWAlerter对象 */
@property (nonatomic, weak) MWAlerter    *next;

/** MWAlerterMaker */
@property (nonatomic, strong) MWAlerterMaker    *maker;

/** 内容容器弱引用 */
@property (nonatomic, weak) UIButton            *contentView;

/** 对内容容器进行强引用 */
@property (nonatomic, strong) UIButton          *strongContentView;

/** view */
@property (nonatomic, weak) UIView              *alertView;

/** targetView */
@property (nonatomic, weak) MWAlerterView       *targetView;

/** 同时响应手势的scrollView */
@property (nonatomic, weak) UIScrollView        *simultaneouslyPanScrollView;

/** 菜单元素数组 */
@property (nonatomic, strong) NSArray <MWMenuItem *> *menuItems;

/** 记录隐藏前的透明度，用于恢复 */
@property (nonatomic, assign) CGFloat         targetViewAlpha;

/** 记录是否正在释放，避免重复调用 */
@property (nonatomic, assign) BOOL            isRelease;

@end

/// 清空弹窗的通知
static NSString * const MWAlerterClearNotification = @"MWAlerterClearNotification";
/// 弹出弹窗的通知
static NSString * const MWAlerterShowNotification = @"MWAlerterShowNotification";
/// 隐藏弹窗的通知
static NSString * const MWAlerterHideNotification = @"MWAlerterHideNotification";
/// 隐藏弹窗Category的通知
static NSString * const MWAlerterHideCategoryNotification = @"MWAlerterHideCategoryNotification";
/// 更新弹窗的通知
static NSString * const MWAlerterUpdateNotification = @"MWAlerterUpdateNotification";

@implementation MWAlerter

#pragma mark - 构造弹窗
/// 构造方法：自定义弹窗
+ (instancetype)alertCustomView:(UIView *)view alertOption:(MWAlerterOption)option hideWhenTouchOutside:(BOOL)hideWhenTouchOutside {
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:view alertOption:option hideWhenTouchOutside:hideWhenTouchOutside];
    return [self alertMaker:maker];
}

/// 通用按钮中间弹窗
+ (instancetype)alertTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterHandler)leftAction rightTitle:(NSString *)rightTitle rightAction:(MWAlerterHandler)rightAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside {
    MWAlerterMaker *maker = [MWAlerterMaker alertTitle:title msg:msg leftTitle:leftTitle leftAction:leftAction rightTitle:rightTitle rightAction:rightAction hideWhenTouchOutside:hideWhenTouchOutside];
    return [self alertMaker:maker];
}



+ (instancetype)alertTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterHandler)leftAction rightTitle:(NSString *)rightTitle dismissImage:(UIImage *)image dismissBtnStyle:(MWAlerterDismissBtnStyle)dismissStyle  rightAction:(MWAlerterHandler)rightAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside {
    MWAlerterMaker *maker = [MWAlerterMaker alertTitle:title msg:msg leftTitle:leftTitle leftAction:leftAction rightTitle:rightTitle dismissImage:image dismissBtnStyle:dismissStyle rightAction:rightAction hideWhenTouchOutside:hideWhenTouchOutside];
    return [self alertMaker:maker];
}

/// 构造方法：通用按钮底部弹窗
+ (instancetype)alertSheetTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterHandler)leftAction rightTitle:(NSString *)rightTitle rightAction:(MWAlerterHandler)rightAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside {
    MWAlerterMaker *maker = [MWAlerterMaker alertSheetTitle:title msg:msg leftTitle:leftTitle leftAction:leftAction rightTitle:rightTitle rightAction:rightAction hideWhenTouchOutside:hideWhenTouchOutside];
    return [self alertMaker:maker];
}

/// 构造方法：底部带取消样式的列表选项弹窗
+ (instancetype)alertSheetTitle:(id)title items:(NSArray *)items itemAction:(MWAlerterSelectedItemHandler)itemAction {
    MWAlerterMaker *maker = [MWAlerterMaker alertSheetTitle:title items:items itemAction:itemAction];
    return [self alertMaker:maker];
}

/// 构造方法：自定义底部弹窗
+ (instancetype)alertCustomSheetTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterHandler)leftAction rightTitle:(NSString *)rightTitle rightAction:(MWAlerterHandler)rightAction items:(id)items itemAction:(MWAlerterSelectedItemHandler)itemAction bottomTitle:(NSString *)bottomTitle bottomAction:(MWAlerterHandler)bottomAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside {
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomSheetTitle:title msg:msg leftTitle:leftTitle leftAction:leftAction rightTitle:rightTitle rightAction:rightAction items:items itemAction:itemAction bottomTitle:bottomTitle bottomAction:bottomAction hideWhenTouchOutside:hideWhenTouchOutside];
    return [self alertMaker:maker];
}

/// 控制器弹窗
+ (instancetype)alertChildVc:(UIViewController *)childVc cornerRadius:(CGFloat)cornerRadius height:(CGFloat)height toParentVc:(UIViewController *)parentVc {
    MWAlerterMaker *maker = [MWAlerterMaker alertChildVc:childVc cornerRadius:cornerRadius height:height toParentVc:parentVc];
    return [self alertMaker:maker];
}

#pragma mark - Getter
/// 代理设置
static Class _delegate;
+ (void)setDelegate:(Class<MWAlerterDelegate>)delegate {
    _delegate = delegate;
}
+ (Class<MWAlerterDelegate>)delegate {
    return _delegate;
}

/// 容器
- (UIButton *)contentView {
    if (!_contentView) {
        UIButton *btn = [[UIButton alloc] initWithFrame:UIScreen.mainScreen.bounds];
        _contentView = btn;
        self.strongContentView = btn;
        [_contentView addTarget:self action:@selector(touchAction) forControlEvents:(UIControlEventTouchUpInside)];
//        objc_setAssociatedObject(_contentView, "MWAlerter", self, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    return _contentView;
}

/// 获取指定Id的弹窗，如果不存在返回nil
+ (instancetype)getAlerterId:(int64_t)alerterId {
    if (alerterId > 0) {
        for (int i = 0; i < MWAlerter.currentMakers.count; i++) {
            MWAlerter *alerter = MWAlerter.currentMakers[i];
            if (alerterId == alerter.maker.alerterId) {
                return alerter;
            }
        }
    }
    return nil;
}

/// 保存当前正在显示的弹窗
+ (NSMutableArray <MWAlerter *> *)currentMakers {
    static NSMutableArray *makers;
    if (!makers) {
        makers = NSMutableArray.array;
    }
    return makers;
}

/// 过滤弹窗
- (BOOL)shouldAlert {
    // 过滤相同Id的弹窗
    if (self.maker.alerterId > 0) {
        // 复制一份出来，否则hide方法对数组删除操作会引起奔溃
        NSArray *currentMakers = MWAlerter.currentMakers.copy;
        for (MWAlerter *alerter in currentMakers) {
            //
            UIView *targetView = alerter->_contentView ?: alerter.targetView;
            if (!targetView.superview) {
                alerter.hideReason = MWAlerterHideReasonByReferenceObjRelease;
                [alerter hide];
                continue;
            }
            if (self.maker.alerterId == alerter.maker.alerterId) {
                return NO;
            }
        }
    }
    // 根据优先级过滤弹窗
    if (self.maker.hideLevel > 0) {
        for (MWAlerter *alerter in MWAlerter.currentMakers) {
            // 当前展示的弹窗有超过hidePriority优先级的，则忽略自己
            if (alerter.maker.level >= self.maker.hideLevel) {
                return NO;
            }
        }
    }
    return YES;
}

/// 获取弹窗的默认父视图
- (UIView *)superViewForAlertMaker:(MWAlerterMaker *)maker {
    if (maker.superView) return maker.superView;
    if ([MWAlerter.delegate respondsToSelector:@selector(defaultSuperViewForAlertMaker:)]) {
        return [[MWAlerter delegate] defaultSuperViewForAlertMaker:maker];
    }
//    return Global_LH_Windows;
    return ((UIWindowScene *)[[UIApplication sharedApplication].connectedScenes anyObject]).keyWindow;
}


#pragma mark - Push弹窗
- (instancetype)pushAlerterMaker:(MWAlerterMaker *)maker {
    MWAlerter *alerter = [MWAlerter alertMaker:maker];
    if (!alerter) return nil;

    MWAlerter *nextAlt = self;
    while (nextAlt.next) {
        nextAlt = nextAlt.next;
    }
    nextAlt.next = alerter;
    alerter.prev = nextAlt;
    nextAlt.hideReason = MWAlerterHideReasonByPushAlerter;
    if (nextAlt.maker.willHideHandle) nextAlt.maker.willHideHandle(nextAlt, MWAlerterHideReasonByPushAlerter);
    [nextAlt hideAnimate:NO removeWhenCompletion:NO];
    return alerter;
}

#pragma mark - Maker弹窗
+ (instancetype)alertMaker:(MWAlerterMaker *)maker {
    MWAlerter *alerter = MWAlerter.new;
    alerter.maker = maker;
    [alerter.maker performSelector:@selector(setAlerter:) withObject:alerter];
    // 让外部代理拦截Style，进行统一处理
    if ([_delegate respondsToSelector:@selector(willAlertMaker:)]) {
        [_delegate willAlertMaker:maker];
    }
    // 过滤不需要展示的弹窗
    if (!alerter.shouldAlert) return nil;
    
    MWAlerterStyle *style = maker.style;
    UIView *headerView = style.headerView;
    switch (maker.alerterType) {
            // 控制器弹窗
        case MWAlerterTypeBottomViewController: {
            if (!maker.referenceObj) maker.referenceObj = style.childVc;
            // 添加到父控制器
            [style.parentVc addChildViewController:style.childVc];
            [style.childVc didMoveToParentViewController:style.parentVc];
            UIView *childView = style.childVc.view;
            if (!maker.superView) maker.superView = style.parentVc.view;
            alerter.targetView = childView;
            childView.frame = CGRectMake(0, UIScreen.mainScreen.bounds.size.height + style.headerView.frame.size.height, UIScreen.mainScreen.bounds.size.width, style.item_H);
            headerView.frame = CGRectMake(style.headerOffset.x, UIScreen.mainScreen.bounds.size.height + headerView.frame.size.height, UIScreen.mainScreen.bounds.size.width, headerView.frame.size.height);
            // 圆角处理
            if (style.cornerRadius > 0) {
                [alerter roundView:childView cornerRadius:style.cornerRadius];
            }
            // 容器处理
            if (maker.responseTouchOutside) {
                alerter.contentView.backgroundColor = style.backgroundColor;
                [alerter.contentView addSubview:childView];
                [alerter alertView:alerter.contentView];
            } else {
                [alerter alertView:childView];
            }
            // 动画
            CGRect frame = CGRectMake(0, 0, UIScreen.mainScreen.bounds.size.width, style.item_H);
            frame.origin.x += style.offset.x;
            frame.origin.y = UIScreen.mainScreen.bounds.size.height - frame.size.height + style.offset.y + style.headerView.frame.size.height;
            [UIView animateWithDuration:maker.style.animationDuration animations:^{
                headerView.frame = CGRectMake(style.headerOffset.x, frame.origin.y - headerView.frame.size.height + style.headerOffset.y, headerView.frame.size.width, headerView.frame.size.height);
                childView.frame = frame;
            }];
        }
            break;
            
            // Sheet通用弹窗
        case MWAlerterTypeBottomNormal: {
            MWAlerterSheetNormalView *sheetView = [[MWAlerterSheetNormalView alloc] initWithMaker:maker];
            if (!sheetView) return nil;
            headerView.frame = CGRectMake(style.headerOffset.x, UIScreen.mainScreen.bounds.size.height + headerView.frame.size.height, UIScreen.mainScreen.bounds.size.width, headerView.frame.size.height);
            sheetView.delegate = alerter;
            alerter.contentView.backgroundColor = style.backgroundColor;
            [alerter.contentView addSubview:sheetView];
            alerter.targetView = sheetView;
            if (!maker.referenceObj) maker.referenceObj = alerter.targetView;
            [alerter alertView:alerter.contentView];
            UIView *superView = [alerter superViewForAlertMaker:maker];
            [superView addSubview:alerter.contentView];
            CGRect frame = sheetView.frame;
            frame.origin.x += style.offset.x;
            frame.origin.y = UIScreen.mainScreen.bounds.size.height - frame.size.height + style.offset.y;
            // 处理圆角
            if (style.cornerRadius > 0 ) {
                [alerter roundView:sheetView cornerRadius:style.cornerRadius];
            }
            [UIView animateWithDuration:0.25 animations:^{
                sheetView.frame = frame;
                style.headerView.frame = CGRectMake(style.headerOffset.x, frame.origin.y - style.headerView.frame.size.height + style.headerOffset.y, style.headerView.frame.size.width, style.headerView.frame.size.height);
            }];
        }
            break;
            // Sheet弹窗
        case MWAlerterTypeBottomSheet:
        case MWAlerterTypeBottomItem: {
            MWAlerterSheetView *sheetView = [[MWAlerterSheetView alloc] initWithMaker:maker];
            if (!sheetView) return nil;
            headerView.frame = CGRectMake(style.headerOffset.x, UIScreen.mainScreen.bounds.size.height + headerView.frame.size.height, UIScreen.mainScreen.bounds.size.width, headerView.frame.size.height);
            sheetView.delegate = alerter;
            alerter.contentView.backgroundColor = style.backgroundColor;
            [alerter.contentView addSubview:sheetView];
            alerter.targetView = sheetView;
            if (!maker.referenceObj) maker.referenceObj = alerter.targetView;
            [alerter alertView:alerter.contentView];
            CGRect frame = sheetView.frame;
            frame.origin.x += style.offset.x;
            frame.origin.y = UIScreen.mainScreen.bounds.size.height - frame.size.height + style.offset.y;
            // 处理圆角
            if (style.cornerRadius > 0 ) {
                [alerter roundView:sheetView cornerRadius:style.cornerRadius];
            }
            [UIView animateWithDuration:0.25 animations:^{
                sheetView.frame = frame;
                style.headerView.frame = CGRectMake(style.headerOffset.x, frame.origin.y - style.headerView.frame.size.height + style.headerOffset.y, style.headerView.frame.size.width, style.headerView.frame.size.height);
            }];
        }
            break;
            
            // 中间Normal弹窗
        case MWAlerterTypeCenterNormal: {
            MWAlerterNormalView *normalView = [[MWAlerterNormalView alloc] initWithMaker:maker];
            if (!normalView) return nil;
            normalView.delegate = alerter;
            alerter.targetView = normalView;
            // 容器处理
            if (maker.responseTouchOutside) {
                alerter.contentView.backgroundColor = style.backgroundColor;
                [alerter.contentView addSubview:normalView];
                [normalView mas_makeConstraints:^(MASConstraintMaker *make) {

                    make.centerX.offset(style.offset.x);
                    make.centerY.offset(style.offset.y);
                    make.width.offset(UIScreen.mainScreen.bounds.size.width - style.margin.left - style.margin.right);
                }];
                if (!maker.referenceObj) maker.referenceObj = normalView;
                [alerter alertView:alerter.contentView];
            } else {
                UIView *superView = [alerter superViewForAlertMaker:maker];
                [superView addSubview:normalView];
                [normalView mas_makeConstraints:^(MASConstraintMaker *make) {

                    make.centerX.offset(style.offset.x);
                    make.centerY.offset(style.offset.y);
                    make.width.offset(UIScreen.mainScreen.bounds.size.width - style.margin.left - style.margin.right);
                }];
//                if (!maker.referenceObj) maker.referenceObj = normalView;
                [alerter alertView:normalView];
            }

        }
            break;

            // 自定义弹窗
        case MWAlerterTypeCustom: {

            UIView *customView = maker.style.customView;
            if (!customView) {
                NSLog(@"-------------------------- MWAlerterTypeCustom错误，customView = %@ --------------------------", customView);
                return nil;
            }
            alerter.targetView = customView;
            if (!maker.referenceObj) maker.referenceObj = alerter.targetView;
            if (maker.responseTouchOutside) {
                alerter.contentView.backgroundColor = style.backgroundColor;
                [alerter.contentView addSubview:customView];
                [alerter alertView:alerter.contentView];
            } else {
                [alerter alertView:customView];
            }
            CGRect frame = customView.frame;
            switch (maker.style.alerterOption) {
                    // 底部弹出
                case MWAlerterOptionBottom: {
                    // 圆角处理
                    if (style.cornerRadius > 0) {
                        [alerter roundView:customView cornerRadius:style.cornerRadius];
                    }
                    frame.origin.x += style.offset.x;
                    frame.origin.y = UIScreen.mainScreen.bounds.size.height - frame.size.height + style.offset.y;
                    if(maker.style.animationDuration <= 0){
                        customView.frame = frame;
                    }else{
                        [UIView animateWithDuration:maker.style.animationDuration animations:^{
                            customView.frame = frame;
                        }];
                    }
                    
                }
                    break;
                    // 顶部弹出
                case MWAlerterOptionTop: {
                    // 圆角处理
                    if (style.cornerRadius > 0) {
                        customView.layer.cornerRadius = style.cornerRadius;
                        customView.layer.masksToBounds = YES;
                    }
                    frame.origin.x += style.offset.x;
                    frame.origin.y = style.offset.y;
                    [UIView animateWithDuration:maker.style.animationDuration delay:0 options:UIViewAnimationOptionCurveEaseOut animations:^{
                        customView.frame = frame;
                    } completion:nil];
                }
                    break;
                    // 中间弹出
                default: {
                    // 圆角处理
                    if (style.cornerRadius > 0) {
                        customView.layer.cornerRadius = style.cornerRadius;
                        customView.layer.masksToBounds = YES;
                    }
                    if (frame.size.width > 0) {
                        frame.origin.x = (style.offset.x + (UIScreen.mainScreen.bounds.size.width - frame.size.width)/2);
                        frame.origin.y = (style.offset.y + (UIScreen.mainScreen.bounds.size.height - frame.size.height)/2);
                        customView.frame = frame;
                    } else {
                        [customView mas_makeConstraints:^(MASConstraintMaker *make) {
                            make.centerX.offset(maker.style.offset.x);
                            make.centerY.offset(maker.style.offset.y);
                        }];
                    }
                }
                    break;
            }
        }
            break;
            
        default:
            break;
    }
    // 加入侧滑交互手势
    if (style.interactiveOptions & MWAlerterInteractiveOptionEdgeLeft) {
        UIScreenEdgePanGestureRecognizer *pan = [[UIScreenEdgePanGestureRecognizer alloc] initWithTarget:alerter action:@selector(panAction:)];
        pan.edges = UIRectEdgeLeft;
        [alerter.targetView addGestureRecognizer:pan];
    }
    // 加入下拉手势
    if (style.interactiveOptions & MWAlerterInteractiveOptionDown) {
        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:alerter action:@selector(panAction:)];
        pan.delegate = alerter;
        [alerter.targetView addGestureRecognizer:pan];
    }
    // 添加通知
    if (maker.hideWhenClear) {
        [NSNotificationCenter.defaultCenter addObserver:alerter selector:@selector(hide) name:MWAlerterClearNotification object:nil];
    }
    if (alerter.maker.alerterId > 0) {
        [NSNotificationCenter.defaultCenter addObserver:alerter selector:@selector(alerterHideNotification:) name:MWAlerterHideNotification object:nil];
    }
    if (alerter.maker.alerterCategory > 0) {
        [NSNotificationCenter.defaultCenter addObserver:alerter selector:@selector(alerterHideCategoryNotification:) name:MWAlerterHideCategoryNotification object:nil];
    }
    [NSNotificationCenter.defaultCenter postNotificationName:MWAlerterShowNotification object:alerter];
    [NSNotificationCenter.defaultCenter addObserver:alerter selector:@selector(alerterShowNotification:) name:MWAlerterShowNotification object:nil];
    [NSNotificationCenter.defaultCenter addObserver:alerter selector:@selector(alerterUpdateNotification:) name:MWAlerterUpdateNotification object:nil];
    [MWAlerter.currentMakers addObject:alerter];
    return alerter;
}


#pragma mark - Menu弹窗
+ (MWAlerter *)alertMenuItems:(NSArray<MWMenuItem *> *)items style:(MWMenuStyle *)style anchorPoint:(CGPoint)anchorPoint {

    MWAlerter *alerter = self.new;
    MWMenuContentView *menuView = MWMenuContentView.new;
    [menuView attachItems:items style:style anchorPoint:anchorPoint];
    if (style.responseEventOutside) {
        [alerter.contentView addSubview:menuView];
        [alerter alertView:alerter.contentView];
    } else {
        [alerter alertView:menuView];
//        objc_setAssociatedObject(menuView, "MWAlerter", alerter, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    if (style.duration > 0) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(style.duration * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [alerter hideAnimate];
        });
    }
    [MWAlerter.currentMakers addObject:alerter];
    return alerter;
}

+ (MWAlerter *)alertMenuItems:(NSArray <MWMenuItem *> *)items style:(MWMenuStyle *)style anchorView:(UIView *)anchorView {
    MWAlerter *alerter = self.new;
    MWMenuContentView *menuView = MWMenuContentView.new;
    [menuView attachItems:items style:style anchorView:anchorView];
    if (style.responseEventOutside) {
        [alerter.contentView addSubview:menuView];
        [alerter alertView:alerter.contentView];
    } else {
        [alerter alertView:menuView];
//        objc_setAssociatedObject(menuView, "MWAlerter", alerter, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    if (style.duration > 0) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(style.duration * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [alerter hideAnimate];
        });
    }
    [MWAlerter.currentMakers addObject:alerter];
    return alerter;
}


#pragma mark - 显示/隐藏
/// 显示
- (void)alertView:(UIView *)alertView {
    if (!self.targetView) self.targetView = alertView;
    alertView.alpha = 0;
    alertView.viewLevel = self.maker.level;
    UIView *superView = [self superViewForAlertMaker:self.maker];
    UIView *headerView = self.maker.style.headerView;
    if (headerView) {
        if (alertView == _contentView) {
            [alertView insertSubview:headerView atIndex:0];
        } else {
            [superView addSubview:headerView];
        }
        // 头部圆角处理
        if (self.maker.style.headerCornerRadius > 0) {
            [self roundView:headerView cornerRadius:self.maker.style.headerCornerRadius];
        }
    }
    [superView addSubview:alertView];
    [UIView animateWithDuration:self.maker.style.animationDuration animations:^{
        alertView.alpha = 1;
        headerView.alpha = 1;
    }];
    // 解除对ContentView和customView的强引用，以达到视图被移除时自动释放alerter的目的
    _strongContentView = nil;
    _maker.style.customView = nil;
}

- (void)show {
    switch (self.maker.alerterType) {
        case MWAlerterTypeBottomSheet:
        case MWAlerterTypeBottomItem:
        case MWAlerterTypeBottomViewController: {
            UIView *contentView = _contentView;
            contentView.backgroundColor = self.maker.style.backgroundColor;
            CGRect frame = self.targetView.frame;
            frame.origin.y = UIScreen.mainScreen.bounds.size.height - frame.size.height + self.maker.style.offset.y;
            self.targetView.frame = frame;
        }
            break;
            
        default:
            self.targetView.alpha = self.targetViewAlpha;
            break;
    }
}

/// 隐藏指定Id的弹窗
+ (void)hideAlerterId:(int64_t)alerterId {
    [NSNotificationCenter.defaultCenter postNotificationName:MWAlerterHideNotification object:@(alerterId)];
}

/// 隐藏指定类别的弹窗（一组）
+ (void)hideAlerterCategory:(int64_t)alerterCategory {
    [NSNotificationCenter.defaultCenter postNotificationName:MWAlerterHideCategoryNotification object:@(alerterCategory)];
}

/// 隐藏
- (void)hide {
    self.isRelease = YES;
    if (self.hideReason == MWAlerterHideReasonByHideMethod) {
        if (self.maker.willHideHandle) {
            self.maker.willHideHandle(self, self.hideReason);
        }
    }
    self.next.prev = self.prev;
    self.prev.next = self.next;
    [self.prev show];
    if ([MWAlerter.currentMakers containsObject:self]) {
        [MWAlerter.currentMakers removeObject:self];
    }
    if (self.maker.style.childVc) {
        // 移除子控制器
        if (self.maker.style.childVc.view.superview) [self.maker.style.childVc.view removeFromSuperview];
        [self.maker.style.childVc removeFromParentViewController];
    }
    if (self.maker.style.customView.superview) {
        [self.maker.style.customView removeFromSuperview];
        self.maker.style.customView = nil;
    }
    if (self.maker.style.headerView.superview) {
        [self.maker.style.headerView removeFromSuperview];
        self.maker.style.headerView = nil;
    }
    if (_contentView) {
//        objc_setAssociatedObject(_contentView, "MWAlerter", nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        if (_contentView.superview) [_contentView removeFromSuperview];
        _contentView = nil;
    }
    if (self.maker.didHideHandle) {
        self.maker.didHideHandle(self, self.hideReason);
    }
}

/// 动画隐藏并移除视图
- (void)hideAnimate {
    [self hideAnimate:YES removeWhenCompletion:YES];
}

- (void)hideAnimate:(BOOL)animate {
    animate ? [self hideAnimate] : [self hide];
}

/// 动画隐藏
- (void)hideAnimate:(BOOL)animate removeWhenCompletion:(BOOL)removeWhenCompletion {
    self.isRelease = YES;
    switch (self.maker.alerterType) {
        case MWAlerterTypeBottomSheet:
        case MWAlerterTypeBottomItem:
        case MWAlerterTypeBottomViewController: {
            if (animate) {
                [UIView animateWithDuration:self.maker.style.animationDuration animations:^{
                    self->_contentView.backgroundColor = nil;
                    CGRect frame = self.targetView.frame;
                    CGRect headerFrame = self.maker.style.headerView.frame;
                    frame.origin.y = UIScreen.mainScreen.bounds.size.height + headerFrame.size.height;
                    headerFrame.origin.y = UIScreen.mainScreen.bounds.size.height;
                    self.targetView.frame = frame;
                    self.maker.style.headerView.frame = headerFrame;
                    if (removeWhenCompletion) [self.prev show];
                } completion:^(BOOL finished) {
                    if (removeWhenCompletion) [self hide];
                }];
            } else {
                if (removeWhenCompletion) {
                    [self hide];
                } else {
                    _contentView.backgroundColor = nil;
                    CGRect frame = self.targetView.frame;
                    frame.origin.y = UIScreen.mainScreen.bounds.size.height;
                    self.targetView.frame = frame;
                }
            }
        }
            break;
            
        default:
            self.targetViewAlpha = self.targetView.alpha;
            self.targetView.alpha = 0;
            self.maker.style.headerView.alpha = 0;
            if (removeWhenCompletion) [self hide];
//            [UIView animateWithDuration:self.maker.style.animationDuration animations:^{
//                self.targetView.alpha = 0;
//            } completion:^(BOOL finished) {
//                [self hide];
//            }];
            break;
    }
}

/// 清空弹窗
+ (void)clear {
    [NSNotificationCenter.defaultCenter postNotificationName:MWAlerterClearNotification object:nil];
}


#pragma mark - 点击事件
/// 点击隐藏
- (void)touchAction {
    if (self.maker.touchOutsideHandle) {
        self.maker.touchOutsideHandle(self);
    }
    if (self.maker.hideWhenTouchOutside) {
        self.hideReason = MWAlerterHideReasonByOutsideClick;
        if (self.maker.willHideHandle) self.maker.willHideHandle(self, MWAlerterHideReasonByOutsideClick);
        [self hideAnimate];
    }
}

/// 点击左按钮
- (void)leftBtnActionOnAlertView:(UIView *)alertView{
    if (self.maker.style.leftAction) {
        __weak typeof(self) weakSelf = self;
        self.maker.style.leftAction(weakSelf);
    }
    if (self.maker.hideWhenTouchBtn) {
        self.hideReason = MWAlerterHideReasonByLeftBtnClick;
        if (self.maker.willHideHandle) self.maker.willHideHandle(self, MWAlerterHideReasonByLeftBtnClick);
        [self hideAnimate];
    }
}

/// 点击右按钮
- (void)rightBtnActionOnAlertView:(UIView *)alertView {
    if (self.maker.style.rightAction) {
        __weak typeof(self) weakSelf = self;
        self.maker.style.rightAction(weakSelf);
    }
    if (self.maker.hideWhenTouchBtn) {
        self.hideReason = MWAlerterHideReasonByRightBtnClick;
        if (self.maker.willHideHandle) self.maker.willHideHandle(self, MWAlerterHideReasonByRightBtnClick);
        [self hideAnimate];
    }
}

/// 点击X按钮
- (void)dismissBtnActionOnAlertView:(UIView *)alertView {
    self.hideReason = MWAlerterHideReasonByExitBtnClick;
    if (self.maker.willHideHandle) self.maker.willHideHandle(self, MWAlerterHideReasonByExitBtnClick);
    [self hideAnimate];
}

/// 点击Supplement
- (void)supplementActionOnAlertView:(UIView *)alertView item:(MWAlerterSupplementItem *)item {
    if (item.action) {
        item.action(self);
    }
}

/// 点击底部按钮
- (void)bottomBtnActionOnAlertView:(UIView *)alertView {
    if (self.maker.style.bottomAction) {
        __weak typeof(self) weakSelf = self;
        self.maker.style.bottomAction(weakSelf);
    }
    if (self.maker.hideWhenTouchBtn) {
        self.hideReason = MWAlerterHideReasonByBottomBtnClick;
        if (self.maker.willHideHandle) self.maker.willHideHandle(self, MWAlerterHideReasonByBottomBtnClick);
        [self hideAnimate];
    }
}

/// 选中Item
- (void)alertView:(UIView *)alertView didSelectItemAtIndex:(NSInteger)index {
    if (self.maker.style.itemAction) {
        __weak typeof(self) weakSelf = self;
        self.maker.style.itemAction(weakSelf, index);
    }
    if (self.maker.hideWhenTouchItem) {
        self.hideReason = MWAlerterHideReasonByItemClick;
        if (self.maker.willHideHandle) self.maker.willHideHandle(self, MWAlerterHideReasonByItemClick);
        [self hideAnimate];
    }
}


#pragma mark - 通知
/// 收到有弹窗弹出的通知
- (void)alerterShowNotification:(NSNotification *)notification {
    MWAlerter *alerter = notification.object;
    if (self.maker.hideLevel <= 0) return;
    if (alerter.maker.level >= self.maker.hideLevel) {
        self.hideReason == MWAlerterHideReasonByHideLevel;
        if (self.maker.willHideHandle) self.maker.willHideHandle(self, self.hideReason);
        [self hide];
    }
}

/// 收到隐藏弹窗的通知
- (void)alerterHideNotification:(NSNotification *)notification {
    NSNumber *alerterId = notification.object;
    if (self.maker.alerterId == alerterId.longLongValue) [self hide];
}

/// 收到隐藏弹窗Category的通知
- (void)alerterHideCategoryNotification:(NSNotification *)notification {
    NSNumber *alerterCategory = notification.object;
    if (self.maker.alerterCategory == alerterCategory.longLongValue) [self hide];
}

/// 收到更新弹窗的通知
- (void)alerterUpdateNotification:(NSNotification *)notification {
    NSNumber *alerterId = notification.object;
    if (self.maker.alerterId == alerterId.longLongValue) [self update];
}

/// 引用对象释放
- (void)referenceObjDidRelease {
    self.hideReason = MWAlerterHideReasonByReferenceObjRelease;
    if (self.maker.willHideHandle) self.maker.willHideHandle(self, MWAlerterHideReasonByReferenceObjRelease);
    [self hideAnimate];
}


#pragma mark - 手势交互
- (void)panAction:(UIPanGestureRecognizer *)pan {
    
    CGFloat progress;
    if ([pan isKindOfClass:UIScreenEdgePanGestureRecognizer.class]) {
        // 侧滑返回
        progress = fabs([pan translationInView:UIApplication.sharedApplication.keyWindow].x / UIApplication.sharedApplication.keyWindow.bounds.size.width);
    } else {
        // 下拉返回
        CGFloat y = [pan translationInView:UIApplication.sharedApplication.keyWindow].y;
        if (y < 0) y = 0;
        progress = y / UIApplication.sharedApplication.keyWindow.bounds.size.width;
    }
    if (progress > 1) progress = 1;

    switch (pan.state) {
        case UIGestureRecognizerStateBegan: {
            if (self.simultaneouslyPanScrollView) {
                CGFloat inset = self.simultaneouslyPanScrollView.contentInset.top;
                if (@available(iOS 11.0, *)) {
                    inset += self.simultaneouslyPanScrollView.adjustedContentInset.top;
                }
                self.simultaneouslyPanScrollView.scrollEnabled = NO;
                self.simultaneouslyPanScrollView.contentOffset = CGPointMake(self.simultaneouslyPanScrollView.contentOffset.x, -inset);
                self.simultaneouslyPanScrollView.scrollEnabled = YES;
            }
        }
            break;
            
        case UIGestureRecognizerStateChanged: {
            CGRect frame = self.targetView.frame;
            frame.origin.y = UIScreen.mainScreen.bounds.size.height - (self.targetView.frame.size.height - self.targetView.frame.size.height * progress/2) + self.maker.style.offset.y;
            self.targetView.frame = frame;
        }
            break;
            
        case UIGestureRecognizerStateCancelled:
        case UIGestureRecognizerStateEnded:
            self.simultaneouslyPanScrollView = nil;
            if(progress > 0.5) {
                [self hideAnimate];
            } else {
                CGRect frame = self.targetView.frame;
                frame.origin.y = UIScreen.mainScreen.bounds.size.height - self.targetView.frame.size.height + self.maker.style.offset.y;
                [UIView animateWithDuration:self.maker.style.animationDuration animations:^{
                    self.targetView.frame = frame;
                }];
            }
        default:
            break;
    }
}


#pragma mark - UIGestureRecognizerDelegate
- (BOOL)gestureRecognizerShouldBegin:(UIPanGestureRecognizer *)gestureRecognizer {
    CGPoint velocity = [gestureRecognizer velocityInView:gestureRecognizer.view];
    if (velocity.y < 0) {
        self.simultaneouslyPanScrollView = nil;
        return NO;
    }
    if (velocity.x == 0 || fabs(velocity.y / velocity.x) > 1.4) {
        if (self.maker.gestureRecognizerShouldBegin) {
            return self.maker.gestureRecognizerShouldBegin(self, gestureRecognizer);
        }
        return YES;
    }
    self.simultaneouslyPanScrollView = nil;
    return NO;
}

- (BOOL)gestureRecognizer:(UIPanGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIPanGestureRecognizer *)otherGestureRecognizer {
    if (![otherGestureRecognizer isKindOfClass:UIPanGestureRecognizer.class]) return NO;
    if (![otherGestureRecognizer.view isKindOfClass:UIScrollView.class]) return NO;
    UIScrollView *scrollView = (UIScrollView *)otherGestureRecognizer.view;
    if (scrollView.contentOffset.y > 0) return NO;
    self.simultaneouslyPanScrollView = scrollView;
    return YES;
}


#pragma mark - 圆角处理
- (void)roundView:(UIView *)view cornerRadius:(CGFloat)cornerRadius {
    UIBezierPath *bezier = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, UIScreen.mainScreen.bounds.size.width, UIScreen.mainScreen.bounds.size.height) byRoundingCorners:UIRectCornerTopLeft|UIRectCornerTopRight cornerRadii:CGSizeMake(cornerRadius, cornerRadius)];
    CAShapeLayer *shaperLayer = CAShapeLayer.layer;
    shaperLayer.path = bezier.CGPath;
    view.layer.mask = shaperLayer;
}


#pragma mark - 更新弹窗
/// 更新指定Id的弹窗
+ (void)updateAlerterId:(int64_t)alerterId {
    [NSNotificationCenter.defaultCenter postNotificationName:MWAlerterUpdateNotification object:@(alerterId)];
}

/// 更新弹窗
- (void)update {
    if ([self.targetView isKindOfClass:MWAlerterView.class]) {
        [self.targetView update];
    }
}


#pragma mark - 键盘监听
/// 键盘弹出
- (void)keyboardWillShow:(NSNotification *)noti {
    if (self.isRelease) return;
    UIView *responseView = self.targetView;
    CGRect responseFrame = responseView.frame;
    CGRect keyboardFrame = [noti.userInfo[@"UIKeyboardFrameEndUserInfoKey"] CGRectValue];
    double animationTimes = [noti.userInfo[@"UIKeyboardAnimationDurationUserInfoKey"] doubleValue];
    CGFloat resultY = keyboardFrame.origin.y - responseFrame.size.height + self.maker.keyboardOffset;
    if (resultY >= responseFrame.origin.y) return;
    if (resultY < 0) resultY = 0;
    [UIView animateWithDuration:animationTimes animations:^{
        CGRect frame = responseView.frame;
        if (frame.size.height > 0) {
            frame.origin.y = resultY;
            responseView.frame = frame;
        } else {
            [responseView mas_updateConstraints:^(MASConstraintMaker *make) {
                make.bottom.offset(self.maker.keyboardOffset-keyboardFrame.size.height);
            }];
            [responseView layoutIfNeeded];
        }
    }];
}

/// 键盘收起
- (void)keyboardWillHide:(NSNotification *)noti {
    if (self.isRelease) return;
    double animationTimes = [noti.userInfo[@"UIKeyboardAnimationDurationUserInfoKey"] doubleValue];
    __block CGRect frame = self.targetView.frame;
    [UIView animateWithDuration:animationTimes animations:^{
        switch (self.maker.alerterType) {
            case MWAlerterTypeBottomSheet:
            case MWAlerterTypeBottomItem:
            case MWAlerterTypeBottomViewController: {
                if (frame.size.height > 0) {
                    frame.origin.y = UIScreen.mainScreen.bounds.size.height - frame.size.height + self.maker.style.offset.y;
                    self.targetView.frame = frame;
                } else {
                    [self.targetView mas_updateConstraints:^(MASConstraintMaker *make) {
                        make.bottom.offset(0);
                    }];
                    [self.targetView layoutIfNeeded];
                }
            }
                break;
                
            default:
                if (frame.size.height > 0) {
                    frame.origin.y = (UIScreen.mainScreen.bounds.size.height - frame.size.height)/2 + self.maker.style.offset.y;
                    self.targetView.frame = frame;
                } else {
                    [self.targetView mas_updateConstraints:^(MASConstraintMaker *make) {
                        make.centerY.offset(self.maker.style.offset.y);
                    }];
                    [self.targetView layoutIfNeeded];
                }
                break;
        }
    }];
}

@end
