//
//  QX9_GCDailySignAlertView_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/10/31.
//

#import "QX9_GCDailySignAlertView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "AttributedStringCommon.h"
#import "QX9_GCSignInTaskListModel_MY7.h"
#import <GCPublic/QX9_GCStrokeLabel_MY7.h>
#import "UIButton+Extension.h"
#import "UIView+Gradient.h"

#define kDailyBtnIndex  99999

@interface QX9_GCDailySignAlertView_MY7 ()

@property (nonatomic, strong)UIImageView *shineImgView;
@property (nonatomic, strong)UIImageView *topImgView;
@property (nonatomic, strong)UIImageView *containerBg;
@property (nonatomic, strong)UIImageView *closeImgView;
@property (nonatomic ,weak)UILabel *continuousLab;

@property (nonatomic, strong)QX9_GCSignInTaskListModel_MY7 *dataModel;
@property (nonatomic, copy)SignInActionHandler actionHandler;
@property (nonatomic, copy)SignInResultHandler resultHandler;
@property (nonatomic, weak)UIButton *signInBtn;




@end

@implementation QX9_GCDailySignAlertView_MY7



- (instancetype)initWithTitle:(NSString *)title
                     withData:(QX9_GCSignInTaskListModel_MY7 *)dataModel
                      handler:(SignInActionHandler)actionHandler{
    
    self = [super init];
    
    if(self){
        _dataModel = dataModel;
        _actionHandler = actionHandler;
        self.backgroundColor = [UIColor colorWithWhite:0 alpha:0.3];
        self.frame = [UIScreen mainScreen].bounds;
        [self setupView];
    }
    return self;
    
}

- (void)setupView
{
    [self addSubview:self.shineImgView];
    CGFloat shineH = Screen_W * 1.03;
    [self.shineImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.mas_centerY);
        make.centerX.equalTo(self.mas_centerX);
        make.width.equalTo(@(Screen_W));
        make.height.equalTo(@(shineH));
    }];
    
    CGFloat offsetX = 32;
    
    CGFloat commonWidth = Screen_W -offsetX*2;
    CGFloat topBgH = commonWidth * 0.39;
    
    CGFloat topBgY = topBgH * 0.22;
    [self addSubview:self.topImgView];
    self.topImgView.frame = CGRectMake(0, 0, commonWidth, topBgH);
    [self.topImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.shineImgView.mas_top).offset(-topBgY);
        make.centerX.equalTo(self.mas_centerX);
        make.width.equalTo(@(commonWidth));
        make.height.equalTo(@(topBgH));
    }];
    
    [self configTopView];
    
    [self addSubview:self.containerBg];
    
    CGFloat containerH = commonWidth * 1.06;
    
    self.containerBg.frame = CGRectMake(0, 0, commonWidth, containerH);
    [self.containerBg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.topImgView.mas_bottom).offset(8);
        make.centerX.equalTo(self.mas_centerX);
        make.width.equalTo(@(commonWidth));
      //  make.bottom.equalTo(self.shineImgView.mas_bottom);
        make.height.equalTo(@(containerH));
    }];
    
    [self configContainerView];
    
    [self addSubview:self.closeImgView];
    [self.closeImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.containerBg.mas_bottom).offset(25);
        make.centerX.equalTo(self.mas_centerX);
        make.width.height.equalTo(@(28));
    }];
}


- (void)configTopView
{
    UIImageView *imgTagView = UIImageView.new;
    imgTagView.image = [GCMineModuleService imageNamed:@"daily_sign_tag"];
    [self.topImgView addSubview:imgTagView];
    
    CGFloat offsetX = 28;
    CGFloat topOffseY = self.topImgView.frame.size.height * 0.37;
    
    
    CGFloat imgTagH = 28;
    CGFloat imgTagW =imgTagH*4.89;
    [imgTagView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.topImgView.mas_top).offset(topOffseY);
        make.left.equalTo(self.topImgView.mas_left).offset(offsetX);
        make.height.equalTo(@(imgTagH));
        make.width.equalTo(@(imgTagW));
    }];
    
    
    CGFloat bottomOffsetY = self.topImgView.frame.size.height * 0.2;
    // 连续签到
    UILabel *bottomLab = UILabel.new;
    [self.topImgView addSubview:bottomLab];
    
    [bottomLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.topImgView.mas_bottom).offset(-bottomOffsetY);
        make.left.equalTo(imgTagView.mas_left);
        make.height.equalTo(@(20));
    }];
    
    self.continuousLab = bottomLab;
    
    [self updatecontinuousDays:self.dataModel.days];
    
}

