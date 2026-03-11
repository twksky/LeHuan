//
//  QX9_GCAngelAlertView_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/5/10.
//

#import "QX9_GCAngelAlertView_MY7.h"
#import "QX9_GCAngelDoubleCircleView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "AttributedStringCommon.h"
#import "QX9_GCCommonProtocolView_MY7.h"
#import "MWCache+MemoryAndDisk.h"
#import "UIView+Gradient.h"

@interface QX9_GCAngelAlertView_MY7 ()

@property (nonatomic,assign)GCAngleAlertViewType type;
//@property (nonatomic, strong)UIView *container;
@property (nonatomic, strong)UIImageView *container;
@property (nonatomic, strong)QX9_GCAngelDoubleCircleView_MY7 *circleView;
@property (nonatomic, strong)UIButton *helpBtn;
@property (nonatomic, strong)UILabel *nameLabel;
@property (nonatomic, strong)UILabel *coinLabel;
@property (nonatomic, strong)UIButton *enterBtn;
@property (nonatomic, strong)UIButton *cancelBtn;
@property (nonatomic, strong)UIButton *closeBtn;
@property (strong,nonatomic)UIVisualEffectView *visualEffectView;

@property (nonatomic, strong)GCUserDetailModel *detailModel;

@property (nonatomic, assign)BOOL mySelfAngel; // 自己是否是当前用户的守护天使

@property (nonatomic, assign)BOOL isInMySelf; // 是否是在自己的主页

@property (nonatomic, assign)BOOL hasGuardian; // 是否有守护
//mine_help

@property (nonatomic, assign)int64_t myCoin; // 自己有效的礼物金币消耗

@end


@implementation QX9_GCAngelAlertView_MY7

- (instancetype)initWithType:(GCAngleAlertViewType)type
{
    self = [super init];
    if(self){
        _type = type;
        self.backgroundColor = [UIColor clearColor];
        self.frame = [UIScreen mainScreen].bounds;
       // [self setupView];
    }
    return self;
}


- (void)setupView
{
   
    _mySelfAngel = self.detailModel.angel.user.userId == MWCache.user.userId;
    _isInMySelf = self.detailModel.user.userId == MWCache.user.userId;
    _hasGuardian =  (_type == GCAngleAlertViewType_Guardian);
    
    CGFloat topY = 13;
    
    CGFloat nameLabelH = _hasGuardian ? 20: 0;
    CGFloat name_coin_y = _hasGuardian ? 30: 10;
    
    CGFloat coin_btn_Y = 30;
    CGFloat btnH = 44;
    
    [self addSubview:self.container];
    [self.container addSubview:self.circleView];
    [self addSubview:self.closeBtn];
    
    UIView *containerView = self.container;
    [containerView addSubview:self.helpBtn];
    [containerView addSubview:self.nameLabel];
    [containerView addSubview:self.coinLabel];
    [containerView addSubview:self.enterBtn];
    [containerView addSubview:self.cancelBtn];
    
    CGFloat offsetX = 40;
    
    [self.container mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.mas_centerX);
        make.centerY.equalTo(self.mas_centerY);
        make.width.equalTo(@(Screen_W-offsetX*2));
    }];
    
    
    [self.helpBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(containerView.mas_top).offset(10);
        make.right.equalTo(containerView.mas_right).offset(-10);
       
    }];
    
    
    CGFloat circleViewW = self.circleView.size.width;
    CGFloat circleViewH = self.circleView.size.height;
    
    [self.circleView mas_makeConstraints:^(MASConstraintMaker *make) {
        //make.top.equalTo(containerView.mas_top).offset(-50);
        make.top.equalTo(containerView.mas_top).offset(10);
        make.centerX.equalTo(self.mas_centerX);
        make.width.mas_equalTo(circleViewW);
        make.height.mas_equalTo(circleViewH);
    }];
    
