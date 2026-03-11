//
//  LeHuanAppResetPwdViewController.m
//  LeHuanApp
//
//  Created by twksky on 2025/1/14.
//

#import "LHLoginResetPWDViewController.h"



#import "LHLoginInputView.h"

@interface LHLoginResetPWDViewController ()<GCLoginInputViewDelegate>
/** 手机号文本 */
@property (nonatomic, strong) LHLoginInputView *firstPwdView;
/** 验证码文本 */
@property (nonatomic, strong) LHLoginInputView *secondPwdView;
/** 密码 */
@property (nonatomic, strong) NSString *pwdString;

@end

@implementation LHLoginResetPWDViewController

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

- (LHLoginInputView *)firstPwdView {
    if (!_firstPwdView) {
        _firstPwdView = [[LHLoginInputView alloc] init];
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
        // 下一步
        _firstPwdView.didLoginInputViewActionHandle = ^{
            LHLog(@"下一步");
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

- (LHLoginInputView *)secondPwdView {
    if (!_secondPwdView) {
        _secondPwdView = [[LHLoginInputView alloc] init];
        _secondPwdView.iconImgName = @"login_pwd_icon";
        _secondPwdView.placeholdString = @"确认新密码";
        _secondPwdView.nextBtnTitle = @"登录";
        _secondPwdView.isSecretKB = YES;
        _secondPwdView.enableBtnLength = 6;
        _secondPwdView.maxTextLength = 12;
        _secondPwdView.delegate = self;
        // 下一步
        _secondPwdView.didLoginInputViewActionHandle = ^{
            
//            LHLog(@"下一步");
//            // 登录带重置密码功能，不需要在请求重置接口
//            [self requestLoginWithLoginType:GCLoginType_ResetPassword threeAuthCode:@"" phone:self.phone];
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
//-(void)requestLoginWithLoginType:(GCLoginType)loginType threeAuthCode:(NSString *)threeAuthCode phone:(int64_t)phone{
//    [self.view endEditing:YES];
//    
//}

@end
