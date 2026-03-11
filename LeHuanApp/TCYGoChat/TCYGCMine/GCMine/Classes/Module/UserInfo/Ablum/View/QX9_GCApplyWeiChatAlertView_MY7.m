//
//  QX9_GCApplyWeiChatAlertView_MY7.m
//  GCMine
//
//  Created by Apple on 2023/5/19.
//

#import "QX9_GCApplyWeiChatAlertView_MY7.h"

#import "QX9_GCLovelyView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCCommonProtocolView_MY7.h"
#import <GCPublic/QX9_GCLinkLabel_MY7.h>
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import "TCYGCApi+Mine.h"

@interface QX9_GCApplyWeiChatAlertView_MY7 ()
@property (nonatomic, strong)UIView *container;

@property (nonatomic, strong)QX9_GCLovelyView_MY7 *lovelyView;

@property (nonatomic, strong)UILabel *titleLabel;

@property (nonatomic, strong)UILabel *tipsLabel;
@property (nonatomic ,strong)QX9_GCLinkLabel_MY7 *linkLabel;
@property (nonatomic,strong)UIButton *protocolBtn;

@property (nonatomic, strong)UIButton *cancelBtn;
@property (nonatomic, strong)UIButton *enterBtn;

@property (nonatomic, strong)UIButton *helpBtn;
@property (nonatomic, strong)UIButton *closeBtn;

@end

@implementation QX9_GCApplyWeiChatAlertView_MY7


- (instancetype)init
{
    self = [super init];
    if(self){
        [self setupView];
    }
    return self;
}

- (void)setupView
{
    self.backgroundColor = [UIColor clearColor];
    self.frame = [UIScreen mainScreen].bounds;
    
   // CGFloat portraitH = 50;
    CGFloat portrait_title_Y = 60;
    
   // CGFloat titleH = 60;
    
    CGFloat lovey_title_Y = 10;
    
    //CGFloat loveyH = 100;
    CGFloat btn_lovely_Y = 20;
    
    CGFloat btnH = 44;
    
   // CGFloat help_btn_Y = 0;
    CGFloat helpH = 50;
   // CGFloat bottomY = 0;
    
    [self addSubview:self.container];
    [self addSubview:self.lovelyView];
    [self addSubview:self.closeBtn];
    
    CGFloat lovelyViewH = self.lovelyView.frame.size.height;
    CGFloat lovelyViewW = self.lovelyView.frame.size.width;
    
    UIView *containerView = self.container;
    
    [containerView addSubview:self.titleLabel];
    [containerView addSubview:self.tipsLabel];
    [containerView addSubview:self.protocolBtn];
    [containerView addSubview:self.linkLabel];
    
    [containerView addSubview:self.cancelBtn];
    [containerView addSubview:self.enterBtn];
    [containerView addSubview:self.helpBtn];
    
    CGFloat containerW = Screen_W-35*2;
    
    [self.container mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.mas_centerX);
        make.centerY.equalTo(self.mas_centerY);
        make.width.equalTo(@(containerW));
    }];
    
    self.titleLabel.text = [self titleString];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(containerView.mas_top).offset(portrait_title_Y);
        make.left.equalTo(containerView.mas_left).offset(40);
        make.right.equalTo(containerView.mas_right).offset(-40);
    }];
    
    self.tipsLabel.text = [self tipsString];
    
    [self.tipsLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(20);
        make.left.equalTo(containerView.mas_left).offset(20);
        make.right.equalTo(containerView.mas_right).offset(-25);
    }];
     
    // 用户协议
    
    [self.linkLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        //make.centerY.equalTo(self.protocolBtn.mas_centerY);
        make.centerX.equalTo(containerView.mas_centerX).offset(12);
        make.top.equalTo(self.tipsLabel.mas_bottom).offset(30);
        //make.left.equalTo(self.protocolBtn.mas_right).offset(10);
    }];
    [self.protocolBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.linkLabel.mas_centerY);
        make.right.equalTo(self.linkLabel.mas_left).offset(-5);
        make.height.width.equalTo(@(22));
    }];
    
    
    self.cancelBtn.layer.cornerRadius = btnH/2.0f;
    self.enterBtn.layer.cornerRadius = btnH/2.0f;
    
    //CGFloat btnW = 120;
    CGFloat btnW = (containerW - 30*3)/2.0f;
    [self.cancelBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.protocolBtn.mas_bottom).offset(25);
        make.right.equalTo(containerView.mas_centerX).offset(-15);
        make.width.equalTo(@(btnW));
        make.height.equalTo(@(btnH));
    }];
    
    [self.enterBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.cancelBtn.mas_centerY);
        make.left.equalTo(containerView.mas_centerX).offset(15);
        make.width.equalTo(@(btnW));
        make.height.equalTo(@(btnH));
    }];
    
    
    [self.helpBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.enterBtn.mas_bottom);
        make.centerX.equalTo(containerView.mas_centerX);
        make.width.equalTo(@(150));
        make.height.equalTo(@(helpH));
        make.bottom.equalTo(@(0));
    }];
    
    [self.container layoutIfNeeded];
    CGFloat height = [self.container systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
  
    [self.container mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.mas_centerX);
        make.centerY.equalTo(self.mas_centerY);
        make.width.equalTo(@(Screen_W-35*2));
        make.height.equalTo(@(height));
    }];
    
    [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(containerView.mas_bottom).offset(15);
        make.centerX.equalTo(self.mas_centerX);
        make.width.height.mas_equalTo(32);
        
    }];
    
    [self.lovelyView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(containerView.mas_top).offset(-40);
        make.centerX.equalTo(self.mas_centerX);
        make.width.mas_equalTo(lovelyViewW);
        make.height.mas_equalTo(lovelyViewH);
    }];
    
    [self setEnterBtnEnable:NO];
}