//    self.nameLabel.text = self.detailModel.angel.user.nickname ?: @"";
    self.nameLabel.text = @"";
    
    if(_mySelfAngel){
        self.nameLabel.text = @"";
        nameLabelH = 0;
        name_coin_y = 10;
    }
    
    [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.circleView.mas_bottom).offset(topY);
       // make.centerX.equalTo(containerView.mas_centerX);
        make.left.equalTo(containerView.mas_left);
        make.right.equalTo(containerView.mas_right);
        make.height.equalTo(@(nameLabelH));
    }];
    
   // self.coinLabel.attributedText = [self coinAs:0];
    [self setUpCoinAttribute];
    
    [self.coinLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.nameLabel.mas_bottom).offset(name_coin_y);
        make.left.equalTo(containerView.mas_left).offset(30);
        make.right.equalTo(containerView.mas_right).offset(-30);
    }];
    
    self.enterBtn.layer.cornerRadius = btnH/2.0f;
    NSString *enterTitle = [self enterBtnTitle];
    
    [self.enterBtn setTitle:enterTitle forState:UIControlStateNormal];
    NSString *cancelTitle = [self cancelTitle];
    
    if(cancelTitle.length >0){
        [self.enterBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.coinLabel.mas_bottom).offset(coin_btn_Y);
            make.left.equalTo(containerView.mas_left).offset(20);
            make.right.equalTo(containerView.mas_right).offset(-20);
            make.height.equalTo(@(btnH));
        }];
        
       
        [self.cancelBtn setTitle:cancelTitle forState:UIControlStateNormal];
        
        [self.cancelBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.enterBtn.mas_bottom);
            make.left.equalTo(containerView.mas_left).offset(20);
            make.right.equalTo(containerView.mas_right).offset(-20);
            make.height.equalTo(@(60));
            make.bottom.equalTo(@(0));
        }];
        self.cancelBtn.hidden = NO;
    }else{
        [self.enterBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.coinLabel.mas_bottom).offset(coin_btn_Y);
            make.left.equalTo(containerView.mas_left).offset(20);
            make.right.equalTo(containerView.mas_right).offset(-20);
            make.height.equalTo(@(btnH));
            make.bottom.equalTo(@(-20));
        }];
        self.cancelBtn.hidden = YES;
    }
    
    
    
    
    [self.container layoutIfNeeded];
    CGFloat height = [self.container systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
  
    [self.container mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.mas_centerX);
        make.centerY.equalTo(self.mas_centerY);
        make.width.equalTo(@(Screen_W-offsetX*2));
        make.height.equalTo(@(height));
    }];
    
    [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(containerView.mas_bottom).offset(15);
        make.centerX.equalTo(self.mas_centerX);
        make.width.height.mas_equalTo(32);
        
    }];
    self.closeBtn.hidden = !self.cancelBtn.hidden;
    
    
    
}

- (NSMutableAttributedString *)coinAs:(int64_t)coin
{
    
    NSMutableAttributedString *as = [AttributedStringCommon textAttributedString:@"累计赠送礼物价值达" font:GCFont_Regular(18) textColor:GCColor_Text1 scale:NO];
    
    NSMutableAttributedString *as1 = [AttributedStringCommon textAttributedString:[NSString stringWithFormat:@"%@金币",@(coin)] font:GCFont_Regular(18) textColor:UIColor.redColor scale:NO];
    
    NSMutableAttributedString *as2 = [AttributedStringCommon textAttributedString:[NSString stringWithFormat:@"以上,取代%@成为守护天使",[self getTaString:self.detailModel.angel.user.gender]] font:GCFont_Regular(18) textColor:GCColor_Text1 scale:NO];
    [as appendAttributedString:as1];
    [as appendAttributedString:as2];
    
   // [AttributedStringCommon qh_attributeTextAligment:as aligment:NSTextAlignmentCenter];
    //男用户没有守护，女用户点击进行守护
    if(MWCache.user.isFemale && !_mySelfAngel){
        as = [AttributedStringCommon textAttributedString:@"赠送礼物就能成为他的守护天使" font:GCFont_Regular(18) textColor:GCColor_Text1 scale:NO];
        self.helpBtn.hidden = YES;
    }else{
        self.helpBtn.hidden = NO;
    }
    
    return as;
}

