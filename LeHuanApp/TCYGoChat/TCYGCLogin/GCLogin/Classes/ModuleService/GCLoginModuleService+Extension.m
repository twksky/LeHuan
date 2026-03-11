//
//  GCLoginModuleService+Extension.m
//  GCLogin
//
//  Created by alfie on 2022/1/12.
//

#import "GCLoginModuleService+Extension.h"
#import "QX9_GCLoginViewController_MY7.h"
#import "QX9_GCImproveInfoViewController_MY7.h"
#import <GCPublic/GCPublic.h>

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

@implementation GCLoginModuleService (Extension)

/// 获取登录控制器
+ (UIViewController *)getLoginViewController {
    
    return QX9_GCLoginViewController_MY7.new;
}
/// 获取登录控制器
+(UIViewController *)getFinishVCWithUserModel:(GCUserModel *)userModel{
    QX9_GCImproveInfoViewController_MY7 *vc = [QX9_GCImproveInfoViewController_MY7 new];
    vc.userModel = userModel;
    return vc;
}
@end

#pragma clang diagnostic pop
