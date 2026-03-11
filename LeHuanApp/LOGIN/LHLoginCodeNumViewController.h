//
//  LHLoginCodeNumViewController.h
//  LeHuanApp
//
//  Created by twksky on 2025/1/6.
//

#import "LHOCBaseViewController.h"


NS_ASSUME_NONNULL_BEGIN

@interface LHLoginCodeNumViewController : LHOCBaseViewController

/** 手机号/账号 */
@property (nonatomic, assign) int64_t phone;
/** 是否忘记密码 */
@property (nonatomic, assign) BOOL isResetPwd;
@end

NS_ASSUME_NONNULL_END
