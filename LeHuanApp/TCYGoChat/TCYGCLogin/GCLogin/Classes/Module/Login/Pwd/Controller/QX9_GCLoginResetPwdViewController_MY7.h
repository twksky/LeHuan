//
//  GCLoginResetPwdViewController.h
//  GCLogin
//
//  Created by pst on 2022/1/14.
//
//  重置验证码控制器
#import "QX9_GCLoginInputBaseViewController_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCLoginResetPwdViewController_MY7 : QX9_GCLoginInputBaseViewController_MY7
/** 手机号/账号 */
@property (nonatomic, assign) int64_t phone;
/** 验证码 */
@property (nonatomic, strong) NSString *code;
@end

NS_ASSUME_NONNULL_END
