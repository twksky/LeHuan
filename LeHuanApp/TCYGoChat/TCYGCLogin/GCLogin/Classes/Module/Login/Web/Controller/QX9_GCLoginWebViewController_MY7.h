//
//  GCLoginWebViewController.h
//  GCLogin
//
//  Created by pst on 2022/1/20.
//
//  用户协议/隐私政策 web控制器 （弃用，使用统一的wkweb控制器）
#import "GCBaseViewController.h"

/** 操作类型 */
typedef NS_ENUM(NSUInteger, GCLoginWebViewControllerType) {
    GCLoginWebViewControllerTypeNone = 0,// 未曾处理过
    GCLoginWebViewControllerTypeUserProtocol,// 用户协议
    GCLoginWebViewControllerTypePrivacyPolicy,// 隐私政策
};

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCLoginWebViewController_MY7 : GCBaseViewController

/** 页面类型 */
@property (nonatomic, assign) GCLoginWebViewControllerType viewType;
@end

NS_ASSUME_NONNULL_END
