//
//  GCNewerAlertView.m
//  AFBrowser
//
//  Created by Apple on 2023/3/23.
//

#import "QX9_GCNewerAlertView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "UILabel+MWExtension.h"
#import "UIImage+Extension.h"

@interface QX9_GCNewerAlertView_MY7 ()



@property (nonatomic, strong)UIImageView *containerV1;

//@property (nonatomic, strong)UIImageView *topImgV1;

//@property (nonatomic, strong)UIImageView *containerV2;

@property (nonatomic, strong)UIImageView *helpImgView;

/// 恭喜您获得10元金币
@property (nonatomic, strong)UIImageView *tipsImgView;

/// 领取流程
@property (nonatomic, strong)UIView *progressView;


///金币显示
@property (nonatomic, strong)UIImageView *glodImgV;
@property (nonatomic, strong)UILabel *glodLb;

// 领取
@property (nonatomic, strong)UIImageView *receiveImg;


@property (nonatomic, assign)CGFloat topImgH;
@property (nonatomic, assign)CGFloat padding;
@property (nonatomic, assign)CGFloat tipImgOffsetY;
@property (nonatomic, assign)CGFloat tipsImgH;
@property (nonatomic, assign)CGFloat progressVOffsetY;
@property (nonatomic, assign)CGFloat progressViewH;
@property (nonatomic, assign)CGFloat glodImgOffsetY;
@property (nonatomic, assign)CGFloat glodImgH;
@property (nonatomic, assign)CGFloat glodLbOffsetY;
@property (nonatomic, assign)CGFloat glodLbH;
@property (nonatomic, assign)CGFloat receiveImgOffsetY;
@property (nonatomic, assign)CGFloat receiveImgH;
@property (nonatomic, assign)CGFloat bottomOffsetY;

@property (nonatomic, assign)CGFloat containerV1_H;
@property (nonatomic, assign)CGFloat containerV2_H;

// 675* 1500
@property (nonatomic, assign)float rate_H;
@property (nonatomic, assign)float rate_W;



@end

@implementation QX9_GCNewerAlertView_MY7

- (void)dealloc
{
    GCLog(@"-------------GCNewerAlertView release--------")
}

- (instancetype)init {
    if (self = [super init]) {
        self.backgroundColor = [UIColor clearColor];
        [self setupUIData];
        [self setupView];
    }
    return self;
}


- (void)setupUIData
{
    float containV1Rate = (float)(1092/750.0f);
    
    self.rate_H = (float)(Screen_H/1500.0f);
    self.rate_W = (float)(Screen_W/675.0f);
    
    //723 512
//    self.topImgH = 100;
//    self.padding = 15;
//    self.tipImgOffsetY = 60;
//    self.tipsImgH = 35;
//    self.progressVOffsetY = 10;
//    self.progressViewH = 90;
//    self.glodImgOffsetY = 20;
//    self.glodImgH = 90;
//    self.glodLbOffsetY = 10;
//    self.glodLbH = 14;
//    self.receiveImgOffsetY = 40;
//    self.receiveImgH = 60;
//    self.bottomOffsetY = 15 +SafeArea_H;
    
//    self.containerV2_H = (_tipImgOffsetY + _tipsImgH ) +
//                         (_progressVOffsetY + _progressViewH) +
//                         ( _glodImgOffsetY + _glodImgH ) +
//                         (_glodLbOffsetY + _glodLbH) +
//                         (_receiveImgOffsetY +_receiveImgH) +
//                        _bottomOffsetY;
//
//    self.containerV1_H = self.containerV2_H + self.padding;
    
    self.containerV1_H = (float)(Screen_W *containV1Rate);
}


