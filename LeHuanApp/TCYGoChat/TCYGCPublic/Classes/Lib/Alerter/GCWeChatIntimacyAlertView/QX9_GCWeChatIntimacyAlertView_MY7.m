//
//  QX9_GCWeChatIntimacyAlertView_MY7.m
//  AFBrowser
//
//  Created by Apple on 2024/4/19.
//

#import "QX9_GCWeChatIntimacyAlertView_MY7.h"
#import "GCPublic.h"
#import "UIView+Gradient.h"
#import "MWCache+MemoryAndDisk.h"
#import "AttributedStringCommon.h"
#import "GCSystemMessageContent.h"
#import "QX9_GCIntimacyRemindItem_MY7.h"
#import "QX9_GCWeChatIntimacyAlertView_MY7.h"

@interface QX9_GCWeChatIntimacyAlertView_MY7 ()

@property (nonatomic,strong) UIImageView *topImgV;
@property (nonatomic,strong) UIView *containerV;

@property (nonatomic, strong) UILabel *contentLb;

@property (nonatomic, strong) GCServiceTipMessageContent* model;

@property (nonatomic, strong) QX9_GCIntimacyRemindItem_MY7* remindItem;





@end

@implementation QX9_GCWeChatIntimacyAlertView_MY7

- (instancetype)initWithModel:(id)model
{
    self = [super init];
    if (self) {
        _model = model;
        
        
       // [self testDic];
        
        [self setUpUI];
    }
    return self;
}

- (void)testDic
{
    
    NSMutableArray *tipsArray = [NSMutableArray array];
    NSDictionary *tipD1 = @{@"text":@"与普通的哈密瓜亲密等级达到",@"c":@"#333333"};
    NSDictionary *tipD2 = @{@"text":@"【相依】\n",@"c":@"#FF4575"};
    NSDictionary *tipD3 = @{@"text":@"告诉你一个小秘密，",@"c":@"#333333"};
    NSDictionary *tipD4 = @{@"text":@"达到",@"c":@"#333333"};
    NSDictionary *tipD5 = @{@"text":@" 微信分享\n",@"c":@"#FF4575"};
    
    
    NSDictionary *tipD7 = @{@"text":@"送个礼物表达下诚意吧，别错过命中注定的缘分！",@"c":@"#333333"};
    
    [tipsArray addObject:tipD1];
    [tipsArray addObject:tipD2];
    [tipsArray addObject:tipD3];
    [tipsArray addObject:tipD4];
    [tipsArray addObject:tipD5];

    [tipsArray addObject:tipD7];
    
    NSDictionary *dict = @{@"type":@(38),@"tipsArray":tipsArray,@"payload":@{@"targetId":@(2011531),@"content":@""}};
                                  
 _model =    [GCServiceTipMessageContent yy_modelWithJSON:dict];
    
    
}

- (void)setUpUI
{
    [self addSubview:self.containerV];
    [self addSubview:self.topImgV];
    
    CGFloat topImgH = 90;
    CGFloat offsetX = 40;
    
    [self.topImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.centerX.offset(0);
        make.height.equalTo(@(90));
    }];
    
    [self.containerV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.topImgV.mas_centerY);
       // make.centerX.offset(0);
    
        make.left.offset(0);
        make.right.offset(-0);
      //  make.bottom.offset(0);
    }];
    
    
    _remindItem = [QX9_GCIntimacyRemindItem_MY7 yy_modelWithJSON:_model.payload];
    GCViewRadius(_containerV, 20);
    UIColor *contaerColor1 = [UIColor colorWithHexString:@"#FFD5EB"];
    UIColor *contaerColor2 = [UIColor colorWithHexString:@"#FFFFFF"];
    [self.containerV setupGradientViewUpDownWithColors:@[contaerColor1,contaerColor2]];
    
    UILabel *titleLb = UILabel.new;
    titleLb.font = GCFont_Bold(20);
    titleLb.textAlignment = NSTextAlignmentCenter;
    titleLb.text = @"恭喜你";
    [self.containerV addSubview:titleLb];
    
    [titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(topImgH/2.0f+10);
        make.centerX.offset(0);
    }];
    
    [self.containerV addSubview:self.contentLb];
    self.contentLb.numberOfLines = 0;
    
    
    
    
   // self.contentLb.text = @"与 xxxx 亲密等级达到【相互熟悉】告诉你一个小秘密，达到20级可进行 微信分享，送个礼物表达下诚意吧，别错过命中注定的缘分！";
    
   // self.contentLb.attributedText = [self makeAttribute:_model.tipsArray];
    self.contentLb.attributedText = _model.makeAttribute;
    
    CGFloat textOffsetX = 30;
    CGFloat textWidth = Screen_W - (textOffsetX+offsetX)*2;
    self.contentLb.font = GCFont(10);
    self.contentLb.numberOfLines = 0;
    
    
    CGSize size = [AttributedStringCommon sizeWithText:self.contentLb.attributedText.string font:GCFont(10) maxSize:CGSizeMake(textWidth, CGFLOAT_MAX)];
   // [self.contentLb sizeToFit];
    
    [self.contentLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(titleLb.mas_bottom).offset(13);
        make.left.offset(textOffsetX);
        make.right.offset(-textOffsetX);
        make.height.equalTo(@(size.height+5));
    }];
    
    
    
    UIButton *enterBtn = UIButton.new;
    enterBtn.titleLabel.font = GCFont_Bold(14);
    [enterBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [self.containerV addSubview:enterBtn];
    CGFloat btnH = 40;
    
    GCViewRadius(enterBtn, btnH/2.0f);
    [enterBtn addTarget:self action:@selector(enterActions:) forControlEvents:UIControlEventTouchUpInside];
    NSString *title = MWCache.user.isMale ? @"立即送礼":@"上传微信";
    [enterBtn setTitle:title forState:UIControlStateNormal];
    
    UIColor *color1 = [UIColor colorWithHexString:@"#FF9595"];
    UIColor *color2 = [UIColor colorWithHexString:@"#FF14CA"];
    [enterBtn setupGradientViewLeftRightWithColors:@[color1,color2]];
    
    
    BOOL isMale = MWCache.user.isMale;
   
    [enterBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentLb.mas_bottom).offset(20);
        make.left.offset(27);
        make.right.offset(-27);
        make.height.equalTo(@(btnH));
        if (isMale) {
            make.bottom.offset(-30);
        }
    }];
    
    
    if (!isMale) {
        UIButton *chatBtn = UIButton.new;
        [chatBtn setTitle:@"继续聊天" forState:UIControlStateNormal];
        chatBtn.titleLabel.font = GCFont(14);
        [chatBtn setTitleColor:[UIColor colorWithHexString:@"#000000"] forState:UIControlStateNormal];
        [self.containerV addSubview:chatBtn];
        [chatBtn addTarget:self action:@selector(chatActions) forControlEvents:UIControlEventTouchUpInside];
        
        [chatBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(enterBtn.mas_bottom);
            make.left.offset(27);
            make.right.offset(-27);
            make.height.equalTo(@(40));
            make.bottom.offset(0);
        }];
    }
    
    
    [self layoutIfNeeded];
    
    CGFloat height = [self.containerV systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    self.frame = CGRectMake(0, 0, Screen_W-offsetX*2, height + topImgH/2.0f);
    
}