- (void)setUpCoinAttribute
{
    if(_isInMySelf){
        
        // 如果是自己的主页
        if(_hasGuardian){
            
            NSMutableAttributedString *as = [AttributedStringCommon textAttributedString:self.detailModel.angel.user.nickname ?:@"" font:GCFont_Regular(18) textColor:UIColor.redColor scale:NO];
            
            NSMutableAttributedString *as1 = [AttributedStringCommon textAttributedString:@"已送您" font:GCFont_Regular(18) textColor:GCColor_Text1 scale:NO];
            
            NSMutableAttributedString *as2 = [AttributedStringCommon textAttributedString:[NSString stringWithFormat:@"%@",@(self.detailModel.angel.gold)] font:GCFont_Regular(18) textColor:UIColor.redColor scale:NO];

            
            NSMutableAttributedString *as3 = [AttributedStringCommon textAttributedString:@"金币的礼物，成为了您的新守护天使，快去表扬TA~" font:GCFont_Regular(18) textColor:GCColor_Text1 scale:NO];
            [as appendAttributedString:as1];
            [as appendAttributedString:as2];
            [as appendAttributedString:as3];
            //男用户已有守护，点击自己主页的守护，弹窗内容需去掉0金币的
            if(!MWCache.user.isFemale && (self.detailModel.user.userId == MWCache.user.userId) && self.detailModel.angel.have) {
                NSMutableAttributedString *as = [AttributedStringCommon textAttributedString:self.detailModel.angel.user.nickname ?:@"" font:GCFont_Regular(18) textColor:UIColor.redColor scale:NO];
                
                NSMutableAttributedString *as1 = [AttributedStringCommon textAttributedString:@"已送您" font:GCFont_Regular(18) textColor:GCColor_Text1 scale:NO];

                NSMutableAttributedString *as3 = [AttributedStringCommon textAttributedString:@"礼物，成为了您的新守护天使，快去表扬TA~" font:GCFont_Regular(18) textColor:GCColor_Text1 scale:NO];
                [as appendAttributedString:as1];
                [as appendAttributedString:as3];
                self.coinLabel.attributedText = as;
                return;
            }
            
            self.coinLabel.attributedText = as;
            return;
        }
        
        self.coinLabel.attributedText = [AttributedStringCommon textAttributedString:@"您没有守护天使哦，主动一点邀请TA成为您的守护天使吧~" font:GCFont_Regular(16) textColor:[UIColor colorWithHexString:@"#C02E2E"] scale:NO];
        return;
    }
    
    if(_mySelfAngel){
        self.coinLabel.attributedText = [AttributedStringCommon textAttributedString:@"恭喜您已成为TA的守护天使，爱就要用行动表白~" font:GCFont_Regular(16) textColor:[UIColor colorWithHexString:@"#C02E2E"] scale:NO];
        if(MWCache.user.isFemale){
            self.helpBtn.hidden = YES;
        }else{
            self.helpBtn.hidden = NO;
        }
        return;
    }

    int64_t coin = _hasGuardian ? (self.detailModel.angel.gold - _myCoin) : self.detailModel.angel.need;
    self.coinLabel.attributedText = [self coinAs:coin];
}


- (NSString *)enterBtnTitle
{
    if(_isInMySelf){
        return @"确定";
    }
    
    // 我自己是守护天使
    if(_mySelfAngel) return @"确定";
    
    if(_hasGuardian){
        return [NSString stringWithFormat:@"我要取代%@",[self getTaString:_detailModel.angel.user.gender]];
    }else{
        return [NSString stringWithFormat:@"守护%@",[self getTaString:_detailModel.user.gender]];
    }
    
}

- (NSString *)cancelTitle
{
    if(_isInMySelf){
        return @"";
    }
    
    // 我自己是守护天使
    if(_mySelfAngel) return @"";
    
    return  _hasGuardian ? @"对方太强,选择放弃" : @"默默离开";
}

- (void)updateView:(GCUserDetailModel *)userDetail coin:(int64_t)coin
{
    _detailModel = userDetail;
    _myCoin = coin;
    
    [self.circleView updateViewWith:userDetail.angel.have guardianUrl:userDetail.angel.user.avatar userImgUrl:userDetail.user.avatar];
    
    [self setupView];
    
    if(MWCache.user.userId != userDetail.user.userId){
        if(userDetail.angel.have){
            [self.circleView hiddenGuiderUser:!userDetail.privacy.hideGuardUser];
        }else{
            [self.circleView hiddenGuiderUser:YES];
        }
    }else{
        [self.circleView hiddenGuiderUser:YES];
    }
    
    if(userDetail.angel.have){
        if (userDetail.angel.blur) {
            //        毛玻璃
            [self.circleView hiddenGuiderUser:NO];
            self.nameLabel.text = @"神秘守护者";
        }else{
            [self.circleView hiddenGuiderUser:YES];
            self.nameLabel.text = self.detailModel.angel.user.nickname ?: @"";
        }
    }
    
}

