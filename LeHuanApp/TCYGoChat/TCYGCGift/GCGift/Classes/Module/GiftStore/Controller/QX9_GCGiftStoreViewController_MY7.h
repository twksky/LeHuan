//
//  GCGiftStoreViewController.h
//  GCGift
//
//  Created by 桓征 on 2022/1/12.
//
//  礼物商店 控制器

#import "GCBaseViewController.h"
@class GCGiftModel;
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCGiftStoreViewController_MY7 : GCBaseViewController

//选择礼物回调，不做送礼逻辑
@property (nonatomic, copy) void(^didSelectSendGiftHandler)(GCGiftModel *model, NSUInteger count);
//直接在内部送出礼物(需要传以下参数)
@property (nonatomic, assign) BOOL enableSendGift;
//用户id
@property (nonatomic, assign) int64_t userId;
//送礼物成功回调
@property (nonatomic, copy) void(^didSendGiftHandler)(GCGiftModel *model, NSUInteger count);

@end

NS_ASSUME_NONNULL_END
