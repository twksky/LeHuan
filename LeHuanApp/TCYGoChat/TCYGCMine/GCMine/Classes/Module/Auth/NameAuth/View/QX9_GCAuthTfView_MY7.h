//
//  GCAuthTfView.h
//  AFBrowser-AFBrowser
//
//  Created by Yufei on 2022/2/18.
//
// 身份认证 输入框

#import <UIKit/UIKit.h>

typedef NS_ENUM(NSInteger,GCAuthTfViewInputType)
{
    GCAuthTfViewInputTypeName, //名称
    GCAuthTfViewInputTypeIdNum, //身份证号
};

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAuthTfView_MY7 : UIView
/// 内容改变
@property (nonatomic, copy) void(^textChangeBlk)(void);

/// 输入的内容
@property (nonatomic, copy) NSString * text;

@property (nonatomic, assign) GCAuthTfViewInputType type;

/// 输入限制
@property (nonatomic, assign) int maxNum;


- (id)init __attribute__((unavailable("init not available, call initWithTitle instead")));
- (id)new __attribute__((unavailable("new not available, call initWithTitle instead")));
- (id)initWithFrame:(CGRect)frame __attribute__((unavailable("new not available, call initWithTitle instead")));


/// 初始化方法
/// @param title 标题
/// @param placeHolder 占位内容
- (instancetype)initWithTitle:(NSString *)title placeHolder:(NSString *)placeHolder;


/// 成为第一响应者
- (void)beginFirstResp;
@end

NS_ASSUME_NONNULL_END
