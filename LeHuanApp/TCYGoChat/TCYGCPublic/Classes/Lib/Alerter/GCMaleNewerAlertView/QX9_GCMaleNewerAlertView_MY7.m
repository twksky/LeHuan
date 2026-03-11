//
//  QX9_GCMaleNewerAlertView_MY7.m
//  AFBrowser
//
//  Created by Apple on 2024/1/17.
//

#import "QX9_GCMaleNewerAlertView_MY7.h"
#import "GCPublic.h"
#import "QX9_GCFreeCardModel_MY7.h"
#import "AttributedStringCommon.h"
#import "UIView+Gradient.h"

@interface QX9_GCMaleNewerAlertView_MY7 ()

@property (nonatomic ,strong)QX9_GCFreeCardModel_MY7 *freeCardModel;

@property (nonatomic ,weak)UILabel *chatLabel;
@property (nonatomic, weak)UILabel *videoLabel;

@property (nonatomic, weak)UIImageView *chatIconImgV;
@property (nonatomic, weak)UIImageView *videoIconImgV;

@property (nonatomic, strong) UIView *firstGiveView;
@property (nonatomic, strong) UIView *secondGiveView;

@property (nonatomic, strong) UIView *bgImgV;
@property (nonatomic, strong) UILabel *desLabel;
@property (nonatomic, assign)CGFloat iconWidth;

@property (nonatomic, strong) UIButton *freeChatBtn;
@property (nonatomic, strong) UIButton *freeVideoBtn;
@property (nonatomic, strong) UILabel *bottomTitleLb;
@property (nonatomic, assign) float hrate;

@property (nonatomic, assign)CGFloat btnWidth;
@property (nonatomic, assign)CGFloat btnHeight;
 
@end

@implementation QX9_GCMaleNewerAlertView_MY7


- (instancetype)init
{
    self = [super init];
    if (self) {
        
        [self setupView];
    }
    return self;
}


