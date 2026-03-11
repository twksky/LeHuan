//
//  QX9_WeiChatLoveAlertView_MY7.m
//  GCMine
//
//  Created by Apple on 2023/5/10.
//

#import "QX9_GCWeiChatLoveAlertView_MY7.h"
#import "QX9_GCLovelyView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCCommonProtocolView_MY7.h"

@interface QX9_GCWeiChatLoveAlertView_MY7 ()

@property (nonatomic, strong)UIView *container;

@property (nonatomic, strong)QX9_GCLovelyView_MY7 *lovelyView;

@property (nonatomic, strong)UILabel *titleLabel;
@property (nonatomic, strong)UIView *lovelyTipView;
@property (nonatomic, strong)UILabel *lovelyTipLabel;


@property (nonatomic, strong)UILabel *tipsLabel;

@property (nonatomic, strong)UIButton *cancelBtn;
@property (nonatomic, strong)UIButton *enterBtn;

@property (nonatomic, strong)UIButton *helpBtn;

@property (nonatomic, strong)UIButton *closeBtn;

@end

@implementation QX9_GCWeiChatLoveAlertView_MY7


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
    [containerView addSubview:self.lovelyTipView];
    [self.lovelyTipView addSubview:self.lovelyTipLabel];
   // [containerView addSubview:self.tipsLabel];
    [containerView addSubview:self.cancelBtn];
    [containerView addSubview:self.enterBtn];
    [containerView addSubview:self.helpBtn];
    
    CGFloat containerW = Screen_W-35*2;
    
    [self.container mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.mas_centerX);
        make.centerY.equalTo(self.mas_centerY);
        make.width.equalTo(@(containerW));
    }];
    
    self.titleLabel.text = [self titleString:@"Lv0"];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(containerView.mas_top).offset(portrait_title_Y);
        make.left.equalTo(containerView.mas_left).offset(40);
        make.right.equalTo(containerView.mas_right).offset(-40);
    }];
    
    
    [self.lovelyTipView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(lovey_title_Y);
        make.left.equalTo(containerView.mas_left).offset(15);
        make.right.equalTo(containerView.mas_right).offset(-15);
    }];
    
    self.lovelyTipLabel.text = [self lovelyString:@"1" add:@"0.1"];
    
    [self.lovelyTipLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.lovelyTipView.mas_top).offset(10);
        make.left.equalTo(self.lovelyTipView.mas_left).offset(20);
        make.right.equalTo(self.lovelyTipView.mas_right).offset(-20);
        make.bottom.equalTo(@(-10));
    }];
    
//    self.tipsLabel.text = [self tipsString];
//
//    [self.tipsLabel mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(self.lovelyTipView.mas_bottom).offset(15);
//        make.left.equalTo(self.lovelyTipView.mas_left);
//        make.right.equalTo(self.lovelyTipView.mas_right);
//    }];
     
    self.cancelBtn.layer.cornerRadius = btnH/2.0f;
    self.enterBtn.layer.cornerRadius = btnH/2.0f;
    
    //CGFloat btnW = 120;
    
    CGFloat btnW = (containerW - 30*3)/2.0f;
    
    [self.cancelBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.lovelyTipView.mas_bottom).offset(40);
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
    
//    [self.enterBtn mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(self.tipsLabel.mas_bottom).offset(btn_lovely_Y);
//        make.left.equalTo(containerView.mas_centerX).offset(10);
//        make.width.equalTo(@(btnW));
//        make.height.equalTo(@(btnH));
//    }];
    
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
    
}


- (void)setModel:(QX9_GCWeChatModel_MY7 *)model
{
    _model = model;
    
    [self.lovelyView updateUIWithMyselfUrl:model.meAvatar otherUrl:model.otherAvatar level:model.nowLevel];
    
    self.titleLabel.text = [self titleString:@(model.needLevel).stringValue];
    
    
}

#pragma mark - datasource
- (NSString *)titleString:(NSString *)level
{
   // NSString *title = [NSString stringWithFormat:@"对方已设置认证微信，亲密度达到Lv%@等级才可以解锁",level];
    NSString *title = [NSString stringWithFormat:@"亲密度达到Lv%@等级,解锁微信特权",level];
    return title;
}

- (NSString *)lovelyString:(NSString *)coin add:(NSString *)addLove
{
//    NSString *coin = @"1";
//    NSString *addLove = @"0.1";
    
    NSString *string = [NSString stringWithFormat:@"如何增加亲密度\n送礼物或语音通话/视频通话/私聊,每消耗\n%@金币,亲密度增加%@℃",coin,addLove];
    return string;
}

- (NSString *)tipsString
{
    NSString *string = @"注:请注意谨防对方诈骗，凡是在微信上进行红包转账等交易，平台概不负责，微信解锁后，双方在微信上的交流，平台概参与，首页有防诈骗指南，请注意查看";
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




- (UIView *)lovelyTipView
{
    if(!_lovelyTipView){
        _lovelyTipView = UIView.new;
        _lovelyTipView.backgroundColor = [UIColor colorWithRed:252/255.0f green:242/255.0f blue:242/255.0f alpha:1.0f];
        _lovelyTipView.layer.cornerRadius = 16;
        _lovelyTipView.layer.borderColor = [UIColor colorWithRed:228/255.0f green:212/255.0f blue:216/255.0f alpha:1.0f].CGColor;
        _lovelyTipView.layer.borderWidth = 1.0f;
    }
    return _lovelyTipView;
}

- (UILabel *)lovelyTipLabel
{
    if(!_lovelyTipLabel){
        _lovelyTipLabel = UILabel.new;
        _lovelyTipLabel.textColor = GCColor_Main;
        _lovelyTipLabel.font = GCFont_Regular(14);
        _lovelyTipLabel.numberOfLines = 0;
        _lovelyTipLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _lovelyTipLabel;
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

- (UIButton *)enterBtn
{
    if(!_enterBtn){
        _enterBtn = UIButton.new;
        _enterBtn.backgroundColor = GCColor_Main;
        [_enterBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        
        _enterBtn.titleLabel.font = GCFont_Regular(16);
        [_enterBtn addTarget:self action:@selector(enterActions:) forControlEvents:UIControlEventTouchUpInside];
        
        [_enterBtn setTitle:@"前往提升" forState:UIControlStateNormal];
        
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
        [_cancelBtn setTitle:@"取消" forState:UIControlStateNormal];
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
    
    //if()
    
    // 您还未进行手机认证
    if(self.enterHandler) self.enterHandler(self.model.phoneAuth);
    
    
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


#pragma mark - 协议弹框

- (void)showProtocolView
{
    [self addSubview:[QX9_GCCommonProtocolView_MY7 unlockWeChatView]];
}
@end
