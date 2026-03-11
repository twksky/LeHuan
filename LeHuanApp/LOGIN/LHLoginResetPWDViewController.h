//
//  LeHuanAppResetPwdViewController.h
//  LeHuanApp
//
//  Created by twksky on 2025/1/14.
//
//  重置验证码控制器
#import "LHOCBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface LHLoginResetPWDViewController : LHOCBaseViewController
/** 手机号/账号 */
@property (nonatomic, assign) int64_t phone;
/** 验证码 */
@property (nonatomic, strong) NSString *code;
@end

NS_ASSUME_NONNULL_END
