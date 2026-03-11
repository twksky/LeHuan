//
//  GCHotChatCompoundViewController.h
//  Pods
//
//  Created by HuanZheng on 2022/4/13.
//
// 热聊任务合成能量控制器

#import "GCBaseViewController.h"

@class GCHotChatCompondConfigModel;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHotChatCompoundViewController_MY7 : GCBaseViewController
//配置
@property (nonatomic, strong) GCHotChatCompondConfigModel *config;
/// 跳转
@property (nonatomic, copy) void(^jump2VCHandler)(UIViewController *vc);
/// 切换背景图片
@property (nonatomic, copy) void(^changeBackgroundImageHandler)(NSString *url);

/// 缓存可能正在执行动画的子控制器
- (void)cacheCurrentAnimationView;

@end

NS_ASSUME_NONNULL_END
