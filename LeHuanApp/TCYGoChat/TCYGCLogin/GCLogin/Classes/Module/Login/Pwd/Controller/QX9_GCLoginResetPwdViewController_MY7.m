//
//  GCLoginResetPwdViewController.m
//  GCLogin
//
//  Created by pst on 2022/1/14.
//

#import "QX9_GCLoginResetPwdViewController_MY7.h"
#import <GCPublic/GCApi+Login.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCImproveInfoViewController_MY7.h"
#import "QX9_GCLoginRevokeHelp_MY7.h"

@interface QX9_GCLoginResetPwdViewController_MY7 ()<GCLoginInputViewDelegate>
/** 手机号文本 */
@property (nonatomic, strong) QX9_GCLoginInputView_MY7 *firstPwdView;
/** 验证码文本 */
@property (nonatomic, strong) QX9_GCLoginInputView_MY7 *secondPwdView;
/** 密码 */
@property (nonatomic, strong) NSString *pwdString;

@end

@implementation QX9_GCLoginResetPwdViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    [self configSubviews];
    
}

#pragma mark -- UI

-(void)configSubviews{
    self.mainLab.text = @"重置密码";
    self.subLab.text = @"6-12位数字或字母";
    [self firstPwdView];
    [self secondPwdView];
    
}
#pragma mark -- lazy

- (QX9_GCLoginInputView_MY7 *)firstPwdView {
    if (!_firstPwdView) {
        _firstPwdView = [[QX9_GCLoginInputView_MY7 alloc] init];
        _firstPwdView.iconImgName = @"login_pwd_icon";
        _firstPwdView.placeholdString = @"填写新密码";
        _firstPwdView.nextBtnTitle = @"";
        _firstPwdView.isShowKB = YES;
        _firstPwdView.isSecretKB = YES;
        _firstPwdView.enableBtnLength = 6;
        _firstPwdView.maxTextLength = 12;
        _firstPwdView.isHideNextBtn = YES;
        _firstPwdView.clearBtnMarginRight = 32;
        _firstPwdView.delegate = self;
        WeakSelf(self);
        // 下一步
        _firstPwdView.didLoginInputViewActionHandle = ^{
            StrongSelf(self);
            GCLog(@"下一步");
        };
        [self.view addSubview:_firstPwdView];
        [_firstPwdView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.mas_equalTo(self.view);
            make.height.mas_equalTo(42);
            make.top.mas_equalTo(self.subLab.mas_bottom).mas_offset(89);
        }];
    }
    return _firstPwdView;
}

- (QX9_GCLoginInputView_MY7 *)secondPwdView {
    if (!_secondPwdView) {
        _secondPwdView = [[QX9_GCLoginInputView_MY7 alloc] init];
        _secondPwdView.iconImgName = @"login_pwd_icon";
        _secondPwdView.placeholdString = @"确认新密码";
        _secondPwdView.nextBtnTitle = @"登录";
        _secondPwdView.isSecretKB = YES;
        _secondPwdView.enableBtnLength = 6;
        _secondPwdView.maxTextLength = 12;
        _secondPwdView.delegate = self;
        WeakSelf(self);
        // 下一步
        _secondPwdView.didLoginInputViewActionHandle = ^{
            StrongSelf(self);
            GCLog(@"下一步");
            // 登录带重置密码功能，不需要在请求重置接口
            [self requestLoginWithLoginType:GCLoginType_ResetPassword threeAuthCode:@"" phone:self.phone];
        };
        [self.view addSubview:_secondPwdView];
        [_secondPwdView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.mas_equalTo(self.view);
            make.height.mas_equalTo(42);
            make.top.mas_equalTo(self.firstPwdView.mas_bottom).mas_offset(17);
        }];
    }
    return _secondPwdView;
}
#pragma mark - GCLoginInputViewDelegate 代理
// 输入文本改变
-(void)input_textFieldDidChangeWithText:(NSString *)text view:(UIView *)view{
    // 密码输入
    if ([view isEqual:self.firstPwdView] || [view isEqual:self.secondPwdView]) {
        NSString *firstPwd = [self.firstPwdView getInputTextString];
        NSString *secondPwd = [self.secondPwdView getInputTextString];
        if (firstPwd.length >= 6 && secondPwd.length >= 6) {
            // 激活按钮
            [self.secondPwdView setNextBtnEnable:YES];
        }
        else{
            [self.secondPwdView setNextBtnEnable:NO];
        }
    }
}
#pragma mark -- 接口

// 各种方式的登录
-(void)requestLoginWithLoginType:(GCLoginType)loginType threeAuthCode:(NSString *)threeAuthCode phone:(int64_t)phone{
    [self.view endEditing:YES];
    NSString *firstPwd = [self.firstPwdView getInputTextString];
    NSString *secondPwd = [self.secondPwdView getInputTextString];
    if (![firstPwd isEqualToString:secondPwd]) {
        MWToast.showMsg(@"两次输入密码不一致，请重新输入");
        return;
    }
    self.pwdString = firstPwd;
    NSString *ydToken = @"";
    NSString *ydAccessToken = @"";
    NSString *account = @"";
    int64_t resultPhone = 0;
    if ([NSString gc_checkPhoneValid:[NSString stringWithFormat:@"%lld",self.phone]]) {
        resultPhone = self.phone;
        account = @"";
    }
    else{
        resultPhone = 0;
        account = [NSString stringWithFormat:@"%lld",self.phone];
    }
    WeakSelf(self);
    [[[[self.api makeHudOption:MWProgressHudOptionAll] makeDataClass:GCLoginReplyModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
            if (response.isSuccess) {
                GCLog(@"登录接口成功");
                // 数据
                GCLoginReplyModel *loginReplyModel = response.data;
                MWCache.appRegister = loginReplyModel.isRegister;
                
                GCUserModel *userModel = loginReplyModel.user;
                // 注销中
                if (userModel.revoked == GCAccountRevokedStatusRevoking) {
                    [QX9_GCLoginRevokeHelp_MY7 revokeLogicWithLoginModel:loginReplyModel];
                    return;
                }
                // 是否完善资料
                if (userModel.isPerfectInfo) {
                    // 进入首页
                    MWCache.user = userModel;
                    [GCModuleService loginSuccessJumpHomeVC];
                }
                else{
                    // 去完善
                    StrongSelf(self);
                    QX9_GCImproveInfoViewController_MY7 *vc = [QX9_GCImproveInfoViewController_MY7 new];
                    vc.userModel = userModel;
                    [self.navigationController pushViewController:vc animated:YES];
                }
            }
    }]loginByLoginType:loginType cellphone:resultPhone code:self.code ydToken:ydToken ydAccessToken:ydAccessToken threeAuthCode:@"" password:self.pwdString account:account];
}

@end
