//
//  LHLoginViewController.m
//  LeHuanApp
//
//  Created by twksky on 2025/1/6.
//

#import "LHLoginViewController.h"

#import "LHLoginOtherPhoneViewControlle.h"
#import "LHUserLoginPrivacyToastView.h"

#import "LHLoginOtherLoginView.h"

#import "LHLoginBindNumViewController.h"

#import <AFModule/AFTimer.h>


#import "LeHuanApp-Swift.h"

@interface LHLoginViewController ()

@property(nonatomic,strong)UIImageView *loginTopBg;

@property (nonatomic, strong)UIImageView *logoImgV;

/** 隐私政策弹窗view */
@property (nonatomic, strong) LHUserLoginPrivacyToastView *privacyView;
/** 网易授权失败 或 设备没有手机号 */
@property (nonatomic, strong) LHLoginOtherLoginView *otherPhoneLoginView;

@property (nonatomic, assign) BOOL isCheckProtocol;

@end

@implementation LHLoginViewController

- (void)viewDidLoad {
    [super viewDidLoad];

    [self configSubviews];
    
    // 其他手机号登录
    [self otherPhoneLoginView];
    
    if (LHCache.shared.model.login_toast){
        
    }else{
        self.privacyView.hidden = NO;
    }
}

-(void)dealloc{

    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewWillDisappear:(BOOL)animated
{
    [super viewWillDisappear:animated];
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear: animated];
}

#pragma mark -- UI
-(void)configSubviews{
   
    self.view.backgroundColor = Color(@"#FEE4E6");
    [self loginTopBg];
    
}
#pragma mark -- lazy
// 隐藏政策弹窗
- (LHUserLoginPrivacyToastView *)privacyView {
    if (!_privacyView) {
        _privacyView = [[LHUserLoginPrivacyToastView alloc] initWithFrame:CGRectZero];
        [self.view addSubview:_privacyView];
        [_privacyView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.mas_equalTo(self.view);
        }];
        
        _privacyView.didPrivacyToastViewHandle = ^(GCLoginPrivacyToastViewType optionType) {
            
            switch (optionType) {
                    // 同意
                case GCLoginPrivacyToastViewTypeAgree:
                {
                    LHCache.shared.model.login_toast = true;
                    LHCache.shared.model = LHCache.shared.model;
                }
                    break;
                    // 不同意
                case GCLoginPrivacyToastViewTypeDisagree:
                {
                    exit(0);
                }
                    break;
                    // 隐私政策
                case GCLoginPrivacyToastViewTypePrivacyPolicy:
                {
                    
                    LHWebViewController *web = [LHWebViewController new];
                    LHModel *model = [[LHModel alloc] initWithLhWebName:@"隐私协议" furl:@"https://tcsl.gxdaoqi.com/agreement/1?appId=3003"];
                    web.lh_Model = model;
                    [Global_lh_Current_VC.navigationController pushViewController:web animated:YES];
                }
                    break;
                    // 用户协议
                case GCLoginPrivacyToastViewTypeUserProtocol:
                {
                    
                    LHWebViewController *web = [LHWebViewController new];
                    LHModel *model = [[LHModel alloc] initWithLhWebName:@"用户协议" furl:@"https://tcsl.gxdaoqi.com/agreement/2?appId=3003"];
                    web.lh_Model = model;
                    [Global_lh_Current_VC.navigationController pushViewController:web animated:YES];
                }
                    break;
                default:
                    break;
            }
        };
    }
    return _privacyView;
}


- (UIImageView *)loginTopBg
{
    if (!_loginTopBg) {
        _loginTopBg = UIImageView.new;
        _loginTopBg.contentMode = UIViewContentModeScaleAspectFill;
        _loginTopBg.userInteractionEnabled = YES;
        _loginTopBg.backgroundColor = [UIColor whiteColor];
        [self.view addSubview:_loginTopBg];
        [_loginTopBg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(0);
            make.left.right.bottom.offset(0);
        }];
        
        UIImageView *logoImgV = UIImageView.new;
        logoImgV.image = Img(@"AppLogo");
        [_loginTopBg addSubview:logoImgV];
        CGFloat offsetY = fScreenHeight * 0.20;
        [logoImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(offsetY);
            make.centerX.offset(0);
            make.height.offset(80);
            make.width.offset(80);
        }];
    }
    return _loginTopBg;
}



