//
//  LeHuanAppRegisterViewController.m
//  LeHuanApp
//
//  Created by twksky on 2025/1/14.
//

#import "LHLoginOtherPhoneViewControlle.h"
#import "LHLoginPWDViewController.h"
#import "LHLoginCodeNumViewController.h"

#import "LHLoginRegisterInputView.h"
#import "LeHuanApp-Swift.h"

@interface LHLoginOtherPhoneViewControlle ()<GCRegisterInputViewDelegate>

@property (nonatomic, strong) LHLoginRegisterInputView *inputView;

@property (nonatomic, strong) LHUniBtn *enterBtn;

@property (nonatomic, strong)UILabel *subTitleLb;
@property (nonatomic, copy)NSString *regionCode;

@end

@implementation LHLoginOtherPhoneViewControlle

- (void)viewDidLoad {
    [super viewDidLoad];

    [self fmakeTfunc:@"手机号登录"];
    
    [self configSubviews];
}

#pragma mark -- UI




-(void)configSubviews{
    
    self.regionCode = @"86";
    UIImageView *logoImgV = UIImageView.new;
    logoImgV.image = [UIImage imageNamed:@"AppLogo"];
    [self.view addSubview:logoImgV];
    [logoImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(SafeAreaTopHeight+30);
        make.width.height.equalTo(@(80));
        make.centerX.offset(0);
    }];
    logoImgV.corner = 24;
    
    [self.view addSubview:self.inputView];
    [self.inputView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(logoImgV.mas_bottom).mas_offset(32);
        make.left.right.mas_equalTo(self.view);
        make.height.mas_equalTo(56);
    }];
    
    
    [self.view addSubview:self.enterBtn];
    [self.enterBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(self.inputView.mas_bottom).mas_offset(20);
        make.left.offset(32);
        make.right.offset(-32);
        make.height.mas_equalTo(56);
    }];
    
    [self updateBtnStatus];
}

#pragma mark -- lazy

- (LHLoginRegisterInputView *)inputView {
    if (!_inputView) {
        _inputView = [[LHLoginRegisterInputView alloc] init];
        _inputView.placeholdString = [NSString stringWithFormat:@"手机号"];
        _inputView.maxTextLength = 11;
        _inputView.delegate = self;
        _inputView.corner = 24;
    }
    return _inputView;
}

- (LHUniBtn *)enterBtn
{
    if(!_enterBtn){
        _enterBtn = [[LHUniBtn alloc] initWithFrame:CGRectMake(0, 0, fScreenWidth-64, 56)];
        [_enterBtn addTarget:self action:@selector(enterActions) forControlEvents:UIControlEventTouchUpInside];
        [_enterBtn setTitle:@"下一步" forState:UIControlStateNormal];
    }
    return _enterBtn;
}


- (void)updateBtnStatus
{
    if([self.inputView getInputTextString].length <= 0){

        self.enterBtn.enabled = NO;
        
    }else{

        self.enterBtn.enabled = YES;
    }
}

#pragma mark - actions

- (void)enterActions{
    [self requestAccountExist];
}

//返回事件
- (void)backAction {
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark -- 接口

// 账号是否存在

-(void)requestAccountExist{
    
    AccountExistArg *sdb = [AccountExistArg new];
    sdb.keyword = [self.inputView getInputTextString];
    sdb.appId = 3003;
    
    NSString *ps = sdb.yy_modelToJSONString;
    
    [OCSocketTool send24WithDataString:ps success:^(NSString * result) {

        NSError *error = nil;

        GCLoginAcountExistModel *model = [GCLoginAcountExistModel yy_modelWithJSON:result];

        if (model.exist) {
            if (model.isAccount) {
                // 绑定过手机 或 设置过密码
                if (model.loginType == GCLoginType_PhoneCode || model.setPwd || model.loginType == GCLoginType_oauthPhone) {
                    if(model.setPwd){
                        // 密码登录
                        LHLoginPWDViewController *vc = [LHLoginPWDViewController new];
                        vc.accountNum = [NSString stringWithFormat:@"%@%@",self.regionCode,[self.inputView getInputTextString]];
                        [self.navigationController pushViewController:vc animated:YES];
                    }else{
                        // 手机号登录，验证码
                        LHLoginCodeNumViewController *vc = [LHLoginCodeNumViewController new];
                        vc.phone = [[NSString stringWithFormat:@"%@%@",self.regionCode,[self.inputView getInputTextString]] integerValue];
                        [self.navigationController pushViewController:vc animated:YES];
                    }
                    
                }else{
                    switch (model.loginType) {
                        case GCLoginType_Wechat:
                        {
                            [Global_lh_Current_VC.view showmsg:(@"该账号是使用微信登录的，记得返回使用微信登录哦")];
                        }
                            break;
                        case GCLoginType_QQ:
                        {
                            [Global_lh_Current_VC.view showmsg:(@"该账号是使用QQ登录的，记得返回使用QQ登录哦")];
                        }
                            break;
                        case GCLoginType_Apple:
                        {
                            [Global_lh_Current_VC.view showmsg:(@"该账号是使用苹果登录的，记得返回使用苹果登录哦")];
                        }
                        default:
                            break;
                    }
                }
            }else{
                //
                // 存在，手机号登录
                if(model.setPwd){
                    // 密码登录
                    LHLoginPWDViewController *vc = [LHLoginPWDViewController new];
                    vc.accountNum = [NSString stringWithFormat:@"%@%@",self.regionCode,[self.inputView getInputTextString]];
                    [self.navigationController pushViewController:vc animated:YES];
                }else{
                    // 手机号登录，验证码
                    LHLoginCodeNumViewController *vc = [LHLoginCodeNumViewController new];
                    vc.phone = [[NSString stringWithFormat:@"%@%@",self.regionCode,[self.inputView getInputTextString]] integerValue];
                    [self.navigationController pushViewController:vc animated:YES];
                }
            }
        }else{
            //不存在
            LHLoginCodeNumViewController *vc = [LHLoginCodeNumViewController new];
            vc.phone = [[NSString stringWithFormat:@"%@%@",self.regionCode,[self.inputView getInputTextString]] integerValue];
            [self.navigationController pushViewController:vc animated:YES];
        }
        
    } failure:^(NSString * result) {
        [Global_lh_Current_VC.view showmsg:result];
        NSLog(@"%@", result);
    }];
}

#pragma mark - GCRegisterInputViewDelegate
-(void)input_textFieldDidChangeWithText:(NSString *)text view:(UIView *)view
{
    [self updateBtnStatus];
}

-(void)regionSelert:(UIButton *)button{
    LHLoginRegionViewController *vc = [LHLoginRegionViewController new];
    vc.fregionBlcok = ^(NSString * code) {
        self.regionCode = code;
        [button setTitle:[NSString stringWithFormat:@"+%@",code] forState:0];
    };
    [Global_lh_Current_VC.navigationController pushViewController:vc animated:YES];
}

@end
