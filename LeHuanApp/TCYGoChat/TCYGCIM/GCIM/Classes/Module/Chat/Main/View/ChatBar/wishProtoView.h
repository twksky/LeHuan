//
//  wishProtoView.h
//  GCIM
//
//  Created by AI on 2025/12/15.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef void(^WishProtoConfirmHandler)(void);

/// 心愿单系统免责声明弹窗
@interface wishProtoView : UIView

- (instancetype)initWithText:(NSString *)text
              confirmHandler:(WishProtoConfirmHandler)confirmHandler;

/// 展示在指定父视图上，带遮罩和弹出动画
- (void)showInView:(UIView *)superView;

@end

NS_ASSUME_NONNULL_END


