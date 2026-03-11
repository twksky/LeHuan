//
//  QX9_GCOtherPersonPageViewController_MY7.h
//  GCMine
//
//  Created by Apple on 2024/3/26.
//

#import "LHOCBaseViewController.h"
#import "GCPublic.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCOtherPersonPageViewController_MY7 : LHOCBaseViewController
- (id)init __attribute__((unavailable("init not available, call initWithUserId instead")));
- (id)new __attribute__((unavailable("new not available, call initWithUserId instead")));

/// 他人用户详情
/// @param userId 用户id
- (instancetype)initWithUserId:(int64_t)userId;

/// 移除黑名单
@property (nonatomic, copy) void(^removeBlockBlk)(void);
@end

NS_ASSUME_NONNULL_END
