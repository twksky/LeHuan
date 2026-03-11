//
//  GCOtherUserInfoViewController.h
//  GCMine
//
//  Created by Yufei on 2022/1/15.
//
// 他人的用户信息 详情 【不可编辑】

#import "GCBaseTableViewController.h"
#import <GCPublic/GCPublic.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCOtherUserInfoViewController_MY7 : GCBaseTableViewController
- (id)init __attribute__((unavailable("init not available, call initWithUserId instead")));
- (id)new __attribute__((unavailable("new not available, call initWithUserId instead")));


/// 来自哪个页面 埋点用
@property (nonatomic, assign) GCUserDetailFromType fromType;

/// 他人用户详情
/// @param userId 用户id
- (instancetype)initWithUserId:(int64_t)userId;

/// 移除黑名单
@property (nonatomic, copy) void(^removeBlockBlk)(void);

@end

NS_ASSUME_NONNULL_END