- (void)updatecontinuousDays:(int32_t)days
{
    NSMutableAttributedString *as = [AttributedStringCommon textAttributedString:@"已连续签到" font:GCFont(12) textColor:UIColor.whiteColor scale:NO];
    
    NSMutableAttributedString *as1 = [AttributedStringCommon textAttributedString:@(days).stringValue font:GCFont_Bold(15) textColor:UIColor.whiteColor scale:NO];
    
    NSMutableAttributedString *as2 = [AttributedStringCommon textAttributedString:@"天" font:GCFont(12) textColor:UIColor.whiteColor scale:NO];
    [as appendAttributedString:as1];
    [as appendAttributedString:as2];
    self.continuousLab.attributedText = as;
}



- (void)configContainerView
{
    CGFloat bgVW = self.containerBg.frame.size.width;
    
    //签到天数 按钮
    NSInteger numOfLine = 4; //一行多少个
    CGFloat leftSpace = 10;
    CGFloat betweenXSpace = 8;
    CGFloat btnW = (bgVW - betweenXSpace*(numOfLine - 1) - 2*leftSpace)/numOfLine;
    CGFloat btnH = btnW*84.0/57;
    CGFloat betweenYSpace = 8;
    
    NSArray * dataArr = self.dataModel.rewards;
    
    for (int i = 0 ;i < dataArr.count; i ++) {
        //行
        int rowNum = i/numOfLine;
        //列
        int lineNum = i%numOfLine;
        
        UIButton * itemBtn = [UIButton new];
        itemBtn.layer.cornerRadius = 8;
        itemBtn.clipsToBounds = YES;
        [itemBtn addTarget:self action:@selector(daysActions:) forControlEvents:UIControlEventTouchUpInside];
        [self.containerBg addSubview:itemBtn];
        itemBtn.backgroundColor = [UIColor whiteColor];
        
        CGFloat topOffsetY = (btnH + betweenYSpace) * rowNum + 25;
        
        [itemBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.top.equalTo(self.containerBg.mas_top).offset(topOffsetY);
            //x
            make.left.offset((btnW + betweenXSpace)*lineNum + leftSpace);
            make.height.mas_equalTo(btnH);
            if (i == 6) {
                //最后一个 两倍大
                make.width.mas_equalTo(btnW*2+betweenXSpace);
            } else {
                make.width.mas_equalTo(btnW);
            }
        }];
        
        //按钮视图
        GCSignInTaskItem * item = dataArr[i];
        itemBtn.tag = item.rewardId + kDailyBtnIndex;
        [self addSignInBtn:itemBtn data:item complete:(i >= self.dataModel.days)?NO:YES isCurr:self.dataModel.today?NO:(i == self.dataModel.days)];
        WeakSelf(self);
        [itemBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
            [weakself daysActions:item];
        }];
    }
    
    // 签到按钮
    UIButton * signInBtn = [UIButton new];
    signInBtn.titleLabel.font = GCFont_Regular(16);
    [signInBtn setTitle:@"签到" forState:UIControlStateNormal];
    [signInBtn setTitle:@"已签到" forState:UIControlStateDisabled];
    signInBtn.layer.cornerRadius = 25;
    signInBtn.clipsToBounds = YES;
    [signInBtn setTitleColor:[UIColor colorWithWhite:1 alpha:0.5] forState:UIControlStateDisabled];
    [signInBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    signInBtn.enabled = !self.dataModel.today;
    WeakSelf(self);
    [signInBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        StrongSelf(self);
        //签到按钮点击
       GCSignInTaskItem * item = nil;
       if (self.dataModel.rewards.count > self.dataModel.days) {
           item = self.dataModel.rewards[self.dataModel.days];
       }
       //!signInAction?:signInAction(item,signInBtn,signInResultBlkPrivate);
        
        !self.actionHandler ?: self.actionHandler(item,self.signInBtn,self.resultHandler);
    }];
    
    [self.containerBg addSubview:signInBtn];
    [signInBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(22);
        make.right.offset(-22);
        make.height.mas_equalTo(50);
        make.bottom.offset(-26);
    }];
    self.signInBtn = signInBtn;
    
    [self updateSignInBtnStatus];

    [self configResultHandler];
}