// 其他手机号登录
-(LHLoginOtherLoginView *)otherPhoneLoginView{
    if (!_otherPhoneLoginView) {
        _otherPhoneLoginView = [LHLoginOtherLoginView new];
        [self.view addSubview:_otherPhoneLoginView];
        
        CGFloat height = 363 - 34 + SafeAreaTop;
        if (fScreenHeight <= 667) {
             height = 310 - 34 + SafeAreaTop;
        }
        
        [_otherPhoneLoginView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.bottom.equalTo(self.view);
            make.height.mas_equalTo(height);
        }];
        weakSelf(self);
        _otherPhoneLoginView.didLoginOtherPhoneLoginViewActionHandle = ^(GCLoginOtherPhoneLoginViewType opType) {
            
            strongSelf(self);
            NSString *uaToastString = [NSString stringWithFormat:@"请勾选%@用户协议",[[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleDisplayName"]];
            
            switch (opType) {
                    
                case GCLoginOtherPhoneLoginViewTypeOtherPhone:
                {
                    if (self.isCheckProtocol) {
                        [Global_lh_Current_VC.navigationController pushViewController:[LHLoginOtherPhoneViewControlle new] animated:YES];
                    }else{
                        [self.view showmsg:uaToastString];
                    }
                    
                }
                    break;
                case GCLoginOtherPhoneLoginViewTypeWechat:
                {
                    if (self.isCheckProtocol) {
                        
                    }else{
                        [self.view showmsg:uaToastString];
                    }
                }
                    break;
                case GCLoginOtherPhoneLoginViewTypeQQ:
                {
                    if (self.isCheckProtocol) {
                        
                    }else{
                        [self.view showmsg:uaToastString];
                    }
                }
                    break;
                case GCLoginOtherPhoneLoginViewTypeApple:
                {
                    if (self.isCheckProtocol) {
                        
                    }else{
                        [self.view showmsg:uaToastString];
                    }
                }
                    break;
                case GCLoginOtherPhoneLoginViewTypeAgree:
                {
                    [self updateCheckProtocolIsAgree:YES];
                }
                    break;
                case GCLoginOtherPhoneLoginViewTypeDisagree:
                {
                    [self updateCheckProtocolIsAgree:NO];
                }
                    break;
                case GCLoginOtherPhoneLoginViewTypeUserProtocal:
                {
                    LHWebViewController *web = [LHWebViewController new];
                    LHModel *model = [[LHModel alloc] initWithLhWebName:@"用户协议" furl:@"https://tcsl.gxdaoqi.com/agreement/2?appId=3003"];
                    web.lh_Model = model;
                    [Global_lh_Current_VC.navigationController pushViewController:web animated:YES];
                }
                    break;
                case GCLoginOtherPhoneLoginViewTypePrivacyPolicy:
                {
                    LHWebViewController *web = [LHWebViewController new];
                    LHModel *model = [[LHModel alloc] initWithLhWebName:@"隐私协议" furl:@"https://tcsl.gxdaoqi.com/agreement/1?appId=3003"];
                    web.lh_Model = model;
                    [Global_lh_Current_VC.navigationController pushViewController:web animated:YES];
                }
                    break;
                default:
                    break;
            }
        };
    }
    return _otherPhoneLoginView;
}

#pragma mark -- action

// 修改隐私协议勾选状态
-(void)updateCheckProtocolIsAgree:(BOOL)isAgree{
    self.isCheckProtocol = isAgree;
    [self.otherPhoneLoginView setAgreeBtnWithisSelected:isAgree];
}

@end

