//
//  QX9_GCAngelDoubleCircle_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/5/10.
//

#import "QX9_GCAngelDoubleCircleView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCAngelDoubleCircleView_MY7 ()

@property (nonatomic, strong)UIImageView *circleImg;
@property (nonatomic, strong)UIImageView *tagImg;
@property (nonatomic, strong)UIImageView *guardianImg; // 守护者
@property (nonatomic, strong)UIImageView *userImg; // 被守护者

// 是否有守护天使
@property (nonatomic, assign)BOOL hasAngle;

// 毛玻璃效果
@property (nonatomic, strong)UIVisualEffectView *effectView;

@end

@implementation QX9_GCAngelDoubleCircleView_MY7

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
    self.backgroundColor = UIColor.clearColor;
    
    CGFloat bgH = 87;
    CGFloat bgW = 212;
    
    CGFloat rateH = bgH/261.0f;
    CGFloat rateW = bgW/638.0f;
    
    self.frame = CGRectMake(0, 0, bgW, bgH);
    
    [self addSubview:self.circleImg];
    [self addSubview:self.userImg];
    [self addSubview:self.guardianImg];
    [self addSubview:self.tagImg];
    
    UIView *container = self;
    [self.circleImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(container.mas_centerY);
        make.centerX.equalTo(container.mas_centerX);
        make.height.equalTo(@(bgH));
        make.width.equalTo(@(bgW));
    }];
    
    CGFloat imgCenterY = rateH*148;
    CGFloat imgH = 170*rateH;
    
    CGFloat userImgCenterX = rateW * 246;
    self.userImg.layer.cornerRadius = imgH/2.0f;
    
    CGFloat userImgCenterXY = rateW * 383;
    [self.userImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(container.mas_top).offset(imgCenterY);
        make.centerX.equalTo(container.mas_left).offset(userImgCenterXY);
        make.height.width.equalTo(@(imgH));
    }];
    
   
    self.guardianImg.layer.cornerRadius = imgH/2.0f;
    [self.guardianImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(container.mas_top).offset(imgCenterY);
        make.centerX.equalTo(container.mas_left).offset(userImgCenterX);
        make.height.width.equalTo(@(imgH));
    }];
    
    CGFloat tagBottomY = 16*rateH;
    
    [self.tagImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(container.mas_bottom).offset(-tagBottomY);
        make.centerX.equalTo(container.mas_centerX);
        make.width.equalTo(@(70));
        make.height.equalTo(@(24));
    }];
   // [self updateViewWith:NO guardianUrl:nil userImgUrl:nil];
}

- (void)updateViewWith:(BOOL)hasAngle
           guardianUrl:(NSString *)url
            userImgUrl:(NSString *)userUrl
{
   
    if(hasAngle){
        [self.guardianImg sd_setImageWithURL:[NSURL URLWithString:[url gc_imageUrlWithQuality:40]]];
        self.tagImg.image = [GCMineModuleService imageNamed:@"angel_guard"];
    }else{
        self.guardianImg.image = [GCMineModuleService imageNamed:@"angel_none"];
        self.tagImg.image = [GCMineModuleService imageNamed:@"angel_become"];
    }
    
    [self.userImg sd_setImageWithURL:[NSURL URLWithString:[userUrl gc_imageUrlWithQuality:40]]];
}

- (void)hiddenGuiderUser:(BOOL)hidden
{
    self.effectView.hidden = hidden;
    
}

#pragma mark -getter

- (UIImageView *)circleImg
{
    if(!_circleImg){
        _circleImg = UIImageView.new;
        _circleImg.image = [GCMineModuleService imageNamed:@"angel_double_circle"];
    }
    return _circleImg;
}

- (UIImageView *)tagImg
{
    if(!_tagImg){
        _tagImg = UIImageView.new;
        //_tagImg.image = [GCMineModuleService imageNamed:@"angel_double_circle"];
    }
    return _tagImg;
}

- (UIImageView *)guardianImg
{
    if(!_guardianImg){
        _guardianImg = UIImageView.new;
        _guardianImg.clipsToBounds = YES;
        _guardianImg.contentMode = UIViewContentModeScaleAspectFill;
        //_tagImg.image = [GCMineModuleService imageNamed:@"angel_double_circle"];
    }
    return _guardianImg;
}

- (UIImageView *)userImg
{
    if(!_userImg){
        _userImg = UIImageView.new;
        _userImg.clipsToBounds = YES;
        _userImg.contentMode = UIViewContentModeScaleAspectFill;
        //_tagImg.image = [GCMineModuleService imageNamed:@"angel_double_circle"];
    }
    return _userImg;
}

- (UIVisualEffectView *)effectView
{
    if(!_effectView){
        _effectView =  [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect mwui_effectWithBlurRadius:10]];
        //_effectView.frame = CGRectMake(0, 0, <#CGFloat width#>, <#CGFloat height#>);
        //_effectView.backgroundColor = UIColor.redColor;
        //_effectView.hidden = YES;
        [self.guardianImg addSubview:_effectView];
        
        CGFloat realImgH = 80;
        CGFloat bgH = 90;
        CGFloat bgW = bgH*1.5;
        CGFloat rateH = bgH/110;
        CGFloat rateW = bgW/167;
        CGFloat imgH = realImgH*rateH;
        
        [_effectView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.top.equalTo(@(0));
            make.height.width.equalTo(@(imgH));
        }];
        
    }
    return _effectView;
}

@end
