//
//  GCLoginRevokeHelp.m
//  AFBrowser
//
//  Created by pst on 2022/6/8.
//

#import "QX9_GCLoginRevokeHelp_MY7.h"
#import <GCPublic/GCUserModel.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <MWAlerter/MWAlerter.h>
#import "QX9_GCLoginViewController_MY7.h"
#import <GCPublic/GCSocketClient.h>

@implementation QX9_GCLoginRevokeHelp_MY7

#pragma mark - 注销逻辑
+(void)revokeLogicWithLoginModel:(GCLoginReplyModel *)loginReplyModel{
    [MWAlerter alertTitle:@"申请注销" msg:@"您的账号已申请注销现无法正常使用，自申请之时起72小时内若未撤销注销申请，则账号注销成功。" leftTitle:@"撤销" leftAction:^(MWAlerter *alerter) {
        // 撤销注册，直接进入首页
        [[[[GCApi new]makeHudOption:MWProgressHudOptionAll]makeCompletionHandler:^(MWResponseModel *response) {
            if (response.isSuccess) {
                [MWAlerter alertTitle:@"撤销成功" msg:@"该账号已恢复使用" leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
                    // 进入首页
                    loginReplyModel.user.revoked = GCAccountRevokedStatusNormal;
                    MWCache.user = loginReplyModel.user;
                    [GCModuleService loginSuccessJumpHomeVC];
                } hideWhenTouchOutside:NO];
            }
            else{
                [self revokeLogicWithLoginModel:loginReplyModel];
            }
        }] cancelRevokedWithUserId:loginReplyModel.user.userId];
       
    } rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
        // 退出登录
        [[[[GCApi new] makeHudOption:MWProgressHudOptionAll]makeCompletionHandler:^(MWResponseModel *response) {
            // 清除token
            [GCModuleService logoutWithIsRoveked:YES];
            // 获取当前控制器
            UIViewController *currentVc = GoChat.currentVc;
            if (currentVc.navigationController) {
                for (UIViewController *tempVC in currentVc.navigationController.viewControllers) {
                    if ([tempVC isKindOfClass:[QX9_GCLoginViewController_MY7 class]]) {
                        QX9_GCLoginViewController_MY7 *loginVC = (QX9_GCLoginViewController_MY7 *)tempVC;
                        [loginVC updateCheckProtocolIsAgree:NO];
                        [currentVc.navigationController popToViewController:tempVC animated:YES];
                        break;
                    }
                }
                
            }
        }]userLogout];
        
    } hideWhenTouchOutside:NO];
}
@end