- (void)setupView
{
    CGFloat containerV1_Y = 80;
    
    
    UIButton * closeBtn = [UIButton new];
    [closeBtn setBackgroundImage:[GCMineModuleService imageNamed:@"signInAlertClose"] forState:UIControlStateNormal];
    [closeBtn addTarget:self action:@selector(closeAction) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:closeBtn];
    [closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.top.equalTo(self.mas_top).offset(20);
        make.width.height.mas_equalTo(32);
    }];
    
    
    
    [self addSubview:self.containerV1];
    self.containerV1.frame = CGRectMake(0, containerV1_Y, Screen_W, _containerV1_H);
    
    UIView *containerView = self.containerV1;
    
    // 帮助文档
    [containerView addSubview:self.helpImgView];
    
    CGFloat helpViewOffsetX = 38 *_rate_W;
    CGFloat helpViewOffsetY = 210*_rate_H;
    [self.helpImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(containerView.mas_top).offset(helpViewOffsetY);
        make.left.equalTo(containerView.mas_left).offset(helpViewOffsetX);
        make.width.height.equalTo(@(28));
        
    }];
    
    CGFloat tipImgHeight = 70*_rate_H;
    CGFloat tipLeftOffsetX = 64*_rate_W;
    CGFloat tipOffsetY = 298 *_rate_H;
    
    
    [containerView addSubview:self.tipsImgView];
    [self.tipsImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(containerView.mas_top).offset(tipOffsetY);
        make.left.equalTo(containerView.mas_left).offset(tipLeftOffsetX);
        make.right.equalTo(containerView.mas_right).offset(-tipLeftOffsetX);
        make.height.equalTo(@(tipImgHeight));
        
    }];
    [self configTipSubView:_tipsImgView];
    
    
    CGFloat progressViewHeight = 120*_rate_H;
    // progerssView
    CGFloat progressOffsetX = 22*_rate_W;
    CGFloat progressWidth = Screen_W - 2*progressOffsetX;
    [containerView addSubview:self.progressView];
    self.progressView.frame = CGRectMake(0, 0, progressWidth, progressViewHeight);
    
    [self.progressView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.tipsImgView.mas_bottom).offset(25);
        make.left.equalTo(containerView.mas_left).offset(progressOffsetX);
        make.right.equalTo(containerView.mas_right).offset(-progressOffsetX);
        make.height.equalTo(@(progressViewHeight));
    }];
    
    [self configProgressSubView:self.progressView];
    
    
    // 金币图片
    CGFloat glodOffsetY = 20;
    CGFloat glodHeight = 170 *_rate_H;
    [containerView addSubview:self.glodImgV];
    
    [self.glodImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.progressView.mas_bottom).offset(glodOffsetY);
        make.centerX.equalTo(containerView.mas_centerX);
        make.height.width.equalTo(@(glodHeight));
    }];
    
    [containerView addSubview:self.glodLb];
    [self.glodLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.glodImgV.mas_bottom).offset(10);
        make.centerX.equalTo(containerView.mas_centerX);
        //make.left.right.equalTo(containerView);
        make.height.equalTo(@(20));
    }];
    
    // 领取按钮
    CGFloat receiveImgOffsetY = 60*_rate_H;
    CGFloat receiveImgH = 90 *_rate_H;
    CGFloat receiveImgW = (float) (758/156.0f)*receiveImgH;
    
    [containerView addSubview:self.receiveImg];
    
    [self.receiveImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.glodLb.mas_bottom).offset(receiveImgOffsetY);
        make.centerX.equalTo(containerView.mas_centerX);
        //make.left.right.equalTo(containerView);
        make.height.equalTo(@(receiveImgH));
        make.width.equalTo(@(receiveImgW));
    }];
    
    BOOL receive = NO;
    self.receiveImg.image = receive ? [GCModuleService imageNamed:@"newer_receive"] : [GCModuleService imageNamed:@"newer_not_receive"];
    

    
    CGRect frame = self.frame;
    frame.size.width = Screen_W;
    frame.size.height = CGRectGetMaxY(self.containerV1.frame);
    self.frame = frame;
    
}


