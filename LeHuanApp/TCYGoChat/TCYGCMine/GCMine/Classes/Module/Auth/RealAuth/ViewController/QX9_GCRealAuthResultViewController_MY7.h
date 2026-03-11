//
//  GCRealAuthResultViewController.h
//  AFBrowser-AFBrowser
//
//  Created by Yufei on 2022/2/17.
//
// 真人认证结果页

#import "GCBaseViewController.h"
#import "QX9_GCAuthRealResultModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCRealAuthResultViewController_MY7 : GCBaseViewController

- (id)init __attribute__((unavailable("init not available, call initWithResult instead")));
- (id)new __attribute__((unavailable("new not available, call initWithResult instead")));
/// 初始化 校验结果
/// @param result 结果
- (instancetype)initWithResult:(QX9_GCAuthRealResultModel_MY7 *)result authImg:(UIImage *)authImg;

/// 重试
@property (nonatomic, copy) void(^redoBlk)(void);

/// 修改头像
@property (nonatomic, copy) void(^editAvatarBlk)(void);


/// 完成 等待审核
@property (nonatomic, copy) void(^waiteAuditBlk)(void);

@end

NS_ASSUME_NONNULL_END
