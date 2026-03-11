//
//  GCLoginAgreePrivacyView.m
//  GCLogin
//
//  Created by pst on 2022/1/17.
//

#import "QX9_GCLoginAgreePrivacyView_MY7.h"
#import "QX9_GCLoginLinkTextView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCModuleService.h>
#import <GCPublic/GCDataSource.h>

@interface QX9_GCLoginAgreePrivacyView_MY7 ()
/** 同意/不同意 */
@property (nonatomic, strong) UIButton *agreeBtn;
/** 协议内容 */
@property (nonatomic, strong) QX9_GCLoginLinkTextView_MY7 *linkTextView;
@end

@implementation QX9_GCLoginAgreePrivacyView_MY7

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
            NSFontAttributeName: GCFont_Regular(12),
            //NSForegroundColorAttributeName: GCColor_Text2,
            NSForegroundColorAttributeName: [UIColor colorWithWhite:0 alpha:0.5],
        };
        linkTextAttributes = @{
            NSParagraphStyleAttributeName: paragraphStyle,
            NSFontAttributeName: GCFont_Semibold(12),
            //NSForegroundColorAttributeName: GCColor_Text4,
            NSForegroundColorAttributeName: [UIColor blackColor],
        };
        WeakSelf(self);
        GCLoginLinkTextModel *textModel1 = [[GCLoginLinkTextModel alloc] initWithLinkText:@"《隐私政策》" linkUrl:@"1" linkBlock:^(NSString * _Nonnull bLinkText, NSString * _Nonnull bLinkUrl) {
            StrongSelf(self);
            GCLog(@"隐私政策");
            [self linkTextWithOptype:GCLoginAgreePrivacyViewTypePrivacyPolicy];
        }];
        GCLoginLinkTextModel *textModel2 = [[GCLoginLinkTextModel alloc] initWithLinkText:@"《用户协议》" linkUrl:@"2" linkBlock:^(NSString * _Nonnull bLinkText, NSString * _Nonnull bLinkUrl) {
            StrongSelf(self);
            GCLog(@"用户协议");
            [self linkTextWithOptype:GCLoginAgreePrivacyViewTypeUserProtocol];
        }];
//        GCLoginLinkTextModel *textModel3 = [[GCLoginLinkTextModel alloc] initWithLinkText:channelString.length ? channelString : @"" linkUrl:@"3" linkBlock:^(NSString * _Nonnull bLinkText, NSString * _Nonnull bLinkUrl) {
//            StrongSelf(self);
//            GCLog(@"运营商协议");
//            [self linkTextWithOptype:GCLoginAgreePrivacyViewTypePhoneChanel];
//        }];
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
        UIImage *iconNormalImage = [GCLoginModuleService imageNamed:@"login_unselect_icon"];
        UIImage *iconSelectedImage = [GCLoginModuleService imageNamed:@"login_select_icon"];
        [_agreeBtn mwui_setEnlargeEdgeWithLen:10];
        [_agreeBtn setImageEdgeInsets:UIEdgeInsetsMake(4, 4, 4, 4)];
        [_agreeBtn addTarget:self action:@selector(btnClicked:) forControlEvents:UIControlEventTouchUpInside];
        [_agreeBtn setImage:iconNormalImage forState:UIControlStateNormal];
        [_agreeBtn setImage:iconSelectedImage forState:UIControlStateSelected];
        [self addSubview:_agreeBtn];
        [_agreeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self);
            make.size.mas_equalTo(18 + 8);
            make.right.mas_equalTo(self.linkTextView.mas_left);
        }];
    }
    return _agreeBtn;
}

-(QX9_GCLoginLinkTextView_MY7 *)linkTextView{
    if (!_linkTextView) {
        _linkTextView = [QX9_GCLoginLinkTextView_MY7 new];
        _linkTextView.textContainerInset = UIEdgeInsetsZero;
        _linkTextView.scrollEnabled = NO;
        [self addSubview:_linkTextView];
        [_linkTextView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(4);
            make.centerX.equalTo(self.mas_centerX).mas_offset(13);
            make.width.mas_lessThanOrEqualTo(Screen_W - 120);
            make.height.mas_greaterThanOrEqualTo(18);
        }];
    }
    return _linkTextView;
}

#pragma mark -- action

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
