//
//  GCHotChatGiftAlertView.h
//  GCIM
//
//  Created by HuanZheng on 2022/4/15.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHotChatGiftAlertView_MY7 : UIView

/// 礼物icon
- (QX9_GCHotChatGiftAlertView_MY7 *(^)(NSString *))giftIconUrl;

/// 礼物名字
- (QX9_GCHotChatGiftAlertView_MY7 *(^)(NSString *))giftName;

/// 显示获得礼物动画
/// @param superView 父view
/// @param targetFrame 礼物图片目标frame
/// @param completion 结束回调
- (void)showFromSuperView:(UIView *)superView giftIconTargetFrame:(CGRect)targetFrame cmpletion:(void(^)(void))completion;
@end

NS_ASSUME_NONNULL_END