- (void)configResultHandler
{
    WeakSelf(self);
    self.resultHandler = ^(BOOL success, GCSignInTaskItem * _Nonnull item) {
        
        if (success) {
            weakself.signInBtn.enabled = NO;
            [weakself updateSignInBtnStatus];
            
            weakself.dataModel.days = weakself.dataModel.days + 1;
            weakself.dataModel.today = YES;
            //刷新显示
            [weakself updatecontinuousDays:weakself.dataModel.days];
           
            [weakself.containerBg layoutIfNeeded];

            NSInteger currTag = item.rewardId + kDailyBtnIndex;
            UIButton * itemBtn =  [weakself viewWithTag:currTag];
            if (itemBtn) {
                [itemBtn.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
                [weakself addSignInBtn:itemBtn data:item complete:YES isCurr:NO];
            }
        }
        
    };
}


- (void)updateSignInBtnStatus
{
    if(self.signInBtn.enabled){
        UIColor *color1 = [UIColor colorWithHexString:@"#FE7453"];
        UIColor *color2 = [UIColor colorWithHexString:@"#FF4868"];
        [self.signInBtn setupGradientViewLeftRightWithColors:@[color1,color2]];
    }else{
        UIColor *color1 = [UIColor colorWithHexString:@"#FE7453" alpha:0.5];
        UIColor *color2 = [UIColor colorWithHexString:@"#FF4868" alpha:0.5];
        [self.signInBtn setupGradientViewLeftRightWithColors:@[color1,color2]];
    }
}


- (void)setTopDayLabelStatus:(UILabel *)dayLb complete:(BOOL)complete
{
    if(complete){
        UIColor *color1 = [UIColor colorWithHexString:@"#FE7453" alpha:0.5];
        UIColor *color2 = [UIColor colorWithHexString:@"#FF4868" alpha:0.5];
        [dayLb setupGradientViewLeftRightWithColors:@[color1,color2]];
    }else{
        UIColor *color1 = [UIColor colorWithHexString:@"#FE7453"];
        UIColor *color2 = [UIColor colorWithHexString:@"#FF4868"];
        [dayLb setupGradientViewLeftRightWithColors:@[color1,color2]];
    }
}

/// 签到按钮的不同状态
/// @param btn 按钮
/// @param data 数据
/// @param complete 是否完成
/// @param isCurr 当前天的项
- (void)addSignInBtn:(UIButton *)btn data:(GCSignInTaskItem *)data complete:(BOOL)complete isCurr:(BOOL)isCurr {

    //天数
    
    UILabel * dayLab = [UILabel new];
    dayLab.textColor = UIColor.whiteColor;
    dayLab.font = GCFont_Regular(12);
    dayLab.textAlignment = NSTextAlignmentCenter;
    
    [btn addSubview:dayLab];
    [dayLab mas_makeConstraints:^(MASConstraintMaker *make) {
       // make.centerX.offset(0);
        make.left.equalTo(btn.mas_left);
        make.right.equalTo(btn.mas_right);
        make.top.offset(0);
    }];
    dayLab.layer.masksToBounds = YES;
    
    dayLab.text =  [NSString stringWithFormat:@"第%d天",data.day];
   

    UIImageView * iconV = [UIImageView new];
    [btn addSubview:iconV];
    [iconV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.centerY.offset(5);
        make.width.height.mas_equalTo(34);
    }];
    [iconV sd_setImageWithURL:[NSURL URLWithString:data.pic] placeholderImage:PlaceholderImage_Default];
    
    //数量
    QX9_GCStrokeLabel_MY7 * numLab = [QX9_GCStrokeLabel_MY7 new];
    numLab.textColor = GCColor_Red;
    numLab.font = GCFont_Bold(12);
    numLab.strokeWidth = 1.5;
    numLab.strokeColor = [UIColor colorWithHexString:@"FFFFFF"];
    [btn addSubview:numLab];
    [numLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(iconV.mas_bottom).offset(2);
        make.left.equalTo(iconV.mas_centerX).offset(0);
    }];

    numLab.text =  [NSString stringWithFormat:@"x%d",data.num/100];
    
    //已领取的遮罩层
    UIView * burV  = [UIView new];
    burV.backgroundColor = [UIColor colorWithWhite:1 alpha:0.6];
    burV.userInteractionEnabled = NO;
    [btn addSubview:burV];
    [burV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(btn);
    }];
    UIImageView * selectIconV = [UIImageView new];
    selectIconV.image = [GCMineModuleService imageNamed:@"selectRadio"];
    [burV addSubview:selectIconV];
    [selectIconV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.right.offset(0);
        make.width.height.mas_equalTo(18);
    }];
    
    if (data.day == 7) {
        [btn setBackgroundImage:[UIImage imageWithColor:UIColor.whiteColor] forState:UIControlStateNormal];
    } else {
        //灰色
        [btn setBackgroundImage:[UIImage imageWithColor:UIColor.whiteColor] forState:UIControlStateNormal];
    }
    
    UIColor *disableColor = [UIColor colorWithRed:251/255.0f green:244/255.0f blue:238/255.0f alpha:1.0f];
    UIColor *enableColor = UIColor.whiteColor;
    
    if (data.day == 7) {
        
        if (complete) {
            [btn setBackgroundImage:[UIImage imageWithColor:disableColor] forState:UIControlStateNormal];
            burV.hidden = NO;
        } else {
            burV.hidden = YES;
            [btn setBackgroundImage:[UIImage imageWithColor:enableColor] forState:UIControlStateNormal];
        }
        
        [self setTopDayLabelStatus:dayLab complete:complete];
    } else {
        
        if (complete) {
            [btn setBackgroundImage:[UIImage imageWithColor:disableColor] forState:UIControlStateNormal];
            burV.hidden = NO;
        } else {
            
            [btn setBackgroundImage:[UIImage imageWithColor:enableColor] forState:UIControlStateNormal];
            burV.hidden = YES;
            //灰色
        }
        
        if (isCurr) {
            burV.hidden = YES;
            [btn setBackgroundImage:[UIImage imageWithColor:enableColor] forState:UIControlStateNormal];
        }
        
        [self setTopDayLabelStatus:dayLab complete:complete];
        
    }
}

