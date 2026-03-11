//
//  CommentsPopView.h
//  
//
//  Created by YuFei
//  Copyright © 2018年 xx. All rights reserved.

#import <UIKit/UIKit.h>

@interface QX9_GCCustomPopView_MY7 : UIView


/// 是否可以下拉移除 default NO
@property (nonatomic, assign) BOOL canDrag;

- (id)initWithFrame:(CGRect)frame __attribute__((unavailable("init not available, call popViewWithFrame instead")));
- (id)init __attribute__((unavailable("init not available, call popViewWithContainer instead")));
- (id)new __attribute__((unavailable("new not available, call popViewWithContainer instead")));

/// 自适应的pop
/// @param container 内容视图
+ (instancetype)popViewWithContainer:(UIView *)container;

- (void)showToView:(UIView *)view;
- (void)dismiss;
- (void)dismissCompleteWithBlk:(void(^)(void))blk; //只是消失的回调


/// 底部弹窗 自动消失
/// @param frame 容器大小
/// @param container 内容
+ (instancetype)popViewAutoDisWithFrame:(CGRect)frame container:(UIView *)container bottomOffset:(CGFloat)bottomOffset autoDisDuration:(CGFloat)autoDisDuration;
/// 忽略手势滑动手势的视图数组
@property (nonatomic, strong) NSMutableArray <Class> * ignoreClassArr;


+ (UIViewController *)getCurrentVC;
+ (UITabBarController *)getTabBarVC;

@end






