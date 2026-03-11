//
//  GCRechangeAlertView.h
//  AFBrowser
//
//  Created by Yufei on 2022/2/28.
//
// 充值余额不足view

#import <UIKit/UIKit.h>
#import "GCRechargeModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCRechangeAlertView_MY7 : UIView

/// 获取充值数据
/// @param blk 回调
+ (void)getRechangeProductsWithBlk:(void(^)(GCRechargeModel * model, BOOL success))blk;

- (id)init __attribute__((unavailable("init not available, call initWithTitle instead")));
- (id)new __attribute__((unavailable("new not available, call initWithTitle instead")));


/// 初始化
/// @param title 标题
/// @param des 描述
/// @param products 商品列表
- (instancetype)initWithTitle:(NSString *)title
                          des:(NSString *)des
                     products:(GCRechargeModel *)products
                    frontPage:(NSString *)frontPage
                       isFake:(BOOL)isFake;

/// 关闭按钮点击
@property (nonatomic, copy) void(^closeBlk)(void);
/// 支付结果回调
@property (nonatomic, copy) void(^payReusltBlk)(BOOL success,NSString * errorMsg);

/** 关闭按钮标题，默认为我知道了 */
@property (nonatomic, copy) NSString            *closeBtnTitle;

@end

NS_ASSUME_NONNULL_END
