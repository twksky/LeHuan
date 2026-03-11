//
//  QX9_WeiChatCopyAlertView_MY7.m
//  GCMine
//
//  Created by Apple on 2023/5/10.
//

#import "QX9_GCWeiChatCopyAlertView_MY7.h"
#import "QX9_GCLovelyView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCWeiChatCopyAlertView_MY7 ()
@property (nonatomic, strong)UIView *container;
@property (nonatomic, strong)QX9_GCLovelyView_MY7 *lovelyView;
@property (nonatomic, strong)UILabel *titleLabel;

@property (nonatomic, strong)UIButton *cancelBtn;
@property (nonatomic, strong)UIButton *enterBtn;
@property (nonatomic, strong)UIButton *closeBtn;
@property (nonatomic ,strong)NSString *account;

@end

@implementation QX9_GCWeiChatCopyAlertView_MY7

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
    [self addSubview:self.container];
    [self addSubview:self.lovelyView];
    [self addSubview:self.closeBtn];
    
    CGFloat lovelyViewH = self.lovelyView.frame.size.height;
    CGFloat lovelyViewW = self.lovelyView.frame.size.width;
    
    UIView *containerView = self.container;
    [containerView addSubview:self.titleLabel];
    [containerView addSubview:self.cancelBtn];
    [containerView addSubview:self.enterBtn];
    
    [self.container mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.mas_centerX);
        make.centerY.equalTo(self.mas_centerY);
        make.width.equalTo(@(Screen_W-35*2));
       
    }];
   // self.titleLabel.text = @"微信号:18018737843";
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(containerView.mas_top).offset(portrait_title_Y);
        make.left.equalTo(containerView.mas_left).offset(20);
        make.right.equalTo(containerView.mas_right).offset(-20);
        make.height.equalTo(@(60));
    }];
    
    CGFloat btnH = 44;
    
    self.cancelBtn.layer.cornerRadius = btnH/2.0f;
    self.enterBtn.layer.cornerRadius = btnH/2.0f;
    CGFloat btnW = 98;
    [self.cancelBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(30);
        make.right.equalTo(containerView.mas_centerX).offset(-10);
        make.width.equalTo(@(btnW));
        make.height.equalTo(@(btnH));
        make.bottom.equalTo(@(-20));
    }];
    
    [self.enterBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.cancelBtn.mas_centerY);
        make.left.equalTo(containerView.mas_centerX).offset(10);
        make.width.equalTo(@(btnW));
        make.height.equalTo(@(btnH));
       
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
    _account = model.account;
    self.titleLabel.text = [NSString stringWithFormat:@"微信号:%@",model.account ?:@""];
    [self.lovelyView updateUIWithMyselfUrl:model.meAvatar otherUrl:model.otherAvatar level:model.nowLevel];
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
        _titleLabel.font = GCFont_Bold(16);
        _titleLabel.numberOfLines = 0;
        _titleLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _titleLabel;
}

- (UIButton *)enterBtn
{
    if(!_enterBtn){
        _enterBtn = UIButton.new;
        _enterBtn.backgroundColor = GCColor_Main;
        [_enterBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _enterBtn.titleLabel.font = GCFont_Regular(16);
        [_enterBtn addTarget:self action:@selector(enterActions:) forControlEvents:UIControlEventTouchUpInside];
        [_enterBtn setTitle:@"复制微信号" forState:UIControlStateNormal];
        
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

- (UIButton *)closeBtn
{
    if(!_closeBtn){
        _closeBtn = UIButton.new;
        [_closeBtn setBackgroundImage:[GCMineModuleService imageNamed:@"signInAlertClose"] forState:UIControlStateNormal];
        [_closeBtn addTarget:self action:@selector(closeAction) forControlEvents:UIControlEventTouchUpInside];

    }
    return _closeBtn;
}

#pragma mark - actions

- (void)enterActions:(UIButton *)button
{
    UIPasteboard.generalPasteboard.string = _account ?:@"";
    MWToast.showMsg(@"已复制到剪贴板");
    if(self.cancelHandler) self.cancelHandler();
}

- (void)cancelActions:(UIButton *)button
{
    if(self.cancelHandler) self.cancelHandler();
}

- (void)closeAction
{
    if(self.cancelHandler) self.cancelHandler();
}

@end
