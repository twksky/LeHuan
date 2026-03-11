//
//  GCLoginOtherPhoneLoginView.m
//  GCLogin
//
//  Created by pst on 2022/1/18.
//

#import "QX9_GCLoginOtherPhoneLoginView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCLoginThirdLoginView_MY7.h"
#import "QX9_GCLoginAgreePrivacyView_MY7.h"
#import "UIView+Gradient.h"

@interface QX9_GCLoginOtherPhoneLoginView_MY7 ()
/** 手机号登录 */
@property (nonatomic, strong) UIButton *otherPhoneLoginBtn;
/** 中科人卫客服 */
@property (nonatomic, strong) UILabel *kefuBtn;
@property (nonatomic, strong) UIView *kefuline;
/** 第三方登录 */
@property (nonatomic, strong) QX9_GCLoginThirdLoginView_MY7 *thirdView;
/** 底部同意隐私协议 */
@property (nonatomic, strong) QX9_GCLoginAgreePrivacyView_MY7 *agreePrivacyView;

@end

@implementation QX9_GCLoginOtherPhoneLoginView_MY7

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
    [self kefuBtn];
    [self kefuline];
    [self thirdView];
    [self agreePrivacyView];
}
// 手机号登录
-(UILabel *)kefuBtn{
    if (!_kefuBtn) {
        _kefuBtn = [UILabel new];
       // _otherPhoneLoginBtn.backgroundColor = GCColor_Main;
//        _kefuBtn.text = @"如果登录遇到问题，请联系客服";
        NSString * expTitleStr = @"如果登录遇到问题，请联系客服";
        NSMutableAttributedString * attStr = [[NSMutableAttributedString alloc] initWithString:expTitleStr];
        [attStr addAttributes:@{NSForegroundColorAttributeName:[UIColor blackColor]} range:NSMakeRange(0, @"如果登录遇到问题，".length)];
        [attStr addAttributes:@{NSForegroundColorAttributeName:[UIColor greenColor]} range:NSMakeRange(@"如果登录遇到问题，".length, @"请联系客服".length)];
        _kefuBtn.attributedText = attStr;
        
        _kefuBtn.font = GCFont_Medium(14);
        UITapGestureRecognizer *tap1 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(kefuClicked:)];
        [_kefuBtn addGestureRecognizer:tap1];
        _kefuBtn.textAlignment = NSTextAlignmentCenter;
        _kefuBtn.numberOfLines = 0;
        _kefuBtn.userInteractionEnabled = YES;
        [_kefuBtn sizeToFit];
        [self addSubview:_kefuBtn];
        [_kefuBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(32);
//            make.right.mas_equalTo(-32);
            make.centerX.equalTo(self);
            make.height.mas_equalTo(34*2);
            make.top.mas_equalTo(50+12);
        }];
    }
    return _kefuBtn;
}
-(UIView *)kefuline{
    if (!_kefuline) {
        _kefuline = [[UIView alloc] init];
        _kefuline.backgroundColor = [UIColor greenColor];
        [self addSubview:_kefuline];
        [_kefuline mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.left.mas_equalTo(32);
//            make.right.mas_equalTo(-32);
            make.right.equalTo(_kefuBtn);
            make.height.mas_equalTo(1);
            make.width.mas_equalTo(95);
            make.top.mas_equalTo(50+12+28);
        }];
        _kefuline.hidden = YES;
    }
    return _kefuline;
}

// 手机号登录
-(UIButton *)otherPhoneLoginBtn{
    if (!_otherPhoneLoginBtn) {
        _otherPhoneLoginBtn = [UIButton new];
       // _otherPhoneLoginBtn.backgroundColor = GCColor_Main;
        [_otherPhoneLoginBtn setTitle:@"手机号登录" forState:0];
        UIColor *color1 = GCColor_Main;
        UIColor *color2 = GCColor_Main;
        [_otherPhoneLoginBtn setupGradientViewLeftRightWithColors:@[color1,color2]];
        GCViewRadius(_otherPhoneLoginBtn, 6.0f);
        [_otherPhoneLoginBtn setTitleColor:[UIColor whiteColor] forState:0];
        _otherPhoneLoginBtn.titleLabel.font = GCFont_Regular(16);
        [_otherPhoneLoginBtn addTarget:self action:@selector(otherPhoneClicked:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_otherPhoneLoginBtn];
        [_otherPhoneLoginBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(32);
            make.right.mas_equalTo(-32);
            make.centerX.equalTo(self);
            make.height.mas_equalTo(50);
            make.top.mas_equalTo(0);
        }];
    }
    return _otherPhoneLoginBtn;
}

