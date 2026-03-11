//
//  GCLoginPrivacyToastView.m
//  GCLogin
//
//  Created by pst on 2022/1/14.
//

#import "QX9_GCLoginPrivacyToastView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCModuleService.h>
#import "QX9_GCLoginLinkTextView_MY7.h"
#import "QX9_GCPlistInfo_MY7.h"

@interface QX9_GCLoginPrivacyToastView_MY7 ()
/** 背景 */
@property (nonatomic, strong) UIView *bgView;
/** 背景图 */
@property (nonatomic, strong) UIImageView *bgImg;
/** 主标题 */
@property (nonatomic, strong) UILabel *titLab;
/** 协议内容 */
@property (nonatomic, strong) QX9_GCLoginLinkTextView_MY7 *linkTextView;
/** 同意按钮 */
@property (nonatomic, strong) UIButton *agreeBtn;
/** 不同意按钮 */
@property (nonatomic, strong) UIButton *disagreeBtn;
@end

@implementation QX9_GCLoginPrivacyToastView_MY7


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
    self.backgroundColor = GCColorFromStringA(@"000000", 0.6);
    [self bgView];
    [self bgImg];
    [self titLab];
    [self linkTextView];
    [self agreeBtn];
    [self disagreeBtn];
}

#pragma mark -- lazy

- (UIView *)bgView {
    if (!_bgView) {
        _bgView = [[UIView alloc] init];
        _bgView.backgroundColor = UIColor.whiteColor;
        _bgImg.clipsToBounds = YES;
        GCViewRadius(_bgView, 16);
        [self addSubview:_bgView];
        [_bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.centerY.mas_equalTo(self);
            make.left.mas_equalTo(60);
            make.right.mas_equalTo(-60);
            make.height.mas_equalTo(478);
        
        }];
    }
    return _bgView;
}
        
 
- (UIImageView *)bgImg {
    if (!_bgImg) {
        _bgImg = [[UIImageView alloc] init];
        [self.bgView addSubview:_bgImg];
//        CGFloat height = (Screen_W - (26 * 2)) * 320.0/646;
        _bgImg.image = [GCModuleService imageNamed:@"AlertBg"];
        [_bgImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.bgView);
            // 646 * 320
//            make.height.mas_equalTo(height);
        }];
    }
    return _bgImg;
}
        
- (UILabel *)titLab {
    if (!_titLab) {
        _titLab = [[UILabel alloc] init];
        _titLab.textColor = GCColor_Text1;
        _titLab.font = GCFont_Semibold(22);
        _titLab.textAlignment = NSTextAlignmentCenter;
        _titLab.text = [NSString stringWithFormat:@"欢迎使用%@",kAppName];
        [self.bgView addSubview:_titLab];
        [_titLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.bgView.mas_centerX);
            make.top.mas_equalTo(26);
            make.height.mas_equalTo(30);
        }];
    }
    return _titLab;
}

