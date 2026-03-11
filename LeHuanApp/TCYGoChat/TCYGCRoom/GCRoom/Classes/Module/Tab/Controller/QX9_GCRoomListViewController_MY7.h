//
//  GCRoomListViewController.h
//  Pods
//
//  Created by HuanZheng on 2022/6/17.
//
// 娱乐房列表

#import "GCBaseViewController.h"
#import <GCPublic/GCPublic.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCRoomListViewController_MY7 : GCBaseViewController
//类型
@property (nonatomic, assign) GCRoomTabType itemType;

/// 判断是否超时需要更新
- (void)refreshIfNeed;

@end

NS_ASSUME_NONNULL_END
