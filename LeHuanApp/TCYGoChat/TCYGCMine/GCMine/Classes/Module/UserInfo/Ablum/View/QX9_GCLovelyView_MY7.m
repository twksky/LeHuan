//
//  QX9_GCLovelyView_MY7.m
//  GCMine
//
//  Created by Apple on 2023/5/10.
//

#import "QX9_GCLovelyView_MY7.h"
#import <GCPublic/GCPublic.h>


@interface QX9_GCLovelyView_MY7 ()

@property (nonatomic, strong)UIImageView *lovelyImg;

@property (nonatomic, strong)UIImageView *otherImg;

@property (nonatomic, strong)UIImageView *myselfImg;

@property (nonatomic, strong)UILabel *levelLabel; // 等级

@end

@implementation QX9_GCLovelyView_MY7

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
    [self addSubview:self.lovelyImg];
    [self addSubview:self.otherImg];
    [self addSubview:self.myselfImg];
    [self.lovelyImg addSubview:self.levelLabel];
    
    CGFloat lovelyImgH = 84;
    CGFloat lovelyImgW = 152;
    float rate = lovelyImgW/458.0f;
    
    float rateH = lovelyImgH/252.0f;
    CGFloat imgH = 50;
    
    CGFloat leftWidth = rate *40;
    
    CGFloat viewWidth = lovelyImgW + imgH*2 -leftWidth*2;
    
    self.frame = CGRectMake(0, 8, viewWidth, lovelyImgH);
    
    
    UIView *superView = self;
    
    [self.lovelyImg mas_makeConstraints:^(MASConstraintMaker *make) {
        //make.top.equalTo(superView.mas_top);
        make.centerY.equalTo(superView.mas_centerY);
        make.centerX.equalTo(superView.mas_centerX);
        make.height.equalTo(@(lovelyImgH));
        make.width.equalTo(@(lovelyImgW));
    }];
    
    [self.levelLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.lovelyImg.mas_centerX);
        make.centerY.equalTo(self.lovelyImg.mas_centerY);
        make.height.equalTo(@(20));
    }];
    
    CGFloat centerY = 172*rateH;
    
    self.otherImg.layer.cornerRadius = imgH/2.0f;
    self.myselfImg.layer.cornerRadius = imgH/2.0f;
    [self.otherImg mas_makeConstraints:^(MASConstraintMaker *make) {
        //make.top.equalTo(superView.mas_top);
        make.centerY.equalTo(superView.mas_top).offset(centerY);
        make.right.equalTo(self.lovelyImg.mas_left).offset(leftWidth);
        make.height.width.equalTo(@(imgH));
    }];
    
    [self.myselfImg mas_makeConstraints:^(MASConstraintMaker *make) {
        //make.top.equalTo(superView.mas_top);
        make.centerY.equalTo(superView.mas_top).offset(centerY);
        make.left.equalTo(self.lovelyImg.mas_right).offset(-leftWidth);
        make.height.width.equalTo(@(imgH));
    }];

   // [self updateUIWithMyselfUrl:nil otherUrl:nil];
}


- (void)updateUIWithMyselfUrl:(NSString *)myselfUrl
                     otherUrl:(NSString *)otherUrl
                        level:(int32_t)level
{
    [self.myselfImg sd_setImageWithURL:[NSURL URLWithString:myselfUrl]];
    [self.otherImg sd_setImageWithURL:[NSURL URLWithString:otherUrl]];
    self.levelLabel.text = [NSString stringWithFormat:@"Lv.%@",@(level)];
    
}

#pragma mark - getter

- (UIImageView *)lovelyImg
{
    if(!_lovelyImg){
        _lovelyImg = UIImageView.new;
        _lovelyImg.image = [GCMineModuleService imageNamed:@"wechat_love"];
    }
    return _lovelyImg;
}

- (UIImageView *)otherImg
{
    if(!_otherImg){
        _otherImg = UIImageView.new;
        _otherImg.clipsToBounds = YES;
        _otherImg.layer.borderColor = GCColor_Main.CGColor;
        _otherImg.layer.borderWidth = 1.0f;
        _otherImg.backgroundColor = UIColor.whiteColor;
    }
    return _otherImg;
}

- (UIImageView *)myselfImg
{
    if(!_myselfImg){
        _myselfImg = UIImageView.new;
        _myselfImg.clipsToBounds = YES;
        _myselfImg.layer.borderColor = GCColor_Main.CGColor;
        _myselfImg.layer.borderWidth = 1.0f;
        _myselfImg.backgroundColor = UIColor.whiteColor;
    }
    return _myselfImg;
}

- (UILabel *)levelLabel
{
    if(!_levelLabel){
        _levelLabel = UILabel.new;
        _levelLabel.textColor = UIColor.whiteColor;
        _levelLabel.font = GCFont_Bold(20);
        _levelLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _levelLabel;
}

@end
