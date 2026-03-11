//
//  GCLoginPwdViewController.m
//  GCLogin
//
//  Created by pst on 2022/1/14.
//

#import "QX9_GCLoginPwdViewController_MY7.h"
#import "QX9_GCLoginCodeViewController_MY7.h"
#import <GCPublic/GCApi+Login.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCImproveInfoViewController_MY7.h"
#import "QX9_GCLoginRevokeHelp_MY7.h"

@interface QX9_GCLoginPwdViewController_MY7 ()
/** 输入文本 */
@property (nonatomic, strong) QX9_GCLoginInputView_MY7 *inputView;
/** 跳过按钮 */
@property (nonatomic, strong) UIButton *rightBtn;
@end

@implementation QX9_GCLoginPwdViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    [self configSubviews];
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
}
#pragma mark -- UI

-(void)configSubviews{
    self.mainLab.text = @"输入密码";
    self.subLab.text = @"";
    [self inputView];
    [self setNavBtn];
}
#pragma mark -- lazy
// 导航栏按钮
-(void)setNavBtn{
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    [btn setTitle:@"忘记密码" forState:UIControlStateNormal];
    [btn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
    btn.titleLabel.font = GCFont_Regular(16);
    [btn addTarget:self action:@selector(rightClicked) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *rightItem = [[UIBarButtonItem alloc]initWithCustomView:btn];
    self.rightBtn = btn;
    self.navigationItem.rightBarButtonItem = rightItem;
}

- (QX9_GCLoginInputView_MY7 *)inputView {
    if (!_inputView) {
        _inputView = [[QX9_GCLoginInputView_MY7 alloc] init];
        _inputView.iconImgName = @"login_pwd_icon";
        _inputView.placeholdString = @"填写密码";
        _inputView.nextBtnTitle = @"登录";
        _inputView.isShowKB = YES;
        _inputView.enableBtnLength = 6;
        _inputView.maxTextLength = 12;
        _inputView.isSecretKB = YES;
        WeakSelf(self);
        // 下一步
        _inputView.didLoginInputViewActionHandle = ^{
            StrongSelf(self);
            GCLog(@"下一步");
            [self requestLogin];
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
#pragma mark -- action
// 忘记密码
-(void)rightClicked{
    QX9_GCLoginCodeViewController_MY7 *vc = [QX9_GCLoginCodeViewController_MY7 new];
    vc.phone = [self.accountNum longLongValue];
    vc.isResetPwd = YES;
    [self.navigationController pushViewController:vc animated:YES];
}


// 登录
-(void)requestLogin{
    // 关闭键盘
    [self.view endEditing:YES];
    WeakSelf(self);
    NSString *account = @"";
    int64_t phone = 0;
    if ([NSString gc_checkPhoneValid:self.accountNum]) {
        phone = [self.accountNum longLongValue];
    }else{
        account = self.accountNum;
    }
    [[[[self.api makeHudOption:MWProgressHudOptionAll]makeDataClass:GCLoginReplyModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
            if (response.isSuccess) {
                GCLog(@"登录接口成功");
                // 数据
                GCLoginReplyModel *loginReplyModel = response.data;
                GCUserModel *userModel = loginReplyModel.user;
                if (loginReplyModel.isRegister) {
                    MWCache.sendedManRegisterTask = YES;
                }
                
                MWCache.appRegister = loginReplyModel.isRegister;
                
                // 注销中
                if (userModel.revoked == GCAccountRevokedStatusRevoking) {
                    [QX9_GCLoginRevokeHelp_MY7 revokeLogicWithLoginModel:loginReplyModel];
                    return;
                }
                if (userModel.isPerfectInfo) {
                    MWCache.user = userModel;
                    // 进入首页
                    [GCModuleService loginSuccessJumpHomeVC];
                }
                else{
                    QX9_GCImproveInfoViewController_MY7 *vc = [QX9_GCImproveInfoViewController_MY7 new];
                    vc.userModel = userModel;
                    [self.navigationController pushViewController:vc animated:YES];
                }
            }
        }]loginByLoginType:GCLoginType_Pwd cellphone:phone code:@"" ydToken:@"" ydAccessToken:@"" threeAuthCode:@"" password:[self.inputView getInputTextString] account:account];
}

@end
