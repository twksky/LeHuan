//
//  GCLoginRegisterViewController.m
//  GCLogin
//
//  Created by pst on 2022/1/14.
//

#import "QX9_GCLoginRegisterViewController_MY7.h"
#import "QX9_GCLoginPwdViewController_MY7.h"
#import "QX9_GCLoginCodeViewController_MY7.h"
#import <GCPublic/GCApi+Login.h>
#import <GCPublic/GCLoginAcountExistModel.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCSocketClient.h>
#import "QX9_GCPlistInfo_MY7.h"

@interface QX9_GCLoginRegisterViewController_MY7 ()

/** 输入文本 */
@property (nonatomic, strong) QX9_GCLoginInputView_MY7 *inputView;
@end

@implementation QX9_GCLoginRegisterViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    [self configSubviews];
}

#pragma mark -- UI

-(void)configSubviews{
    self.mainLab.text = @"注册/登录";
    self.subLab.text = [NSString stringWithFormat:@"快速脱单，就上%@",kAppName];
    [self inputView];
}
#pragma mark -- lazy

- (QX9_GCLoginInputView_MY7 *)inputView {
    if (!_inputView) {
        _inputView = [[QX9_GCLoginInputView_MY7 alloc] init];
        _inputView.iconImgName = @"login_iphone_icon";
        _inputView.placeholdString = [NSString stringWithFormat:@"手机号/%@号",kAppName];
        _inputView.nextBtnTitle = @"下一步";
        _inputView.isShowKB = YES;
        _inputView.isNumberKB = YES;
        _inputView.maxTextLength = 11;
        _inputView.enableBtnLength = 6;
        WeakSelf(self);
        // 下一步
        _inputView.didLoginInputViewActionHandle = ^{
            StrongSelf(self);
            [self requestAccountExist];
        };
        [self.view addSubview:_inputView];
        [_inputView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.mas_equalTo(self.view);
            make.height.mas_equalTo(42);
            make.top.mas_equalTo(self.subLab.mas_bottom).mas_offset(89);
        }];
    }
    return _inputView;
}

#pragma mark -- 接口

// 账号是否存在
-(void)requestAccountExist{
    NSString *inputString = [self.inputView getInputTextString];
    WeakSelf(self);
    [[[[self.api makeHudOption:MWProgressHudOptionOnlyHud] makeDataClass:GCLoginAcountExistModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            GCLoginAcountExistModel *resultmodel = response.data;
            // 存在
            if (resultmodel.exist) {
                // 账号登录
                if (resultmodel.isAccount) {
                    // 绑定过手机 或 设置过密码
                    if (resultmodel.loginType == GCLoginType_PhoneCode || resultmodel.setPwd || resultmodel.loginType == GCLoginType_oauthPhone) {
                        // 密码登录
                        QX9_GCLoginPwdViewController_MY7 *vc = [QX9_GCLoginPwdViewController_MY7 new];
                        vc.accountNum = inputString;
                        [self.navigationController pushViewController:vc animated:YES];
                    }
                    else{
                        switch (resultmodel.loginType) {
                            case GCLoginType_Wechat:
                            {
                                MWToast.showMsg(@"该账号是使用微信登录的，记得返回使用微信登录哦");
                            }
                                break;
                            case GCLoginType_QQ:
                            {
                                MWToast.showMsg(@"该账号是使用QQ登录的，记得返回使用QQ登录哦");
                            }
                                break;
                            default:
                                break;
                            case GCLoginType_Apple:
                            {
                                MWToast.showMsg(@"该账号是使用苹果登录的，记得返回使用苹果登录哦");
                            }
                                break;
                        }
                    }
                }
                else{
                    // 存在，手机号登录
                    // 密码登录
                    QX9_GCLoginPwdViewController_MY7 *vc = [QX9_GCLoginPwdViewController_MY7 new];
                    vc.accountNum = inputString;
                    [self.navigationController pushViewController:vc animated:YES];
                }
            }
            // 不存在
            else{
                
                if (![NSString gc_checkPhoneValid:inputString]) {
                    // 账号登录
                    MWToast.showMsg(@"您的账号不存在");
                }
                else{
                    // 手机号登录，验证码
                    QX9_GCLoginCodeViewController_MY7 *vc = [QX9_GCLoginCodeViewController_MY7 new];
                    vc.phone = [inputString longLongValue];
                    [self.navigationController pushViewController:vc animated:YES];
                }
            }
        } else {
            if (response.code == GCResponseCodeFailedAuditEnv) {
//                [self changeEnvAudit];
            } else {
                MWToast.showMsg(response.msg);
            }
        }
    }] loginAccoutnExitWithAccount:inputString];
}

//- (void)changeEnvAudit {
//    MWCache.isLogingAudit = YES;
//    MWCache.isAudit = YES;
//    MWCache.environment = GCEnvironmentReviewing;
//    MWCache.urlConfig = nil;
//    [GoChat.resendService getUrlConfig];
//    [GCSocketClient.defaultClient disconnect:NO switchUrl:YES];
//    [GCSocketClient.defaultClient connect];
//    [self requestAccountExist];
//}

@end