- (void)configTipSubView:(UIView *)container
{
    UILabel *tipLabel = [[UILabel alloc] init];
    tipLabel.font =  GCFont(14);
    tipLabel.textColor = GCColor_Text1;
    tipLabel.text = @"恭喜您，获得10金币";
    tipLabel.textAlignment = NSTextAlignmentCenter;
    [container addSubview:tipLabel];
    
    [tipLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(container.mas_centerY);
        make.centerX.equalTo(container.mas_centerX);
        make.height.equalTo(@(20));
        //make.width.equalTo(@(100));
    }];
    UIImage *leftImage = [GCModuleService imageNamed:@"newer_tips_arrow_left"];
    
    
    UIImageView *leftImgV = [[UIImageView alloc] init];
    leftImgV.image = leftImage;
    [container addSubview:leftImgV];
    
    [leftImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(container.mas_centerY);
        make.right.equalTo(tipLabel.mas_left).offset(-10);
        make.height.equalTo(@(23));
        make.width.equalTo(@(12));
    }];
    
    
    
    UIImageView *rightImgV = [[UIImageView alloc] init];
    rightImgV.image = [leftImage imageRotateWithIndegree:M_PI];
    [container addSubview:rightImgV];
    [rightImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(container.mas_centerY);
        make.left.equalTo(tipLabel.mas_right).offset(10);
        make.height.equalTo(@(23));
        make.width.equalTo(@(12));
    }];
}


- (void)configProgressSubView:(UIView *)container
{
   
    CGFloat width = container.frame.size.width;
    CGFloat height = container.frame.size.height;
    
    CGFloat itemWidth = 70;
    CGFloat offsetX = 20;
    NSInteger count = 3;
    CGFloat itemSpace = ((width - count*itemWidth) - (count - 1)*offsetX)/(count-1);
    
    CGFloat vir_line_width = 100;
    
    CGFloat lineCenterX = (itemWidth +itemSpace)/2.0f;
    
    for (NSInteger i = 0; i<count; i++) {
        CGFloat item_x = offsetX + (itemWidth + itemSpace)*i;
        
        UIView *itemView = [self progressItemView];
        itemView.backgroundColor = [UIColor clearColor];
        [container addSubview:itemView];
        [itemView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(container.mas_centerY);
            make.left.equalTo(@(item_x));
            make.width.equalTo(@(itemWidth));
            make.height.equalTo(@(height));
        }];
        
        if(i < count -1){
            UIImageView *virImgV = [[UIImageView alloc] init];
            virImgV.image = [GCModuleService imageNamed:@"newer_vir_line"];
            [container addSubview:virImgV];
            
            [virImgV mas_makeConstraints:^(MASConstraintMaker *make) {
                make.centerY.equalTo(container.mas_centerY);
                make.centerX.equalTo(itemView.mas_centerX).offset(lineCenterX);
                make.width.equalTo(@(100));
                make.height.equalTo(@(3));
            }];
        }
        if(i == 0){
            [self updateProgressItem:itemView index:i completed:YES text:@"体验卡"];
        }else{
            [self updateProgressItem:itemView index:i completed:YES text:@"金币"];
        }
    }
    
    
}

- (UIView *)progressItemView
{
    UIView *container = [[UIView alloc] init];
    
    UIImageView *gouImgV = [[UIImageView alloc] init];
    gouImgV.tag = 101;
    gouImgV.image = [GCModuleService imageNamed:@"newer_quan"];
    [container addSubview:gouImgV];
    [gouImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(container.mas_centerX);
        make.centerY.equalTo(container.mas_centerY);
        make.width.height.equalTo(@(20));
    }];
    
    // 255 253 230 154 123 82
    UILabel *dayLabel = [[UILabel alloc] init];
    dayLabel.tag = 102;
    dayLabel.backgroundColor = [UIColor colorWithRed:255/255.0f green:253/255.0f blue:230/255.0f alpha:1.0f];
    dayLabel.textColor = [UIColor colorWithRed:154/255.0f green:123/255.0f blue:82/255.0f alpha:1.0f];
    dayLabel.font = GCFont(10);
    dayLabel.textAlignment = NSTextAlignmentCenter;
    [container addSubview:dayLabel];
    dayLabel.layer.cornerRadius = 9;
    dayLabel.clipsToBounds = YES;
    [dayLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(gouImgV.mas_top).offset(-10);
        make.centerX.equalTo(container.mas_centerX);
        make.height.equalTo(@(18));
        make.width.equalTo(@(50));
    }];
    
    UILabel *nameLabel = [[UILabel alloc] init];
    [container addSubview:nameLabel];
    nameLabel.tag = 103;
    nameLabel.textColor = GCColor_Text1;
    nameLabel.font = GCFont(12);
    nameLabel.textAlignment = NSTextAlignmentCenter;
    [nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(gouImgV.mas_bottom).offset(10);
        make.centerX.equalTo(container.mas_centerX);
        make.height.equalTo(@(18));
        make.width.equalTo(@(70));
    }];
    
    return container;
}