// 第三方登录
-(QX9_GCLoginThirdLoginView_MY7 *)thirdView{
    if (!_thirdView) {
        _thirdView = [QX9_GCLoginThirdLoginView_MY7 new];
        [self addSubview:_thirdView];
        [_thirdView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self);
            make.top.equalTo(_otherPhoneLoginBtn.mas_bottom).mas_offset(133);
            make.height.mas_equalTo(60);
            make.left.right.equalTo(self);
        }];
        WeakSelf(self);
        _thirdView.didLoginThirdLoginViewActionHandle = ^(GCLoginThirdLoginViewType opType) {
            StrongSelf(self);
            switch (opType) {
                case GCLoginThirdLoginViewTypeWechat:
                {
                    !self.didLoginOtherPhoneLoginViewActionHandle ?: self.didLoginOtherPhoneLoginViewActionHandle(GCLoginOtherPhoneLoginViewTypeWechat);
                }
                    break;
                case GCLoginThirdLoginViewTypeQQ:
                {
                    !self.didLoginOtherPhoneLoginViewActionHandle ?: self.didLoginOtherPhoneLoginViewActionHandle(GCLoginOtherPhoneLoginViewTypeQQ);
                }
                    break;
                case GCLoginThirdLoginViewTypeApple:
                {
                    !self.didLoginOtherPhoneLoginViewActionHandle ?: self.didLoginOtherPhoneLoginViewActionHandle(GCLoginOtherPhoneLoginViewTypeApple);
                }
                    break;
                default:
                    break;
            }
        };
    }
    return _thirdView;
}
// 同意隐私协议
- (QX9_GCLoginAgreePrivacyView_MY7 *)agreePrivacyView {
    if (!_agreePrivacyView) {
        _agreePrivacyView = [[QX9_GCLoginAgreePrivacyView_MY7 alloc] init];
        [self addSubview:_agreePrivacyView];
        [_agreePrivacyView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(0);
            make.right.mas_equalTo(0);
//            make.bottom.mas_equalTo(-(50 - 34 + SafeArea_H));
            make.bottom.equalTo(self.thirdView.mas_bottom).mas_offset(30);
            make.height.mas_greaterThanOrEqualTo(28);
        }];
        [_agreePrivacyView updateWithFullText:@"同意《用户协议》《隐私政策》" channelString:@""];
        WeakSelf(self);
        _agreePrivacyView.didLoginAgreePrivacyViewActionHandle = ^(GCLoginAgreePrivacyViewType opType) {
            StrongSelf(self);
            switch (opType) {
                case GCLoginAgreePrivacyViewTypeAgree:
                {
                    GCLog(@"同意");
                    !self.didLoginOtherPhoneLoginViewActionHandle ?: self.didLoginOtherPhoneLoginViewActionHandle(GCLoginOtherPhoneLoginViewTypeAgree);
                }
                    break;
                case GCLoginAgreePrivacyViewTypeDisagree:
                {
                    GCLog(@"不同意");
                    !self.didLoginOtherPhoneLoginViewActionHandle ?: self.didLoginOtherPhoneLoginViewActionHandle(GCLoginOtherPhoneLoginViewTypeDisagree);
                }
                    break;
                case GCLoginAgreePrivacyViewTypePrivacyPolicy:
                {
                    GCLog(@"隐私政策");
                    !self.didLoginOtherPhoneLoginViewActionHandle ?: self.didLoginOtherPhoneLoginViewActionHandle(GCLoginOtherPhoneLoginViewTypePrivacyPolicy);
                }
                    break;
                case GCLoginAgreePrivacyViewTypeUserProtocol:
                {
                    GCLog(@"用户协议");
                    !self.didLoginOtherPhoneLoginViewActionHandle ?: self.didLoginOtherPhoneLoginViewActionHandle(GCLoginOtherPhoneLoginViewTypeUserProtocal);
                }
                    break;
                case GCLoginAgreePrivacyViewTypePhoneChanel:
                {
                    GCLog(@"运营商协议");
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
-(void)kefuClicked:(UIButton *)button{
    [GCMineModuleService pushCustomerServiceViewController];
}
// 更新同意按钮选中状态
-(void)setAgreeBtnWithisSelected:(BOOL)isSelected{
    [self.agreePrivacyView setAgreeBtnWithisSelected:isSelected];
}

@end
