//
//  GCGiftStoreListViewController.h
//  GCGift
//
//  Created by HuanZheng on 2022/1/25.
//
// 分组id

#import "GCBaseViewController.h"
@class GCGiftModel;
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCGiftStoreListViewController_MY7 : GCBaseViewController
//分组id
@property (nonatomic, assign) int32_t groupId;
//分组名
@property (nonatomic, copy) NSString *groupName;
//数据源
@property (nonatomic, copy) NSArray<GCGiftModel *> *dataSource;
/// 礼物选择回调
@property (nonatomic, copy) void(^didSelectSendGiftHandler)(GCGiftModel *model, NSUInteger count);

@end

NS_ASSUME_NONNULL_END
