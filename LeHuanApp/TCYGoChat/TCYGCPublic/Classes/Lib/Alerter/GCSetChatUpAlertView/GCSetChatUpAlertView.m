//
//  GCSetChatUpAlertView.m
//  AFBrowser
//
//  Created by Apple on 2023/10/23.
//

#import "GCSetChatUpAlertView.h"
#import <GCPublic/GCPublic.h>
#import "UIView+Gradient.h"

@interface GCSetChatUpAlertView()


@property (nonatomic, strong)UIView *containBg;
@property (nonatomic, strong)UILabel *titleLabel;
@property (nonatomic, strong)UILabel *desLabel;
@property (nonatomic, strong)UIButton *enterBtn;


@end

@implementation GCSetChatUpAlertView

- (instancetype)init
{
    self = [super init];
    if(self){
        self.backgroundColor = [UIColor clearColor];
        self.frame = [UIScreen mainScreen].bounds;
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dissMiss)];
        [self addGestureRecognizer:tap];
        
        [self setupUI];
        
    }
    return self;
}


#pragma mark - getter



- (void)setupUI
{
    [self addSubview:self.containBg];
    CGFloat offsetX = 20;
    
    CGFloat containerW = Screen_W - offsetX*2;
    CGFloat contanerH = containerW*0.61;
    [self.containBg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.mas_centerX);
        make.centerY.equalTo(self.mas_centerY);
        make.width.equalTo(@(containerW));
        make.height.equalTo(@(contanerH));
    }];
    
    [self.containBg addSubview:self.titleLabel];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.containBg.mas_top).offset(18);
        make.centerX.equalTo(self.containBg.mas_centerX);
        make.height.equalTo(@(25));
    }];
    
    [self.containBg addSubview:self.desLabel];
    
    [self.desLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(20);
       // make.centerX.equalTo(self.containBg.mas_centerX);
        make.left.equalTo(self.containBg.mas_left).offset(35);
        make.right.equalTo(self.containBg.mas_right).offset(-35);
        
        make.height.equalTo(@(40));
    }];
    

    
    
    [self addSubview:self.enterBtn];
    CGFloat enterH = 44;
    [self.enterBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.containBg.mas_bottom).offset(-20);
        make.height.equalTo(@(enterH));
        make.left.equalTo(self.containBg.mas_left).offset(35);
        make.right.equalTo(self.containBg.mas_right).offset(-35);
    }];
    self.enterBtn.layer.cornerRadius = enterH/2.0f;
    
    
}



#pragma mark - getter

- (UIView *)containBg
{
    if(!_containBg){
        _containBg = UIView.new;
        _containBg.backgroundColor = UIColor.whiteColor;
        _containBg.layer.cornerRadius = 20;
        
        UIColor *color1 = [UIColor colorWithHexString:@"#FED7F0"];
        UIColor *color2 = [UIColor colorWithHexString:@"#FFFFFF"];
        [_containBg setupGradientViewUpDownWithColors:@[color1,color2]];
    }
    return _containBg;
}

- (UILabel *)titleLabel
{
    if(!_titleLabel){
        _titleLabel = UILabel.new;
        _titleLabel.font = GCFont_Bold(24);
        _titleLabel.textColor = [UIColor colorWithHexString:@"#FF5FAA"];
        _titleLabel.textAlignment = NSTextAlignmentCenter;
        _titleLabel.text = @"一键打招呼";
    }
    return _titleLabel;
}

- (UILabel *)desLabel
{
    if(!_desLabel){
        _desLabel = UILabel.new;
        _desLabel.font = GCFont(14);
        _desLabel.numberOfLines = 2;
        _desLabel.textColor = [UIColor colorWithHexString:@"#424242"];
        _desLabel.textAlignment = NSTextAlignmentCenter;
        _desLabel.text = @"您还未设置快捷语，请前往用语 设置您的消息模板~";
    }
    return _desLabel;
}

- (UIButton *)enterBtn
{
    if(!_enterBtn){
        _enterBtn = UIButton.new;
        UIColor *color1 = [UIColor colorWithHexString:@"#F4428B"];
        UIColor *color2 = [UIColor colorWithHexString:@"#F14077"];
        [_enterBtn setupGradientViewLeftRightWithColors:@[color1,color2]];
        _enterBtn.titleLabel.font = GCFont_Bold(18);
        [_enterBtn setTitle:@"前往设置" forState:UIControlStateNormal];
        [_enterBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [_enterBtn addTarget:self action:@selector(enterActions) forControlEvents:UIControlEventTouchUpInside];
    }
    return _enterBtn;
}



#pragma mark - actions

- (void)dissMiss
{
    if(self.dismissHandler){
        self.dismissHandler();
    }
}

- (void)enterActions
{
    if(self.dismissHandler){
        self.dismissHandler();
    }
    UIViewController *vc = [GCMineModuleService getAccostViewController];
    [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
}

#pragma mark - AlertView

+ (void)showAlertView
{
    GCSetChatUpAlertView * alertV = [[GCSetChatUpAlertView alloc] init];
    
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:NO];
    maker.superView = GoChat.window;
    
    MWAlerter *alert = [MWAlerter alertMaker:maker];
    // 关闭
    WeakSelf(alert);
    [alertV setDismissHandler:^{
        StrongSelf(alert);
        [alert hide];
    }];
    
}

@end