- (NSMutableAttributedString *)makeAttribute:(NSArray *)tipsArray {
    
    UIFont *font = GCFont(10);
    
    NSMutableAttributedString *attributeText = [[NSMutableAttributedString alloc] init];
   
    for (int i = 0; i<tipsArray.count; i++) {
        NSDictionary *adict = tipsArray[i];
        NSString *text = adict[@"text"] ?: @"";
        NSString *color = adict[@"c"] ?: @"#333333";
        NSMutableAttributedString *itemsAs = [AttributedStringCommon textAttributedString:text font:font textColor:[UIColor colorWithHexString:color] scale:NO];
       // [attributeText insertAttributedString:itemsAs atIndex:0];
        [attributeText appendAttributedString:itemsAs];
    }
    
    [AttributedStringCommon qh_attributeTextAligment:attributeText aligment:NSTextAlignmentCenter];
    return attributeText;
}

#pragma mark - getter

- (UIView *)containerV
{
    if (!_containerV) {
        _containerV = UIView.new;
        _containerV.backgroundColor = [UIColor whiteColor];
    }
    return _containerV;
}

- (UIImageView *)topImgV
{
    if (!_topImgV) {
        _topImgV = UIImageView.new;
        _topImgV.image = [GCModuleService imageNamed:@"wechat_love"];
    }
    return _topImgV;
}

- (UILabel *)contentLb
{
    if (!_contentLb) {
        _contentLb = UILabel.new;
        
    }
    return _contentLb;
}

#pragma mark - actions

- (void)enterActions:(UIButton *)btn
{
    
    if (MWCache.user.isMale) {
        // 去送礼物
        if([GoChat.currentVc isKindOfClass:NSClassFromString(@"QX9_GCChatViewController_MY7")]){
            
            [[NSNotificationCenter defaultCenter] postNotificationName:GCNotification_ShowChatViewGiftView object:nil];
            
            !_closeHandler ?: _closeHandler();
            return;
        }
        UIViewController *vc = [GCIMModuleService getChatViewControllerFromWeChatWithConversationId:self.remindItem.target_id ];
        [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
        
    }else{
        // 去微信界面
        UIViewController *vc = [GCMineModuleService getEditWeChatVc];
        [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
    }
    
    !_closeHandler ?: _closeHandler();
}

- (void)chatActions{
    
    if([GoChat.currentVc isKindOfClass:NSClassFromString(@"QX9_GCChatViewController_MY7")]){
        !_closeHandler ?: _closeHandler();
        return;
    }
    
    
    UIViewController *vc = [GCIMModuleService getChatViewControllerWithConversationId:self.remindItem.target_id type:GCConversationTypeChat];
    [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
    
    !_closeHandler ?: _closeHandler();
}

#pragma mark - public

+ (void)showWeChatIntimacyAlert:(id)model
{
    QX9_GCWeChatIntimacyAlertView_MY7 *alertView =  [[QX9_GCWeChatIntimacyAlertView_MY7 alloc] initWithModel:model];
    alertView.y = Screen_H;
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertView alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:YES];
    //maker.alerterId = GCAlerterId_IntimacyLevelAlert;
    MWAlerter * alert = [MWAlerter alertMaker:maker];
    WeakSelf(alert);
    [alertView setCloseHandler:^{
        StrongSelf(alert);
        [alert hide];
    }];
    
}

@end
