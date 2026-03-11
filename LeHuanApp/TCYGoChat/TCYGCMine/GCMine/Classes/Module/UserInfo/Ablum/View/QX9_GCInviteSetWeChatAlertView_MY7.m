//
//  QX9_GCInviteSetWeChatAlertView_MY7.m
//  GCMine
//
//  Created by Apple on 2023/5/10.
//

#import "QX9_GCInviteSetWeChatAlertView_MY7.h"
#import "QX9_GCLovelyView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "TCYGCApi+Mine.h"
#import <GCPublic/QX9_GCCommonProtocolView_MY7.h>


@interface QX9_GCInviteSetWeChatAlertView_MY7 ()
@property (nonatomic, strong)UIView *container;

@property (nonatomic, strong)QX9_GCLovelyView_MY7 *lovelyView;

@property (nonatomic, strong)UILabel *titleLabel;
@property (nonatomic, strong)UILabel *tipsLabel;

@property (nonatomic, strong)UIButton *enterBtn;

@property (nonatomic, strong)UIButton *helpBtn;

@property (nonatomic, strong)UIButton *closeBtn;

@end

@implementation QX9_GCInviteSetWeChatAlertView_MY7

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
    CGFloat portrait_title_Y = 60;
    
    CGFloat btnH = 44;

    CGFloat helpH = 40;
    
    [self addSubview:self.container];
    [self addSubview:self.lovelyView];
    [self addSubview:self.closeBtn];
    
    CGFloat lovelyViewH = self.lovelyView.frame.size.height;
    CGFloat lovelyViewW = self.lovelyView.frame.size.width;
    UIView *containerView = self.container;
    
    [containerView addSubview:self.titleLabel];
   // [containerView addSubview:self.tipsLabel];
    [containerView addSubview:self.enterBtn];
    [containerView addSubview:self.helpBtn];
    
    CGFloat containerOffsetX = 35;
    [self.container mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.mas_centerX);
        make.centerY.equalTo(self.mas_centerY);
        make.width.equalTo(@(Screen_W-containerOffsetX*2));
    }];
    
    self.titleLabel.text = @"对方还未设置认证微信，点击邀请Ta进行设置吧";
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(containerView.mas_top).offset(portrait_title_Y);
        make.left.equalTo(containerView.mas_left).offset(40);
        make.right.equalTo(containerView.mas_right).offset(-40);
    }];
    
    //self.tipsLabel.text = [self tipsString];
    
//    [self.tipsLabel mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(self.titleLabel.mas_bottom).offset(15);
//        make.left.equalTo(containerView.mas_left).offset(15);
//        make.right.equalTo(containerView.mas_right).offset(-15);
//    }];
    
    self.enterBtn.layer.cornerRadius = btnH/2.0f;
    
    [self.enterBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(40);
        make.left.equalTo(containerView.mas_left).offset(20);
        make.right.equalTo(containerView.mas_right).offset(-20);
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
        make.width.equalTo(@(Screen_W-containerOffsetX*2));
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


- (NSString *)tipsString
{
    NSString *string = @"注:请注意谨防对方诈骗，凡是在微信上进行红包转账等交易，平台概不负责，微信解锁后，双方在微信上的交流，平台概参与，首页有防诈骗指南，请注意查看";
    return string;
}

- (void)setModel:(QX9_GCWeChatModel_MY7 *)model
{
    _model = model;
    
    [self.lovelyView updateUIWithMyselfUrl:model.meAvatar otherUrl:model.otherAvatar level:model.nowLevel];
    
   // self.titleLabel.text = [self titleString:@(model.needLevel).stringValue];
    
    
}

#pragma mark -getter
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
        _titleLabel.font = GCFont_Bold(16);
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


- (UIButton *)enterBtn
{
    if(!_enterBtn){
        _enterBtn = UIButton.new;
        _enterBtn.backgroundColor = GCColor_Main;
        [_enterBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        
        _enterBtn.titleLabel.font = GCFont_Regular(16);
        [_enterBtn addTarget:self action:@selector(enterActions:) forControlEvents:UIControlEventTouchUpInside];
        
        [_enterBtn setTitle:@"点击邀请" forState:UIControlStateNormal];
        
    }
    return _enterBtn;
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
    [[[GCApi.new makeHudOption:MWProgressHudOptionOnlyMessage] makeCompletionHandler:^(MWResponseModel *response) {
            if(response.isSuccess){
                MWToast.showMsg(@"发送成功");
                if(self.cancelHandler) self.cancelHandler();
            }
    }]linkInviteSetAccount:self.model.targetId];
    
   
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
