//
//  LeHuanAppPrivacyToastView.h
//  LeHuanApp
//
//  Created by twksky on 2025/1/14.
//
//  登录首页隐私政策弹窗
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/** 操作类型 */
typedef NS_ENUM(NSUInteger, GCLoginPrivacyToastViewType) {
    GCLoginPrivacyToastViewTypeNone = 0,// 未曾处理过
    GCLoginPrivacyToastViewTypeAgree,// 同意
    GCLoginPrivacyToastViewTypeDisagree,// 不同意
    GCLoginPrivacyToastViewTypePrivacyPolicy,// 隐私协议
    GCLoginPrivacyToastViewTypeUserProtocol,// 用户协议
};


@interface LHUserLoginPrivacyToastView : UIView

/** 点击操作 */
@property (nonatomic, copy) void(^didPrivacyToastViewHandle)(GCLoginPrivacyToastViewType optionType);

@end

NS_ASSUME_NONNULL_END
