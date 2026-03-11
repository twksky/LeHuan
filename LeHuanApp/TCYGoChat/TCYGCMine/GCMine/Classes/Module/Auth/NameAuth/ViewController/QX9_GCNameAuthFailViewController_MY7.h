//
//  GCNameAuthFailViewController.h
//  GCMine
//
//  Created by Yufei on 2022/2/21.
//
// 实名人脸验证不通过

#import "GCBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCNameAuthFailViewController_MY7 : GCBaseViewController


/// 重试
@property (nonatomic, copy) void(^retryBlk)(void);

- (instancetype)initWithCertifyId:certifyId orderNo:orderNo;

@end

NS_ASSUME_NONNULL_END
