//
//  LHLoginViewController.h
//  LeHuanApp
//
//  Created by twksky on 2025/1/6.
//

#import "LHOCBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface LHLoginViewController : LHOCBaseViewController

// 修改隐私协议勾选状态
-(void)updateCheckProtocolIsAgree:(BOOL)isAgree;
@end

NS_ASSUME_NONNULL_END
