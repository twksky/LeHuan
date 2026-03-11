//
//  GCshitiExchangePicView.h
//  GCGift
//
//  Created by twksky on 2025/11/11.
//

#import <UIKit/UIKit.h>
#import "QX9_GCHotChatGiftViewModel_MY7.h"//GCShiwuGiftModel

NS_ASSUME_NONNULL_BEGIN

@class GCshitiExchangePicView;

@interface GCshitiExchangePicView : UIView

@property (nonatomic, strong) GCShiwuGiftModel *model;

/// 显示视图
/// @param superView 父视图
- (void)showInView:(UIView *)superView;

/// 隐藏视图
- (void)dismiss;

@end

NS_ASSUME_NONNULL_END







