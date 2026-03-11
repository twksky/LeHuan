//
//  GCHotChatTaskViewController.h
//  Pods
//
//  Created by HuanZheng on 2022/4/13.
//
// 热聊任务控制器

#import "GCBaseViewController.h"
#import "TCYGCConversation.h"
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHotChatTaskViewController_MY7 : GCBaseViewController
/** 会话*/
@property (nonatomic, strong) GCConversation *conversation;
/// 跳转
@property (nonatomic, copy) void(^jump2VCHandler)(UIViewController *vc);
/// 关闭弹窗
@property (nonatomic, copy) void(^closePageHandler)(void);
/// 计算view的坐标
+ (CGRect)calculateFrame;

@end

NS_ASSUME_NONNULL_END
