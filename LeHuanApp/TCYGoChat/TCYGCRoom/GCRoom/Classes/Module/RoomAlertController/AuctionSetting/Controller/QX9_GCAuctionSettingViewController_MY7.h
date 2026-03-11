//
//  GCAuctionSettingViewController.h
//  Pods
//
//  Created by HuanZheng on 2022/6/17.
//
// 拍拍物品设置控制器

#import "GCBaseViewController.h"

@class QX9_GCAuctionSettingModel_MY7;
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAuctionSettingViewController_MY7 : GCBaseViewController
//房间id
@property (nonatomic, assign) int64_t roomId;

/// 点击关闭回调
@property (nonatomic, copy) void(^closeHandler)(void);

/// 设置成功回调
@property (nonatomic, copy) void(^settingSuccessHandler)(QX9_GCAuctionSettingModel_MY7 *model);


@end

NS_ASSUME_NONNULL_END
