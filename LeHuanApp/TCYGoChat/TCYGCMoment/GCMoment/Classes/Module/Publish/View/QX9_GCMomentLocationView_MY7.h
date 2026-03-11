//
//  GCMomentLocationView.h
//  Pods
//
//  Created by HuanZheng on 2022/2/13.
//
// 动态发布位置选择view

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentLocationView_MY7 : UIView
//图标
@property (nonatomic, strong) UIImageView *iconView;
//位置内容
@property (nonatomic, strong) UILabel *textLabel;
//清除按钮
@property (nonatomic, strong) UIButton *cleanBtn;
//点击事件
@property (nonatomic, copy) void(^didClickHandler)(void);
//清除事件
@property (nonatomic, copy) void(^didCleanHandler)(void);

/// 更新数据
- (void)updateViewWithText:(NSString *)text isSelected:(BOOL)isSelected;

@end

NS_ASSUME_NONNULL_END
