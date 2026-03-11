//
//  QX9_GCIntimacyLovelyView_MY7.m
//  GCPublic
//
//  Created by Apple on 2023/11/29.
//

#import "QX9_GCIntimacyLovelyView_MY7.h"
#import <GCPublic/GCPublic.h>
@interface QX9_GCIntimacyLovelyView_MY7 ()

@property (nonatomic,strong)UIImageView *myselfImg;
@property (nonatomic, strong)UIImageView *otherImg;
@property (nonatomic, strong)UIImageView *lovelyImg;
@end

@implementation QX9_GCIntimacyLovelyView_MY7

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
    CGFloat imgH = 76;
    CGFloat viewH = imgH + 3;
    CGFloat viewWidth = imgH*2-8;
    
    self.backgroundColor = [UIColor clearColor];
    
    [self addSubview:self.otherImg];
    [self addSubview:self.myselfImg];
    [self addSubview:self.lovelyImg];
    
    [self.otherImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.left.equalTo(self.mas_centerX).offset(-4);
        make.height.width.equalTo(@(imgH));
    }];
    
    self.otherImg.layer.cornerRadius = imgH/2.0f;
    [self.myselfImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.right.equalTo(self.mas_centerX).offset(4);
        make.height.width.equalTo(@(imgH));
    }];
    
    self.myselfImg.layer.cornerRadius = imgH/2.0f;
    [self.lovelyImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.offset(0);
        make.centerX.equalTo(self.mas_centerX);
    }];
    
    self.frame = CGRectMake(0, 0, viewWidth, viewH);
    
}


- (void)updateUIWithMyselfUrl:(NSString *)myselfUrl
                     otherUrl:(NSString *)otherUrl
{
    [self.myselfImg sd_setImageWithURL:[NSURL URLWithString:[myselfUrl gc_imageUrlWithQuality:40]]];
    [self.otherImg sd_setImageWithURL:[NSURL URLWithString:[otherUrl gc_imageUrlWithQuality:40]]];
}

#pragma mark - getter

- (UIImageView *)lovelyImg
{
    if(!_lovelyImg){
        _lovelyImg = UIImageView.new;
        _lovelyImg.image = [GCModuleService imageNamed:@"intimacy_remind_love"];
        
    }
    return _lovelyImg;
}

- (UIImageView *)otherImg
{
    if(!_otherImg){
        _otherImg = UIImageView.new;
        _otherImg.clipsToBounds = YES;
        _otherImg.layer.borderColor = UIColor.whiteColor.CGColor;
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
        _myselfImg.layer.borderColor = UIColor.whiteColor.CGColor;
        _myselfImg.layer.borderWidth = 1.0f;
        _myselfImg.backgroundColor = UIColor.whiteColor;
    }
    return _myselfImg;
}

@end