- (void)setModel:(QX9_GCWeChatModel_MY7 *)model
{
    _model = model;
    
    [self.lovelyView updateUIWithMyselfUrl:model.meAvatar otherUrl:model.otherAvatar level:model.nowLevel];
    
    //self.titleLabel.text = [self titleString:@(model.needLevel).stringValue];
    
    
}

- (void)setEnterBtnEnable:(BOOL)enable
{
    if(enable){
        self.enterBtn.userInteractionEnabled = YES;
        self.enterBtn.backgroundColor = GCColor_Main;
    }else{
        self.enterBtn.userInteractionEnabled = NO;
        self.enterBtn.backgroundColor = GCColorFromStringA(@"F53A67", 0.3);
    }
}

#pragma mark - datasource
- (NSString *)titleString
{
   // NSString *title = [NSString stringWithFormat:@"对方已设置认证微信，亲密度达到Lv%@等级才可以解锁",level];
   // NSString *title = [NSString stringWithFormat:@"亲密度达到Lv%@等级,解锁微信特权",level];
    return @"已解锁微信特权，是否立即向对方发起微信分享申请?";
}



- (NSString *)tipsString
{
    NSString *string = @"注:对方同意分享且填写的条件下，才能收到对方的微信哦～";
    return string;
}

#pragma mark - getter
- (UIView *)container
{
    if(!_container){
        _container = [[UIView alloc] init];
        _container.backgroundColor = [UIColor whiteColor];
        _container.layer.cornerRadius = 21;
    }
    return _container;
}

- (QX9_GCLovelyView_MY7 *)lovelyView
{
    if(!_lovelyView){
        _lovelyView = [[QX9_GCLovelyView_MY7 alloc] init];
    }
    return _lovelyView;
}

