//
//  QX9_GCCallRetentionAlertView_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/11/25.
//

#import "QX9_GCCallRetentionAlertView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "MWCache+MemoryAndDisk.h"


@interface QX9_GCCallRetentionAlertView_MY7 ()
@property (nonatomic, strong)UIImageView *containerBg;
@property (nonatomic, strong)UIImageView *headImgView;
@property (nonatomic, strong)UILabel *desLabel;
@end

@implementation QX9_GCCallRetentionAlertView_MY7


- (instancetype)init
{
    self = [super init];
    if(self){
        self.backgroundColor = [UIColor clearColor];
        self.frame = [UIScreen mainScreen].bounds;
        
        [self setupUI];
    }
    return self;
}


- (void)setupUI
{
    [self addSubview:self.containerBg];
    
    CGFloat offsetX = 35;
    CGFloat containerW = Screen_W - offsetX*2;
    CGFloat contanerH = containerW*0.74;
    
    [self.containerBg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.mas_centerX);
        make.centerY.equalTo(self.mas_centerY);
        make.width.equalTo(@(containerW));
        make.height.equalTo(@(contanerH));
    }];
    [self.containerBg addSubview:self.headImgView];
    [self.headImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.containerBg.mas_top).offset(14);
        make.centerX.equalTo(self.containerBg.mas_centerX);
        make.width.height.equalTo(@(64));
    }];
    [self.containerBg addSubview:self.desLabel];
    
    [self.desLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.headImgView.mas_bottom).offset(15);
        make.left.equalTo(self.containerBg.mas_left).offset(30);
        make.right.equalTo(self.containerBg.mas_right).offset(-30);
    }];
    
    
    //按钮
    CGFloat btnOffsetX = 35;
    
    CGFloat btnWidth = ((containerW - btnOffsetX*2)- 40)/2.0f;
    CGFloat btnHeight = 28;
    
    UIButton *leftBtn = UIButton.new;
    [leftBtn setTitle:@"挂断" forState:UIControlStateNormal];
    leftBtn.titleLabel.font = GCFont(13);
    UIColor *leftTitleColor = [UIColor colorWithHexString:@"#F44185"];
    [leftBtn setTitleColor:leftTitleColor forState:UIControlStateNormal];
    leftBtn.layer.cornerRadius = btnHeight/2.0f;
    leftBtn.layer.borderColor = leftTitleColor.CGColor;
    leftBtn.layer.borderWidth = 1.0f;
    leftBtn.tag = 100;
    
    [leftBtn addTarget:self action:@selector(bottomActions:) forControlEvents:UIControlEventTouchUpInside];
    
    UIButton *rightBtn = UIButton.new;
    [rightBtn setTitle:@"继续视频" forState:UIControlStateNormal];
    rightBtn.titleLabel.font = GCFont(13);
    rightBtn.backgroundColor = [UIColor colorWithHexString:@"#F44185"];
    [rightBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [rightBtn addTarget:self action:@selector(bottomActions:) forControlEvents:UIControlEventTouchUpInside];
    rightBtn.tag = 101;
    rightBtn.layer.cornerRadius = btnHeight/2.0f;
    [self.containerBg addSubview:leftBtn];
    [self.containerBg addSubview:rightBtn];
    
    [leftBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.containerBg.mas_bottom).offset(-20);
        make.left.equalTo(self.containerBg.mas_left).offset(btnOffsetX);
        make.height.equalTo(@(btnHeight));
        make.width.equalTo(@(btnWidth));
    }];
    
    [rightBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(leftBtn.mas_centerY);
        make.right.equalTo(self.containerBg.mas_right).offset(-btnOffsetX);
        make.height.equalTo(@(btnHeight));
        make.width.equalTo(@(btnWidth));
    }];
    [self updateView];
}


- (void)updateView
{
    if(MWCache.user.isFemale){
        self.desLabel.text = @"确定主动挂断吗？\n主动挂断会影响你的曝光哦~";
    }else{
        self.desLabel.text = @"确定错过缘分吗？\n她期待你的陪伴";
    }
}

- (void)setImgUrl:(NSString *)url
{
    [self.headImgView sd_setImageWithURL:[NSURL URLWithString:[url gc_imageUrlWithQuality:40]] placeholderImage:PlaceholderImage_UserAvatar completed:nil];
}

#pragma mark - getter

- (UIImageView *)containerBg
{
    if(!_containerBg){
        _containerBg = UIImageView.new;
        _containerBg.userInteractionEnabled = YES;
        _containerBg.image = [GCModuleService imageNamed:@"call_retention_bg"];
    }
    return _containerBg;
}

- (UIImageView *)headImgView
{
    if(!_headImgView){
        _headImgView = UIImageView.new;
        _headImgView.contentMode = UIViewContentModeScaleAspectFill;
        GCViewRadius(_headImgView, 6);
    }
    return _headImgView;
}

- (UILabel *)desLabel
{
    if(!_desLabel){
        _desLabel = UILabel.new;
        _desLabel.textColor = [UIColor colorWithHexString:@"#F44185"];
        _desLabel.numberOfLines = 0;
        _desLabel.textAlignment = NSTextAlignmentCenter;
        _desLabel.font = GCFont_Regular(13);
    }
    return _desLabel;
}



#pragma mark - actions

- (void)bottomActions:(UIButton *)button
{
    NSInteger index = button.tag - 100;
    if(self.btnHandler){
        self.btnHandler(index);
    }
}


#pragma mark - alert

+ (void)showAlertView:(void(^)(NSInteger index))handler
           withImgUrl:(NSString *)url
{
    QX9_GCCallRetentionAlertView_MY7 * alertV = [[QX9_GCCallRetentionAlertView_MY7 alloc] init];
    [alertV setImgUrl:url];
    
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:NO];
    
    MWAlerter *alert = [MWAlerter alertMaker:maker];
    // 关闭
    WeakSelf(alert);
    
    [alertV setBtnHandler:^(NSInteger index) {
        StrongSelf(alert);
        !handler ?: handler(index);
        [alert hide];
    }];

}
@end
