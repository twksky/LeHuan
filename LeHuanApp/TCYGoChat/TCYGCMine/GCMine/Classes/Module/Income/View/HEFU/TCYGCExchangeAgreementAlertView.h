//
//  GCExchangeAgreementAlertView.h
//  GCMine
//
//  Created by Assistant on 2025/1/16.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface TCYGCExchangeAgreementAlertView : UIView

/// 显示协议弹窗
/// @param imageUrl 协议图片URL
/// @param completion 用户确认回调
+ (void)showWithImageUrl:(NSString *)imageUrl completion:(void(^)(BOOL agreed))completion;

@end

NS_ASSUME_NONNULL_END
