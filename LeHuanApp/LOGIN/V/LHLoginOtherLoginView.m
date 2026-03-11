//
//  LeHuanAppOtherPhoneLoginView.m
//  LeHuanApp
//
//  Created by twksky on 2025/1/18.
//

#import "LHLoginOtherLoginView.h"

#import "LHLogin3rdLoginView.h"
#import "LHLoginPrivacyUpView.h"

#import "LeHuanApp-Swift.h"

@interface LHLoginOtherLoginView ()
/** 手机号登录 */
@property (nonatomic, strong) UIButton *otherPhoneLoginBtn;
/** 第三方登录 */
@property (nonatomic, strong) LHLogin3rdLoginView *thirdView;
/** 底部同意隐私协议 */
@property (nonatomic, strong) LHLoginPrivacyUpView *agreePrivacyView;

@end

@implementation LHLoginOtherLoginView

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}
#pragma mark -- UI

-(void)configSubviews{
    [self otherPhoneLoginBtn];
    [self thirdView];
    [self agreePrivacyView];
}

// 手机号登录
-(UIButton *)otherPhoneLoginBtn{
    if (!_otherPhoneLoginBtn) {
        _otherPhoneLoginBtn = [[LHUniBtn alloc] initWithFrame:CGRectMake(0, 0, fScreenWidth-64, 56)];
       // _otherPhoneLoginBtn.backgroundColor = Color(@"#15b4ff");
        [_otherPhoneLoginBtn setTitle:@"手机号登录" forState:0];
        _otherPhoneLoginBtn.titleLabel.font = Fnt(16);
        [_otherPhoneLoginBtn addTarget:self action:@selector(otherPhoneClicked:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_otherPhoneLoginBtn];
        [_otherPhoneLoginBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(32);
            make.right.mas_equalTo(-32);
            make.centerX.equalTo(self);
            make.height.mas_equalTo(56);
            make.top.mas_equalTo(0);
        }];
    }
    return _otherPhoneLoginBtn;
}

// 第三方登录
-(LHLogin3rdLoginView *)thirdView{
    if (!_thirdView) {
        _thirdView = [LHLogin3rdLoginView new];
        [self addSubview:_thirdView];
        [_thirdView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self);
            make.top.equalTo(_otherPhoneLoginBtn.mas_bottom).mas_offset(133);
            make.height.mas_equalTo(60);
            make.left.right.equalTo(self);
        }];
    }
    return _thirdView;
}
// 同意隐私协议
- (LHLoginPrivacyUpView *)agreePrivacyView {
    if (!_agreePrivacyView) {
        _agreePrivacyView = [[LHLoginPrivacyUpView alloc] init];
        [self addSubview:_agreePrivacyView];
        [_agreePrivacyView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(0);
            make.right.mas_equalTo(0);
            make.bottom.equalTo(self.thirdView.mas_bottom).mas_offset(30);
            make.height.mas_greaterThanOrEqualTo(28);
        }];
        [_agreePrivacyView updateWithFullText:@"同意《用户协议》和《隐私政策》" channelString:@""];
        
        weakSelf(self);
        _agreePrivacyView.didLoginAgreePrivacyViewActionHandle = ^(GCLoginAgreePrivacyViewType opType) {
            strongSelf(self);
            switch (opType) {
                case GCLoginAgreePrivacyViewTypeAgree:
                {
                    !self.didLoginOtherPhoneLoginViewActionHandle ?: self.didLoginOtherPhoneLoginViewActionHandle(GCLoginOtherPhoneLoginViewTypeAgree);
                }
                    break;
                case GCLoginAgreePrivacyViewTypeDisagree:
                {
                    !self.didLoginOtherPhoneLoginViewActionHandle ?: self.didLoginOtherPhoneLoginViewActionHandle(GCLoginOtherPhoneLoginViewTypeDisagree);
                }
                    break;
                case GCLoginAgreePrivacyViewTypePrivacyPolicy:
                {
                    
                    !self.didLoginOtherPhoneLoginViewActionHandle ?: self.didLoginOtherPhoneLoginViewActionHandle(GCLoginOtherPhoneLoginViewTypePrivacyPolicy);
                }
                    break;
                case GCLoginAgreePrivacyViewTypeUserProtocol:
                {
                    
                    !self.didLoginOtherPhoneLoginViewActionHandle ?: self.didLoginOtherPhoneLoginViewActionHandle(GCLoginOtherPhoneLoginViewTypeUserProtocal);
                }
                    break;
                default:
                    break;
            }
            
        };
    }
    return _agreePrivacyView;
}
#pragma mark -- action
// 手机号登录
-(void)otherPhoneClicked:(UIButton *)button{
    !self.didLoginOtherPhoneLoginViewActionHandle ?: self.didLoginOtherPhoneLoginViewActionHandle(GCLoginOtherPhoneLoginViewTypeOtherPhone);
}
// 更新同意按钮选中状态
-(void)setAgreeBtnWithisSelected:(BOOL)isSelected{
    [self.agreePrivacyView setAgreeBtnWithisSelected:isSelected];
}

@end
