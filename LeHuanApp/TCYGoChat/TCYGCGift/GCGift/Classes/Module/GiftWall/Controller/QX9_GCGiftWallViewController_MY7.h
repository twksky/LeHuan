//
//  GCGiftWallViewController.h
//  GCGift
//
//  Created by 桓征 on 2022/1/12.
//
//  礼物墙 控制器

#import "GCBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCGiftWallViewController_MY7 : GCBaseViewController
//目标用户id
@property (nonatomic, assign) int64_t userId;
//头像图标
@property (nonatomic, copy) NSString *avatarUrl;
//昵称
@property (nonatomic, copy) NSString *nickName;

@end

NS_ASSUME_NONNULL_END