- (void)setupView
{
    UIImageView *bgImgV = UIImageView.new;
    bgImgV.image = [GCModuleService imageNamed:@"male_newer_bg"];
    bgImgV.userInteractionEnabled = YES;
    [self addSubview:bgImgV];

    CGFloat offsetX = 44;
    CGFloat containerW = Screen_W - offsetX*2;
    CGFloat containerH = containerW*1.30;
    
    float hrate = containerH/358.0f;
    float wrate = containerW/280.0f;
    _hrate = hrate;
    [bgImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.centerX.offset(0);
        make.width.equalTo(@(containerW));
        make.height.equalTo(@(containerH));
    }];
    
    UILabel *desLabel = UILabel.new;
    desLabel.text = @"你可以和喜欢的小姐姐免费聊天、 视频，赶快行动吧！";
    desLabel.numberOfLines = 0;

    desLabel.font = GCFont(10);
    desLabel.textColor = [UIColor whiteColor];
    [bgImgV addSubview:desLabel];
    
    [desLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(120*hrate);
        make.centerX.equalTo(bgImgV.mas_centerX);
        make.left.equalTo(bgImgV.mas_left).offset(16*wrate);
        make.right.equalTo(bgImgV.mas_right).offset(-114*wrate);
    }];
   
    
    UIView *containerV = UIView.new;
    containerV.backgroundColor = UIColor.whiteColor;
    GCViewRadius(containerV, 12);
    [bgImgV addSubview:containerV];
    CGFloat spaceX = 12;
    CGFloat whiteContainerW = containerW -spaceX*2;
    
   
    [containerV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(desLabel.mas_bottom).offset(spaceX);
        make.left.offset(spaceX);
        make.right.offset(-spaceX);
        make.bottom.offset(-spaceX);
    }];
    
    UIImageView *closeImgV = UIImageView.new;
    closeImgV.userInteractionEnabled = YES;
   // closeImgV.backgroundColor = [UIColor redColor];
    closeImgV.image =  [GCModuleService imageNamed:@"alert_close"];;
    [self addSubview:closeImgV];
    [closeImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(bgImgV.mas_bottom).offset(20);
        make.centerX.offset(0);
        make.width.height.equalTo(@(25));
        make.bottom.offset(-10);
    }];

    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(closeAction)];
    [closeImgV addGestureRecognizer:tap];
    
    
    UILabel *titleLabel = UILabel.new;
    titleLabel.font = GCFont(8);
    titleLabel.textColor = [UIColor colorWithHexString:@"#FF6699"];
    titleLabel.text = @"已自动发送至您的账户，快去邂逅心动的她吧";
    titleLabel.textAlignment = NSTextAlignmentCenter;
    [containerV addSubview:titleLabel];
    
    [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(containerV.mas_bottom).offset(-13);
        make.centerX.equalTo(containerV.mas_centerX);
        make.height.equalTo(@(10));
    }];
    self.bottomTitleLb = titleLabel;
    
    
    
    CGFloat btnHeight = 36;
    CGFloat btnWidth = (whiteContainerW-12*3)/2.0f;
    _btnWidth = btnWidth;
    _btnHeight = btnHeight;
    
    UIButton *chatBtn = UIButton.new;
    chatBtn.tag = 999;
    //[chatBtn setBackgroundImage:[GCModuleService imageNamed:@"male_newer_audio"] forState:UIControlStateNormal];
    chatBtn.backgroundColor = [UIColor colorWithHexString:@"#FE814B"];
    [chatBtn addTarget:self action:@selector(bottomActions:) forControlEvents:UIControlEventTouchUpInside];
    chatBtn.titleLabel.font = GCFont(12);
    [containerV addSubview:chatBtn];
    [chatBtn setTitle:@"去免费聊天" forState:UIControlStateNormal];
    [chatBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    chatBtn.layer.borderColor = [UIColor colorWithHexString:@"#FF65A0"].CGColor;
    chatBtn.layer.borderWidth = 1.0f;
    
    [chatBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(titleLabel.mas_top).offset(-12);
        make.right.equalTo(containerV.mas_centerX).offset(-6);
        make.height.equalTo(@(btnHeight));
        make.width.equalTo(@(btnWidth));
    }];
    self.freeChatBtn = chatBtn;
    GCViewRadius(chatBtn, btnHeight/2.0f);
    
    
    
    UIButton *videoBtn = UIButton.new;
    videoBtn.tag = 999 + 1;
    //[videoBtn setBackgroundImage:[GCModuleService imageNamed:@"male_newer_video"] forState:UIControlStateNormal];
    [videoBtn addTarget:self action:@selector(bottomActions:) forControlEvents:UIControlEventTouchUpInside];
    videoBtn.titleLabel.font = GCFont(12);
    videoBtn.backgroundColor = [UIColor colorWithHexString:@"#FE4B5C"];
    GCViewRadius(videoBtn, btnHeight/2.0f);
    [bgImgV addSubview:videoBtn];
    [videoBtn setTitle:@"去免费视频" forState:UIControlStateNormal];
    [videoBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [videoBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        //make.centerY.equalTo(chatBtn.mas_centerY);
        make.bottom.equalTo(titleLabel.mas_top).offset(-12);
        make.left.equalTo(bgImgV.mas_centerX).offset(6);
        make.height.equalTo(@(btnHeight));
        make.width.equalTo(@(btnWidth));
    }];
    self.freeVideoBtn = videoBtn;
    
    
    
    CGFloat imgSpaceX = 12;
    CGFloat iconOffsetX = 12;
    CGFloat iconWidth = (containerW - spaceX*2-imgSpaceX*2-iconOffsetX)/2.0f;
    _iconWidth = iconWidth;
   // CGFloat iconWidth = 60*wrate;
    //CGFloat iconHeight = iconWidth*
    
    for (NSInteger i = 0; i<2; i++) {
        UIView *aView = UIView.new;
        aView.backgroundColor = [UIColor colorWithHexString:@"#FFF1EB"];
        aView.layer.cornerRadius = 8.0f;
       
        
        [containerV addSubview:aView];
        [aView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(12);
            if (i == 0) {
               // make.right.equalTo(bgImgV.mas_centerX).offset(-25);
                make.left.offset(imgSpaceX);
            }else{
                make.right.offset(-imgSpaceX);
            }
            make.width.equalTo(@(iconWidth));
            make.bottom.equalTo(self.bottomTitleLb.mas_top).offset(-12-btnHeight-30);
          //  make.height.equalTo(@(80));
        }];
        
        UIImageView *imgV = UIImageView.new;
        //imgV.backgroundColor = UIColor.redColor;
        
        [aView addSubview:imgV];
        [imgV mas_makeConstraints:^(MASConstraintMaker *make) {
           // make.top.offset(12);
            make.centerX.equalTo(aView.mas_centerX);
            make.centerY.equalTo(aView.mas_centerY).offset(-15);
            //make.centerY.offset(0);
           // make.centerY.equalTo(aView.mas_centerY);
            make.height.width.equalTo(@(40));
        }];
        
        
        UILabel *countLabel = UILabel.new;
        //countLabel.text = @"视频卡";
        [aView addSubview:countLabel];
        [countLabel mas_makeConstraints:^(MASConstraintMaker *make) {
           // make.bottom.equalTo(aView.mas_bottom).offset(-10);
            make.top.equalTo(imgV.mas_bottom).offset(8);
            make.centerX.equalTo(aView.mas_centerX);
        }];
        
        if (i == 0) {
            self.chatIconImgV = imgV;
            self.chatLabel = countLabel;
            self.firstGiveView = aView;
        }else{
            self.videoIconImgV = imgV;
            self.videoLabel = countLabel;
            self.secondGiveView = aView;
        }
    }
    
    
    CGFloat height = [self systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    self.frame = CGRectMake(0, 0, Screen_W, height+10);
    
    
}