#pragma mark - getter

- (UIImageView *)shineImgView
{
    if(!_shineImgView){
        _shineImgView = UIImageView.new;
        _shineImgView.image = [GCMineModuleService imageNamed:@"daily_sign_shine"];
        _shineImgView.userInteractionEnabled = YES;
    }
    return _shineImgView;
}

- (UIImageView *)topImgView
{
    if(!_topImgView){
        _topImgView = UIImageView.new;
        _topImgView.image = [GCMineModuleService imageNamed:@"daily_sign_top"];
        _topImgView.userInteractionEnabled = YES;
    }
    return _topImgView;
}

- (UIImageView *)containerBg
{
    if(!_containerBg){
        _containerBg = UIImageView.new;
        _containerBg.image = [GCMineModuleService imageNamed:@"daily_sign_container"];
        _containerBg.userInteractionEnabled = YES;
    }
    return _containerBg;
}


- (UIImageView *)closeImgView
{
    if(!_closeImgView){
        _closeImgView = UIImageView.new;
        _closeImgView.userInteractionEnabled = YES;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(closeAction)];
        [_closeImgView addGestureRecognizer:tap];
        _closeImgView.image = [GCMineModuleService imageNamed:@"signInAlertClose"];
        
    }
    return _closeImgView;
}


#pragma mark - actions

- (void)closeAction
{
    if(self.dismissHandler){
        self.dismissHandler();
    }
}

- (void)daysActions:(GCSignInTaskItem *)item
{
    
    if (self.dataModel.today) {
        //今日已签到
        if (item.day <= self.dataModel.days) {
            MWToast.showMsg(@"您今天已经签到过了，明天再来吧~");
        } else {
            MWToast.showMsg( [NSString stringWithFormat:@"连续签到%d天可获得%d%@奖励哦~",item.day,item.num/100,item.name?:@""]);
        }
    } else {
        //今日未签到
        if (item.day <= self.dataModel.days) {
            MWToast.showMsg(@"这天已经签到过啦，今天还没哦~");
        }
        else if (item.day == (self.dataModel.days + 1)) {
            !_actionHandler ?: _actionHandler(item,self.signInBtn,self.resultHandler);
        }
        else {
            MWToast.showMsg( [NSString stringWithFormat:@"连续签到%d天可获得%d%@奖励哦~",item.day,item.num/100,item.name?:@""]);
        }
    }
}



+ (void)showAlertView
{
    QX9_GCDailySignAlertView_MY7 * alertV = [[QX9_GCDailySignAlertView_MY7 alloc] init];
    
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

+ (MWAlerter *)showSignAlertWithTitle:(NSString *)title
                      withData:(QX9_GCSignInTaskListModel_MY7 *)dataModel
                  signInAction:(SignInActionHandler)signInHandler {
    
    QX9_GCDailySignAlertView_MY7 * alertV = [[QX9_GCDailySignAlertView_MY7 alloc] initWithTitle:title withData:dataModel handler:signInHandler];
    
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:NO];
    maker.superView = GoChat.window;
    
    MWAlerter *alert = [MWAlerter alertMaker:maker];
    // 关闭
    WeakSelf(alert);
    [alertV setDismissHandler:^{
        StrongSelf(alert);
        [alert hide];
    }];
    
    return alert;
    
}

@end
