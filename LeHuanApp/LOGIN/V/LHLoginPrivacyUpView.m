//
//  LHLoginPrivacyUpView.m
//  LeHuanApp
//
//  Created by twksky on 2025/1/6.
//

#import "LHLoginPrivacyUpView.h"
#import "LHLoginLinkTxtView.h"


@interface LHLoginPrivacyUpView ()
/** 同意/不同意 */
@property (nonatomic, strong) UIButton *agreeBtn;
/** 协议内容 */
@property (nonatomic, strong) LHLoginLinkTxtView *linkTextView;
@end

@implementation LHLoginPrivacyUpView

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
    self.userInteractionEnabled = YES;
    [self linkTextView];
    [self agreeBtn];
}

#pragma mark -- 数据
/**
 *  更新文本内容
 *  fullText
 *  channelString：运营商协议
 */
-(void)updateWithFullText:(NSString *)fullText channelString:(NSString *)channelString{
    if (fullText.length > 0) {
        NSDictionary *fullTextAttributes;
        NSDictionary *linkTextAttributes;
        NSMutableParagraphStyle *paragraphStyle = [NSMutableParagraphStyle new];
        paragraphStyle.lineBreakMode = NSLineBreakByCharWrapping;
        paragraphStyle.lineSpacing = 0.0;                   //段内行间距
        paragraphStyle.paragraphSpacing = 6;              //段落间距
        paragraphStyle.firstLineHeadIndent = 0.0;           //段首行缩进
        paragraphStyle.alignment = NSTextAlignmentCenter;   // 文本居中
        fullTextAttributes = @{
            NSParagraphStyleAttributeName: paragraphStyle,
            NSFontAttributeName: Fnt(12),
            NSForegroundColorAttributeName: Color(@"#CCCCCC"),
            //NSForegroundColorAttributeName: [UIColor colorWithWhite:1 alpha:0.5],
        };
        linkTextAttributes = @{
            NSParagraphStyleAttributeName: paragraphStyle,
            NSFontAttributeName: Fnt(@12),
            NSForegroundColorAttributeName: Color(@"#15b4ff"),
            //NSForegroundColorAttributeName: [UIColor whiteColor],
        };
        
        weakSelf(self);
        GCLoginLinkTextModel *textModel1 = [[GCLoginLinkTextModel alloc] initWithLinkText:@"《隐私政策》" linkUrl:@"1" linkBlock:^(NSString * _Nonnull bLinkText, NSString * _Nonnull bLinkUrl) {
            strongSelf(self);
            
            [self linkTextWithOptype:GCLoginAgreePrivacyViewTypePrivacyPolicy];
        }];
        GCLoginLinkTextModel *textModel2 = [[GCLoginLinkTextModel alloc] initWithLinkText:@"《用户协议》" linkUrl:@"2" linkBlock:^(NSString * _Nonnull bLinkText, NSString * _Nonnull bLinkUrl) {
            strongSelf(self);
            
            [self linkTextWithOptype:GCLoginAgreePrivacyViewTypeUserProtocol];
        }];
        
        [_linkTextView setFullText:fullText fullTextAttributes:fullTextAttributes linkTextModels:@[textModel1, textModel2] linkTextAttributes:linkTextAttributes];
    }
}
// 更新同意按钮选中状态
-(void)setAgreeBtnWithisSelected:(BOOL)isSelected{
    self.agreeBtn.selected = isSelected;
}


#pragma mark -- lazy

- (UIButton *)agreeBtn {
    if (!_agreeBtn) {
        _agreeBtn = [UIButton new];
        UIImage *iconNormalImage = Img(@"login_unselect_icon");
        UIImage *iconSelectedImage = Img(@"login_select_icon");
        
        [_agreeBtn addTarget:self action:@selector(btnClicked:) forControlEvents:UIControlEventTouchUpInside];
        [_agreeBtn setImage:iconNormalImage forState:UIControlStateNormal];
        [_agreeBtn setImage:iconSelectedImage forState:UIControlStateSelected];
        [self addSubview:_agreeBtn];
        [_agreeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self).offset(2);
            make.size.mas_equalTo(18);
            make.right.mas_equalTo(self.linkTextView.mas_left);
        }];
    }
    return _agreeBtn;
}

-(LHLoginLinkTxtView *)linkTextView{
    if (!_linkTextView) {
        _linkTextView = [LHLoginLinkTxtView new];
        _linkTextView.textContainerInset = UIEdgeInsetsZero;
        _linkTextView.scrollEnabled = NO;
        [self addSubview:_linkTextView];
        [_linkTextView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(4);
            make.centerX.equalTo(self.mas_centerX).mas_offset(13);
            make.width.mas_lessThanOrEqualTo(fScreenWidth - 120);
            make.height.mas_greaterThanOrEqualTo(18);
        }];
    }
    return _linkTextView;
}

// 同意/不同意
-(void)btnClicked:(UIButton *)button{
    button.selected = !button.isSelected;
    if (button.selected) {
        !self.didLoginAgreePrivacyViewActionHandle ?: self.didLoginAgreePrivacyViewActionHandle(GCLoginAgreePrivacyViewTypeAgree);
    }
    else{
        !self.didLoginAgreePrivacyViewActionHandle ?: self.didLoginAgreePrivacyViewActionHandle(GCLoginAgreePrivacyViewTypeDisagree);
    }
}

// 点击事件
-(void)linkTextWithOptype:(GCLoginAgreePrivacyViewType)opType{
    !self.didLoginAgreePrivacyViewActionHandle ?: self.didLoginAgreePrivacyViewActionHandle(opType);
}

@end