- (void)setFreeCardModel:(QX9_GCFreeCardModel_MY7 *)freeCardModel
{
    _freeCardModel = freeCardModel;
    
    // 聊天卡
    QX9_GCFreeCardItem_MY7 *chatCardItem = [freeCardModel getFreeChatCard];
    [self.chatIconImgV sd_setImageWithURL:[NSURL URLWithString:chatCardItem.icon] placeholderImage:nil];
    NSMutableAttributedString *as1 = [AttributedStringCommon textAttributedString:@"聊天卡" font:GCFont(14) textColor:[UIColor colorWithHexString:@"#333333"] scale:NO];
    NSMutableAttributedString *as2 = [AttributedStringCommon textAttributedString:[NSString stringWithFormat:@"x%@",@(chatCardItem.count)] font:GCFont(14) textColor:[UIColor colorWithHexString:@"#333333"] scale:NO];
    [as1 appendAttributedString:as2];
    self.chatLabel.attributedText = as1;
    
    // 视频卡
    QX9_GCFreeCardItem_MY7 *videoCardItem = [freeCardModel getFreeVideoCard];
    [self.videoIconImgV sd_setImageWithURL:[NSURL URLWithString:videoCardItem.icon] placeholderImage:nil];

    NSMutableAttributedString *as3 = [AttributedStringCommon textAttributedString:@"视频卡" font:GCFont(14) textColor:[UIColor colorWithHexString:@"#333333"] scale:NO];
    NSMutableAttributedString *as4 = [AttributedStringCommon textAttributedString:[NSString stringWithFormat:@"x%@",@(videoCardItem.count)] font:GCFont(14) textColor:[UIColor colorWithHexString:@"#333333"] scale:NO];
    [as3 appendAttributedString:as4];
    self.videoLabel.attributedText = as3;
    
    [self updateGiveView];
}


- (void)updateFirstGiveView
{
    self.firstGiveView.hidden = NO;
   // self.chatLabel.hidden = NO;
    
    self.secondGiveView.hidden = YES;
   // self.videoLabel.hidden = YES;
    
   
    
    [self.firstGiveView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(12);
        make.centerX.offset(0);
        make.width.equalTo(@(self.iconWidth));
        make.bottom.equalTo(self.bottomTitleLb.mas_top).offset(-12-self.btnHeight-30);
       // make.height.equalTo(@(80));
    }];
    
    /*
    [self.chatLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.firstGiveView.mas_bottom).offset(3);
        make.centerX.equalTo(self.firstGiveView.mas_centerX);
    }];*/
    
    self.freeChatBtn.hidden = NO;
    self.freeVideoBtn.hidden = YES;

    
    [self.freeChatBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
       
        make.bottom.equalTo(self.bottomTitleLb.mas_top).offset(-12);
        make.centerX.offset(0);
        make.height.equalTo(@(self.btnHeight));
        make.width.equalTo(@(self.btnWidth));
    }];
}

- (void)updateSecondView
{
    self.firstGiveView.hidden = YES;
    //self.chatLabel.hidden = YES;
    
    
    self.secondGiveView.hidden = NO;
    //self.videoLabel.hidden = NO;
    
    
    [self.secondGiveView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(12);
        make.centerX.offset(0);
        make.width.equalTo(@(self.iconWidth));
       // make.height.equalTo(@(80));
        make.bottom.equalTo(self.bottomTitleLb.mas_top).offset(-12-self.btnHeight-30);
    }];
    /*
    [self.videoLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.secondGiveView.mas_bottom).offset(3);
        make.centerX.equalTo(self.secondGiveView.mas_centerX);
    }];*/
    
    self.freeChatBtn.hidden = YES;
    self.freeVideoBtn.hidden = NO;
    
    
    [self.freeVideoBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
       
        make.bottom.equalTo(self.bottomTitleLb.mas_top).offset(-12);
        make.centerX.offset(0);
        make.height.equalTo(@(self.btnHeight));
        make.width.equalTo(@(self.btnWidth));
    }];
}


- (void)updateGiveView
{
    if ([_freeCardModel hasFreeChatCard] && ![_freeCardModel hasFreeVideoCard]) {
        [self updateFirstGiveView];
        
    }else if(![_freeCardModel hasFreeChatCard] && [_freeCardModel hasFreeVideoCard]){
        [self updateSecondView];
    }
   
   
    
}

#pragma mark - actions

- (void)bottomActions:(UIButton *)button
{
    NSInteger index = button.tag - 999;
    if (index == 0) {
        [GCIMModuleService selectIMHomeVc];
    }else{
        [GCRtcModuleService startVideoMatch];
    }
    
    !_btnHandler ?: _btnHandler(index);
       
}


- (void)closeAction
{
    !_closeHandler ?: _closeHandler();
}


+ (void)showAlertWithModel:(QX9_GCFreeCardModel_MY7 *)freeCard 

                   handler:(void(^)(NSInteger index))handler
{
    QX9_GCMaleNewerAlertView_MY7 * alertV = [[QX9_GCMaleNewerAlertView_MY7 alloc] init];
    alertV.freeCardModel = freeCard;
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:YES];
    MWAlerter *alert = [MWAlerter alertMaker:maker];

    
    // 关闭
    WeakSelf(alert);
    [alertV setCloseHandler:^{
        [alert hide];
    }];
    
   // WeakSelf(alert);
    [alertV setBtnHandler:^(NSInteger index) {
        StrongSelf(alert);
        !handler ?: handler(index);
        [alert hide];
    }];
}



@end