-(QX9_GCLoginLinkTextView_MY7 *)linkTextView{
    if (!_linkTextView) {
        _linkTextView = [QX9_GCLoginLinkTextView_MY7 new];
        NSDictionary *fullTextAttributes;
        NSDictionary *linkTextAttributes;
        NSMutableParagraphStyle *paragraphStyle = [NSMutableParagraphStyle new];
        paragraphStyle.lineBreakMode = NSLineBreakByCharWrapping;
        paragraphStyle.lineHeightMultiple = 0.91;
//        paragraphStyle.lineSpacing = 0.0;                   //段内行间距
//        paragraphStyle.paragraphSpacing = 6;              //段落间距
//        paragraphStyle.firstLineHeadIndent = 0.0;           //段首行缩进
        paragraphStyle.alignment = NSTextAlignmentLeft;   // 文本居中
        fullTextAttributes = @{
            NSParagraphStyleAttributeName: paragraphStyle,
            NSFontAttributeName: GCFont_Regular(11),
            NSForegroundColorAttributeName: GCColor_Text3,
        };
        linkTextAttributes = @{
            NSParagraphStyleAttributeName: paragraphStyle,
            NSFontAttributeName: GCFont_Semibold(11),
            NSForegroundColorAttributeName: GCColor_Main,
        };
        WeakSelf(self);
        GCLoginLinkTextModel *textModel1 = [[GCLoginLinkTextModel alloc] initWithLinkText:@"《隐私政策》" linkUrl:@"1" linkBlock:^(NSString * _Nonnull bLinkText, NSString * _Nonnull bLinkUrl) {
            StrongSelf(self);
            GCLog(@"隐私政策");
            [self didLintTextWithOptionType:GCLoginPrivacyToastViewTypePrivacyPolicy];
        }];
        GCLoginLinkTextModel *textModel2 = [[GCLoginLinkTextModel alloc] initWithLinkText:@"《用户协议》" linkUrl:@"2" linkBlock:^(NSString * _Nonnull bLinkText, NSString * _Nonnull bLinkUrl) {
            StrongSelf(self);
            GCLog(@"用户协议");
            [self didLintTextWithOptionType:GCLoginPrivacyToastViewTypeUserProtocol];
        }];
        GCLoginLinkTextModel *textModel3 = [[GCLoginLinkTextModel alloc] initWithLinkText:@"《隐私政策》和" linkUrl:@"loginPrivacy3" linkBlock:^(NSString * _Nonnull bLinkText, NSString * _Nonnull bLinkUrl) {
            StrongSelf(self);
            GCLog(@"隐私政策");
            [self didLintTextWithOptionType:GCLoginPrivacyToastViewTypePrivacyPolicy];
        }];
        GCLoginLinkTextModel *textModel4 = [[GCLoginLinkTextModel alloc] initWithLinkText:@"《用户协议》进" linkUrl:@"loginPrivacy4" linkBlock:^(NSString * _Nonnull bLinkText, NSString * _Nonnull bLinkUrl) {
            StrongSelf(self);
            GCLog(@"用户协议");
            [self didLintTextWithOptionType:GCLoginPrivacyToastViewTypeUserProtocol];
        }];
        
        NSString *fullText = [NSString stringWithFormat:@"感谢您下载%@！%@非常重视您的个人信息保护，我们依据监管要求更新了%@《隐私政策》及《用户协议》，特向您说明如下：\n1、为了保障平台安全及运营安全，我们会申请系统权限及手机设备信息用于安全风控；\n2、为了更好体验部分功能，您可以自行选择开启所需权限，GPS、摄像头、麦克风、相册等敏感权限均不会默认开启，只有经过明示授权才会为实现功能或服务时使用，您均可拒绝且不影响您继续使用%@；\n3、未经您同意，我们不会从第三方获取、共享或向其提供您的信息；\n4、您可以查询、更正、删除您的个人信息，我们也提供账户注销的渠道。\n我们重视与保障您的个人隐私，关于个人信息收集和使用的详细信息，您可以点击阅读%@《隐私政策》和《用户协议》进行了解。",kAppName,kAppName,kAppName,kAppName,kAppName];
        
        [_linkTextView setFullText:fullText fullTextAttributes:fullTextAttributes linkTextModels:@[textModel1, textModel2,textModel3,textModel4] linkTextAttributes:linkTextAttributes];
        
        _linkTextView.textContainerInset = UIEdgeInsetsZero;
        _linkTextView.textContainer.lineFragmentPadding = 0;
        _linkTextView.scrollEnabled = YES;
        [self.bgView addSubview:_linkTextView];
        [_linkTextView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.titLab.mas_bottom).mas_offset(12);
            make.left.mas_equalTo(26);
            make.right.mas_equalTo(-26);
            make.height.mas_lessThanOrEqualTo(294);
        }];
    }
    return _linkTextView;
}

- (UIButton *)agreeBtn {
    if (!_agreeBtn) {
        _agreeBtn = [UIButton new];
        [_agreeBtn setTitle:@"同意并进入APP" forState:0];
        [_agreeBtn setTitleColor:UIColor.whiteColor forState:0];
        _agreeBtn.backgroundColor = GCColor_Main;
        _agreeBtn.titleLabel.font = GCFont_Regular(16);
        GCViewRadius(_agreeBtn, 10);
        _agreeBtn.tag = 0;
        [_agreeBtn addTarget:self action:@selector(btnClicked:) forControlEvents:UIControlEventTouchUpInside];
        [self.bgView addSubview:_agreeBtn];
        [_agreeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(26);
            make.right.mas_equalTo(-26);
            make.height.mas_equalTo(44);
            make.top.mas_equalTo(self.linkTextView.mas_bottom).mas_offset(22);
        }];
    }
    return _agreeBtn;
}

- (UIButton *)disagreeBtn {
    if (!_disagreeBtn) {
        _disagreeBtn = [UIButton new];
        [_disagreeBtn setTitle:@"不同意并退出" forState:0];
        [_disagreeBtn setTitleColor:GCColor_Text1 forState:0];
        _disagreeBtn.backgroundColor = [UIColor clearColor];
        _disagreeBtn.titleLabel.font = GCFont_Regular(12);
        GCViewRadius(_agreeBtn, 10);
        _disagreeBtn.tag = 1;
        [_disagreeBtn addTarget:self action:@selector(btnClicked:) forControlEvents:UIControlEventTouchUpInside];
        [self.bgView addSubview:_disagreeBtn];
        [_disagreeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(26);
            make.right.mas_equalTo(-26);
            make.height.mas_equalTo(12);
            make.top.mas_equalTo(self.agreeBtn.mas_bottom).mas_offset(12);
            make.bottom.mas_equalTo(-22);
        }];
    }
    return _disagreeBtn;
}

#pragma mark -- action

// 点击同意/不同意
-(void)btnClicked:(UIButton *)button{
    self.hidden = YES;
    switch (button.tag) {
        case 0:
        {
            !self.didPrivacyToastViewHandle ?: self.didPrivacyToastViewHandle(GCLoginPrivacyToastViewTypeAgree);
        }
            break;
        case 1:
        {
            !self.didPrivacyToastViewHandle ?: self.didPrivacyToastViewHandle(GCLoginPrivacyToastViewTypeDisagree);
        }
            break;
        default:
            break;
    }
}

// 点击文本链接
-(void)didLintTextWithOptionType:(GCLoginPrivacyToastViewType)opType{
    self.hidden = YES;
    !self.didPrivacyToastViewHandle ?: self.didPrivacyToastViewHandle(opType);
}


@end