#pragma mark - getter
//- (UIView *)container
//{
//    if(!_container){
//        _container = [[UIView alloc] init];
//        _container.backgroundColor = [UIColor whiteColor];
//        _container.layer.cornerRadius = 21;
//    }
//    return _container;
//}
- (UIImageView *)container
{
    if(!_container){
        _container = [[UIImageView alloc] init];
        //_container.backgroundColor = [UIColor whiteColor];
        _container.layer.cornerRadius = 21;
        _container.clipsToBounds = YES;
        _container.userInteractionEnabled = YES;
        _container.backgroundColor = [UIColor whiteColor];
        
       // _container.image = [GCModuleService imageNamed:@"guard_toast_bg"];
       // _container.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _container;
}

- (QX9_GCAngelDoubleCircleView_MY7 *)circleView
{
    if(!_circleView){
        _circleView = [[QX9_GCAngelDoubleCircleView_MY7 alloc] init];
    }
    return _circleView;
}

- (UIButton *)helpBtn
{
    if(!_helpBtn){
        _helpBtn = UIButton.new;
        [_helpBtn setImage:[GCMineModuleService imageNamed:@"knapsack_help"] forState:UIControlStateNormal];
        [_helpBtn addTarget:self action:@selector(helpAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _helpBtn;
}

- (UILabel *)nameLabel
{
    if(!_nameLabel){
        _nameLabel = UILabel.new;
        _nameLabel.textColor = GCColor_Text1;
        _nameLabel.font = GCFont_Regular(18);
        
        _nameLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _nameLabel;
}

- (UILabel *)coinLabel
{
    if(!_coinLabel){
        _coinLabel = UILabel.new;
        _coinLabel.numberOfLines = 0;
        
        //_coinLabel.textColor = GCColor_Text1;
        //_coinLabel.font = GCFont_Bold(16);
        //_coinLabel.numberOfLines = 0;
       // _coinLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _coinLabel;
}

- (UIButton *)enterBtn
{
    if(!_enterBtn){
        _enterBtn = UIButton.new;
       // _enterBtn.backgroundColor = GCColor_Main;
        [_enterBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        UIColor *color1 = GCColor_Main;
        UIColor *color2 = GCColor_Main;
        [_enterBtn setupGradientViewUpDownWithColors:@[color1,color2]];
        
        
        _enterBtn.titleLabel.font = GCFont_Regular(16);
        [_enterBtn addTarget:self action:@selector(enterActions:) forControlEvents:UIControlEventTouchUpInside];
        
        //[_enterBtn setTitle:@"点击邀请" forState:UIControlStateNormal];
        
    }
    return _enterBtn;
}

- (UIButton *)cancelBtn
{
    if(!_cancelBtn){
        _cancelBtn = UIButton.new;
        _cancelBtn.backgroundColor = UIColor.clearColor;
        [_cancelBtn setTitleColor:GCColor_Text3 forState:UIControlStateNormal];
        
        _cancelBtn.titleLabel.font = GCFont_Regular(14);
        [_cancelBtn addTarget:self action:@selector(cancelActions:) forControlEvents:UIControlEventTouchUpInside];
        
        //[_enterBtn setTitle:@"点击邀请" forState:UIControlStateNormal];
        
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
    if(_isInMySelf){
        
        if(!_hasGuardian){
            if(self.cancelHandler) self.cancelHandler();
        }else{
            if(self.enterHandler) self.enterHandler(self.detailModel.angel.user.userId);
        }
        
        return;
    }
   
    if(self.enterHandler) self.enterHandler(self.detailModel.user.userId);
}

- (void)cancelActions:(UIButton *)button
{
    if(self.cancelHandler) self.cancelHandler();
}

- (void)closeAction
{
    if(self.cancelHandler) self.cancelHandler();
}

- (void)helpAction
{
    NSString *msg = @"1.什么是守护天使?\n  守护天使是一种特殊的关系称号，代表着你们之间的亲密关系胜于其他人。每个用户只有一个守护天使喔！\n\n2.如何成为对方守护天使?\n  赠送相应礼物即可成为对方的守护天使。\n\n3.如何维持守护天使？\n   由于会存在其他人想要成为对方的守护天使的情况，如果不想失去守护天使的头衔，可以每天通过赠送礼物从而维持守护天使，另外守护天使有一定门槛，如果长时间无礼物互动，守护天使的头衔将会消失。\n\n4.如何取代别人成为对方的守护天使?\n   点击对方的守护天使头衔，通过送对应礼物进行抢夺守护天使头衔。\n\n5.守护天使是什么规则？\n   实时动态轮询过往7日累计赠送礼物价值大于等于520金币用户，在其中选出累计赠送礼物价值最高者成为守护天使.\n   若实时无用户累计赠送礼物价值大于等于520金币，则无拥有守护天使。";
    
    QX9_GCCommonProtocolView_MY7 *view =  [[QX9_GCCommonProtocolView_MY7 alloc] initWithTitle:@"守护天使说明" msg:msg];
    [self addSubview:view];
}


- (NSString *)getTaString:(NSInteger)gender
{
    if(gender == GCGenderTypeMale){
        return @"他";
    }else{
        return @"她";
    }
}

@end