- (UILabel *)titleLabel
{
    if(!_titleLabel){
        _titleLabel = UILabel.new;
        _titleLabel.textColor = GCColor_Text1;
        //_titleLabel.font = GCFont_Bold(20);
        _titleLabel.font =  GCFont_Semibold(22);
       
        _titleLabel.numberOfLines = 0;
        _titleLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _titleLabel;
}



- (UILabel *)tipsLabel
{
    if(!_tipsLabel){
        _tipsLabel = UILabel.new;
        _tipsLabel.textColor = GCColor_Text3;
        _tipsLabel.font = GCFont_Regular(14);
        _tipsLabel.numberOfLines = 0;
        //_tipsLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _tipsLabel;
}

- (UIButton *)protocolBtn {
    if (!_protocolBtn) {
        _protocolBtn = [UIButton new];
        UIImage *iconNormalImage = [GCModuleService imageNamed:@"icon_unselect_gray_22"];
        UIImage *iconSelectedImage = [GCModuleService imageNamed:@"icon_select_red_22"];
        [_protocolBtn mwui_setEnlargeEdgeWithLen:10];
        [_protocolBtn addTarget:self action:@selector(protocolClicked:) forControlEvents:UIControlEventTouchUpInside];
        [_protocolBtn setImage:iconNormalImage forState:UIControlStateNormal];
        [_protocolBtn setImage:iconSelectedImage forState:UIControlStateSelected];
        
    }
    return _protocolBtn;
}

- (QX9_GCLinkLabel_MY7 *)linkLabel
{
    if(!_linkLabel){
        _linkLabel = [QX9_GCLinkLabel_MY7 shareInstanceWithFont:GCFont_Regular(12) linkFont:GCFont_Regular(12) textColor:GCColor_Text4 textLinkColor:GCColorFromString(@"#2C7AEF")];
        NSString * linkStr =  @"协议内容";
        NSString * desStr =  [NSString stringWithFormat:@"我已阅读并同意%@",linkStr];
        WeakSelf(self);
        [_linkLabel setText:desStr linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
            //协议点击
            UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getProtocalUrlWithType:GCAppProtocalTypeUserPolicy]];
           // [weakself.viewController.navigationController pushViewController:vc animated:YES];
            [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
           
        }];
    }
    return _linkLabel;
}

- (UIButton *)enterBtn
{
    if(!_enterBtn){
        _enterBtn = UIButton.new;
        _enterBtn.backgroundColor = GCColor_Main;
        [_enterBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        
        _enterBtn.titleLabel.font = GCFont_Regular(16);
        [_enterBtn addTarget:self action:@selector(enterActions:) forControlEvents:UIControlEventTouchUpInside];
        
        [_enterBtn setTitle:@"现在申请" forState:UIControlStateNormal];
        
    }
    return _enterBtn;
}


- (UIButton *)cancelBtn
{
    if(!_cancelBtn){
        _cancelBtn = UIButton.new;
        _cancelBtn.backgroundColor = GCColor_Line;
        
        [_cancelBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
        _cancelBtn.titleLabel.font = GCFont_Regular(16);
        [_cancelBtn addTarget:self action:@selector(cancelActions:) forControlEvents:UIControlEventTouchUpInside];
        [_cancelBtn setTitle:@"暂时不要" forState:UIControlStateNormal];
    }
    return _cancelBtn;
}

- (UIButton *)helpBtn
{
    if(!_helpBtn){
        _helpBtn = UIButton.new;
        _helpBtn.backgroundColor = UIColor.clearColor;
       
        [_helpBtn setTitleColor:[UIColor colorWithRed:100/255.0f green:151/255.0f blue:207/255.0f alpha:1.0f] forState:UIControlStateNormal];
        _helpBtn.titleLabel.font = GCFont_Regular(14);
        [_helpBtn addTarget:self action:@selector(helpActions:) forControlEvents:UIControlEventTouchUpInside];
        [_helpBtn setTitle:@"微信解锁提醒 >" forState:UIControlStateNormal];
    }
    return _helpBtn;
}
- (UIButton *)closeBtn
{
    if(!_closeBtn){
        _closeBtn = UIButton.new;
        [_closeBtn setBackgroundImage:[GCMineModuleService imageNamed:@"signInAlertClose"] forState:UIControlStateNormal];
        [_closeBtn addTarget:self action:@selector(closeAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _closeBtn;
}


#pragma mark -actions

- (void)enterActions:(UIButton *)button
{
    //[self.viewController.navigationController pushViewController:[GCIMModuleService  getChatViewControllerWithUser:self.userDetail.user] animated:YES];
    
    [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
            
        if(response.isSuccess){
            MWToast.showMsg(@"发送成功");
            if(self.enterHandler) self.enterHandler();
        }
        
        
    }] applyContactAccount:self.model.targetId];

    
}

- (void)cancelActions:(UIButton *)button
{
    if(self.cancelHandler) self.cancelHandler();
}

- (void)helpActions:(UIButton *)button
{
    [self showProtocolView];
}

- (void)closeAction
{
    if(self.cancelHandler) self.cancelHandler();
}


- (void)protocolClicked:(UIButton *)button
{
    button.selected = !button.selected;
    [self setEnterBtnEnable:self.protocolBtn.selected];
}

#pragma mark - 协议弹框

- (void)showProtocolView
{
    [self addSubview:[QX9_GCCommonProtocolView_MY7 unlockWeChatView]];
}

@end
