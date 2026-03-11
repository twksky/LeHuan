//
//  GCModifyPwdItemView.h
//  AFBrowser
//
//  Created by Yufei on 2022/1/21.
//
// 修改密码 item view

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCModifyPwdItemView_MY7 : UIView

/// 内容改变
@property (nonatomic, copy) void(^textChangeBlk)(void);

/// 输入的内容
@property (nonatomic, copy,readonly) NSString * text;

- (id)init __attribute__((unavailable("init not available, call initWithTitle instead")));
- (id)new __attribute__((unavailable("new not available, call initWithTitle instead")));
- (id)initWithFrame:(CGRect)frame __attribute__((unavailable("new not available, call initWithTitle instead")));


/// 初始化方法
/// @param title 标题
/// @param placeHolder 占位内容
- (instancetype)initWithTitle:(NSString *)title placeHolder:(NSString *)placeHolder;



@end

NS_ASSUME_NONNULL_END
