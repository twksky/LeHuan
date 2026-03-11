//
//  QX9_GCLocationAuthAlertView_MY7.m
//  AFBrowser
//
//  Created by Apple on 2024/6/13.
//

#import "QX9_GCLocationAuthAlertView_MY7.h"
#import "GCPublic.h"
#import "AFTimer.h"


@interface QX9_GCLocationAuthAlertView_MY7 ()

@property (nonatomic, copy)void(^agreeHandler)(NSInteger index);

/*
@property (nonatomic, strong)UIView *container;
@property (nonatomic, strong)UILabel *titleLb;
@property (nonatomic, strong)UITextView *contentTxt;
@property (nonatomic, strong)UIButton *enterBtn;
*/

@property (nonatomic, assign)int32_t duration;

@property (nonatomic, strong)AFTimer *timer;


@property (nonatomic, strong)UIButton *rejectBtn;

@end


@implementation QX9_GCLocationAuthAlertView_MY7

- (void)dealloc
{
    if (_timer) {
        [_timer invalidate];
    }
}

- (instancetype)init
{
    self = [super init];
    if (self) {
        self.frame = UIScreen.mainScreen.bounds;
        self.backgroundColor = [UIColor clearColor];
        
        [self setUpUI];
    }
    return self;
}


- (void)setUpUI
{
   
    self.duration = 7;
    UIView *containerV = UIView.new;
    containerV.layer.cornerRadius = 21;
    containerV.backgroundColor = UIColor.whiteColor;
    containerV.tag = 9999;
    [self addSubview:containerV];
    
    CGFloat containerX = 35;
    CGFloat containerW = Screen_W-2*containerX;
    
    
    
    
    UILabel *titleLb = UILabel.new;
    titleLb.font = GCFont_Bold(16);
    [containerV addSubview:titleLb];
    titleLb.textColor = [UIColor colorWithHexString:@"#333333"];
    titleLb.textAlignment = NSTextAlignmentCenter;
    [titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(20);
        make.centerX.offset(0);
    }];
    titleLb.text = @"开启定位服务";
    
    
    UIImageView *iconImgV = UIImageView.new;
    iconImgV.image = [GCModuleService imageNamed:@"open_location"];
    [containerV addSubview:iconImgV];
    
    [iconImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(titleLb.mas_bottom);
        make.centerX.offset(0);
    }];
    
    UILabel *contentLb = UILabel.new;
    contentLb.text = @"开启定位,帮助您在聊天过程中发现 身边的人,展示位置信息";
    contentLb.textColor = [UIColor colorWithHexString:@"#333333"];
    contentLb.textAlignment = NSTextAlignmentCenter;
    contentLb.font = GCFont(12);
    contentLb.numberOfLines = 0;
    [containerV addSubview:contentLb];
    
    [contentLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(iconImgV.mas_bottom).offset(12);
        make.left.offset(33);
        make.right.offset(-33);
        make.height.equalTo(@(40));
    }];
    
    
    UIButton *enterBtn = UIButton.new;
    [enterBtn setImage:[GCModuleService imageNamed:@"location_btn"] forState:UIControlStateNormal];
    [enterBtn addTarget:self action:@selector(enterActions:) forControlEvents:UIControlEventTouchUpInside];
    
    [containerV addSubview:enterBtn];
    [enterBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(contentLb.mas_bottom).offset(14);
        make.centerX.offset(0);
        make.bottom.offset(-12);
    }];
    
    
    CGFloat height = [containerV systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;

    [containerV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.mas_centerX);
        make.centerY.equalTo(self.mas_centerY);
        make.width.equalTo(@(containerW));
        make.height.equalTo(@(height));
    }];
    
    UIButton *rejectBtn = UIButton.new;
    [rejectBtn addTarget:self action:@selector(rejectActions:) forControlEvents:UIControlEventTouchUpInside];
    rejectBtn.backgroundColor = UIColor.clearColor;
    [rejectBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    rejectBtn.titleLabel.font = GCFont(12);
    [self addSubview:rejectBtn];
    
    [rejectBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(containerV.mas_top);
        make.width.equalTo(@(50));
        make.right.equalTo(containerV.mas_right);
       // make.centerX.offset(0);
        make.height.equalTo(@(40));
    }];
    
    self.rejectBtn = rejectBtn;
    [self.rejectBtn setTitle:[NSString stringWithFormat:@"拒绝(%@)",@(self.duration).stringValue] forState:UIControlStateNormal];
    
    [self.timer fire];
}




- (AFTimer *)timer
{
    if (!_timer) {
        _timer = [AFTimer GCDTimerWithInterval:1.0 target:self selector:@selector(countDown) userInfo:nil repeats:YES queue:dispatch_get_global_queue( DISPATCH_QUEUE_PRIORITY_DEFAULT, 0)];
    }
    return _timer;
}


- (void)countDown
{
    MWSafePerformOnMainThead((^{
        self.duration--;
        
        if(self.duration <= 0){
            [self.rejectBtn setTitle:[NSString stringWithFormat:@"拒绝(%@)",@(self.duration).stringValue] forState:UIControlStateNormal];
            [self.timer invalidate];
            !self->_agreeHandler ?: self->_agreeHandler(0);
            
        }else{
            [self.rejectBtn setTitle:[NSString stringWithFormat:@"拒绝(%@)",@(self.duration).stringValue] forState:UIControlStateNormal];
        }
    }));
    
}

#pragma mark - actions

- (void)enterActions:(UIButton *)button
{
    if (_timer) {
        [_timer invalidate];
    }
    
    !_agreeHandler ?: _agreeHandler(1);
    
    
}

- (void)rejectActions:(UIButton *)button
{
    if (_timer) {
        [_timer invalidate];
    }
    !_agreeHandler ?: _agreeHandler(0);
}


+ (void)showAlertWithHandler:(void(^)(void))enterHandler
{
    
    QX9_GCLocationAuthAlertView_MY7 *alertV =  QX9_GCLocationAuthAlertView_MY7.new;
    
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:NO];
    MWAlerter * alert = [MWAlerter alertMaker:maker];
    
    WeakSelf(alert);
    alertV.agreeHandler = ^(NSInteger index) {
        StrongSelf(alert);
        if (index == 1) {
            !enterHandler ?: enterHandler();
        }
        [alert hide];
    };
}

@end