- (void)updateProgressItem:(UIView *)container
                     index:(NSInteger)index
                 completed:(BOOL)completed
                      text:(NSString *)text
                    
{
    UIImageView *gouImgV = (UIImageView *)[container viewWithTag:101];
    UILabel *dayLabel = (UILabel *)[container viewWithTag:102];
    UILabel *nameLabel = (UILabel *)[container viewWithTag:103];
    
    dayLabel.text = [NSString stringWithFormat:@"第%@天",@(index+1)];
    gouImgV.image = completed ? [GCModuleService imageNamed:@"newer_gou"]:[GCModuleService imageNamed:@"newer_quan"];
    nameLabel.text = text;
    
}

#pragma mark - lazy


- (UIImageView *)helpImgView
{
    if(!_helpImgView){
        _helpImgView = [[UIImageView alloc] init];
        _helpImgView.image = [GCModuleService imageNamed:@"newer_help"];
        _helpImgView.userInteractionEnabled = YES;
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(helpAction)];
        [_helpImgView addGestureRecognizer:tap];
    }
    return _helpImgView;
}


- (UIImageView *)containerV1
{
    if(!_containerV1){
        _containerV1 = [[UIImageView alloc] init];
        _containerV1.userInteractionEnabled = YES;
        _containerV1.image = [GCModuleService imageNamed:@"alert_newer_bg"];
        
    }
    return _containerV1;
}



- (UIImageView *)tipsImgView
{
    if(!_tipsImgView){
        _tipsImgView = [[UIImageView alloc] init];
        _tipsImgView.userInteractionEnabled = YES;
       // _tipsImgView.backgroundColor = [UIColor redColor];
        _tipsImgView.image = [GCModuleService imageNamed:@"newer_tips_bg"];
    }
    return _tipsImgView;
}

- (UIView *)progressView
{
    if(!_progressView){
        _progressView = [[UIView alloc] init];
    }
    return _progressView;
}

- (UIImageView *)glodImgV
{
    if(!_glodImgV){
        _glodImgV = [[UIImageView alloc] init];
        _glodImgV.userInteractionEnabled = YES;
        _glodImgV.backgroundColor = [UIColor grayColor];
    }
    return _glodImgV;
}

- (UILabel *)glodLb
{
    if(!_glodLb){
        _glodLb = [[UILabel alloc] init];
        _glodLb.font = GCFont_Semibold(14);
        _glodLb.textColor = GCColor_Text1;
        _glodLb.textAlignment = NSTextAlignmentCenter;
        _glodLb.text = @"10金币";
    }
    return _glodLb;
}

- (UIImageView *)receiveImg
{
    if(!_receiveImg){
        _receiveImg = [[UIImageView alloc] init];
        _receiveImg.userInteractionEnabled = YES;
        
        //_receiveImg.backgroundColor = [UIColor grayColor];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(receiveAction)];
        [_receiveImg addGestureRecognizer:tap];
        
    }
    return _receiveImg;
}

#pragma mark - actions
- (void)helpAction
{
    
}

- (void)receiveAction
{
    
}

- (void)closeAction
{
    if (self.hiddenBlock) {
        self.hiddenBlock();
    }
}

@end
