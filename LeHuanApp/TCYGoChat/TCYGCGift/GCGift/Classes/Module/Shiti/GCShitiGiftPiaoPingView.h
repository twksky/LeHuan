//
//  GCShitiGiftPiaoPingView.h
//  GCGift
//
//  Created by twksky on 2025/11/11.
//

#import <UIKit/UIKit.h>
#import "TCYGCGiftModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface GCShitiGiftPiaoPingView : UIView

/// 显示飘屏动画
/// @param models 礼物模型数组
/// @param superView 父视图
+ (void)showPiaoPingWithModels:(NSArray<GCGiftModel *> *)models inView:(UIView *)superView;

@end

NS_ASSUME_NONNULL_END
