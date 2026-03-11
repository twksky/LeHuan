//
//  GCVipTopBgCell.m
//  AFBrowser
//
//  Created by Apple on 2023/4/6.
//

#import "QX9_GCVipTopBgCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import "UIView+SDCorner.h"
#import "MWCache+MemoryAndDisk.h"

@interface QX9_GCVipTopBgCell_MY7 ()

@property (nonatomic ,assign)CGFloat height;
@property (nonatomic, assign)CGFloat rate_H;
@property (nonatomic, assign)CGFloat rate_W;

@property (nonatomic, strong)UIImageView *iconImg;
@property (nonatomic, strong)UIImageView *bgImg;
@property (nonatomic, strong)UIImageView *diamodImg;




@property (nonatomic, strong)UILabel *nickNameLabel;
@property (nonatomic, strong)UILabel *desLabel;

@property (nonatomic, strong)UIView *tipsView;
@property (nonatomic, strong)UIImageView *tipsImgView;




@end

@implementation QX9_GCVipTopBgCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        [self configSubViews];
    }
    return self;
}

- (void)configSubViews
{
    self.rate_H = (float)(Screen_H/1200.0f);
    self.rate_W = (float)(Screen_W/540.0f);
    
    
    UIImage *image = [GCMineModuleService imageNamed:@"vip_top_bg"];
    //float rate =  image.size.height/image.size.width;
    
    
    //CGFloat height = Screen_W *rate;
    
    UIView *superView = self.contentView;
    
    self.bgImg.contentMode = UIViewContentModeScaleAspectFill;
    self.bgImg.userInteractionEnabled = YES;
    self.bgImg.clipsToBounds = YES;
    self.bgImg.image =  image;
    [superView addSubview:self.bgImg];
//    [bgImg mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(superView.mas_top);
//        make.left.equalTo(superView.mas_left);
//        make.right.equalTo(superView.mas_right);
//        make.bottom.equalTo(superView.mas_bottom).offset(-10);
//        //make.height.equalTo(@(height));
//    }];
    
    CGFloat diamodY = self.rate_H * 70 + StatusBar_H;
    CGFloat diamodW = self.rate_W * 175;
    CGFloat diamodH = diamodW*0.92;
    
    self.diamodImg.image = [GCMineModuleService imageNamed:@"vip_diamond"];
    [superView addSubview:self.diamodImg];
    [self.diamodImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(superView.mas_top).offset(diamodY);
        make.right.equalTo(superView.mas_right).offset(0);
        make.height.equalTo(@(diamodH));
        make.width.equalTo(@(diamodW));
    }];
    
    
    // 用户信息
    
    CGFloat iconImgH = 70*self.rate_W;
    
    
    [superView addSubview:self.iconImg];
    self.iconImg.layer.cornerRadius = iconImgH/2.0f;
    self.iconImg.clipsToBounds = YES;
   // self.iconImg.backgroundColor = [UIColor redColor];
    
    [self.iconImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.diamodImg.mas_centerY).offset(-10);
      //  make.top.equalTo(superView.mas_top).offset(60);
        make.left.equalTo(superView.mas_left).offset(16);
        make.height.width.equalTo(@(iconImgH));
    }];
    
    [superView addSubview:self.nickNameLabel];
    [superView addSubview:self.desLabel];
    
    [self.nickNameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.iconImg.mas_centerY).offset(-5);
        make.left.equalTo(self.iconImg.mas_right).offset(10);
        make.right.equalTo(self.diamodImg.mas_right).offset(-10);
        make.height.equalTo(@(15));
    }];
    
    [self.desLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.iconImg.mas_centerY).offset(5);
        make.left.equalTo(self.iconImg.mas_right).offset(10);
        make.right.equalTo(self.diamodImg.mas_right).offset(-10);
        make.height.equalTo(@(14));
    }];
    
    

    CGFloat tipsY = 30;
    CGFloat diamondMaxY = diamodY + diamodH;
    CGFloat tipsViewY = diamondMaxY - tipsY;
    
    CGFloat tipsViewH = 60;
    
    self.tipsView.backgroundColor = UIColor.whiteColor;
    self.tipsView.frame = CGRectMake(0, 0, Screen_W, tipsViewH);
    [superView addSubview:self.tipsView];
    
    [self.tipsView viewTopCornerRadius:16 borderColor:nil];
    
    [self.tipsView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.diamodImg.mas_bottom).offset(-tipsY);
        make.left.equalTo(superView.mas_left).offset(0);
        make.right.equalTo(superView.mas_right).offset(0);
        make.height.equalTo(@(tipsViewH));
    }];
    
   
    [self.tipsView  addSubview:self.tipsImgView];
    self.tipsImgView .image = [GCMineModuleService imageNamed:@"vip_open_tips"];
    [self.tipsImgView  mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self.tipsView);
    }];
    
    self.height = tipsViewY + tipsViewH;
    
    [self.bgImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(superView.mas_top);
        make.left.equalTo(superView.mas_left);
        make.right.equalTo(superView.mas_right);
       // make.bottom.equalTo(superView.mas_bottom).offset(-10);
        make.height.equalTo(@(self.height));
    }];
    
    //[self updateCellInfo];
}


- (void)updateCellInfo
{
    GCUserModel *userModel = MWCache.user;
    
    [self.iconImg sd_setImageWithURL:[NSURL URLWithString:userModel.avatar]];
    self.nickNameLabel.text = userModel.nickname;
    
    
    if([userModel.vip isVip]){
        NSString *expire = [NSDate stringYMDFromTimeInterval:userModel.vip.expire*1000];
        
        self.desLabel.text = [NSString stringWithFormat:@"有效期至%@",expire];
        self.nickNameLabel.textColor = GCColor_Main;
       
    }else{
        self.desLabel.text = @"未开通至尊VIP";
        self.nickNameLabel.textColor = [UIColor colorWithHexString:@"#e6e2df"];
       
    }
   
}

#pragma mark - getter

- (UIImageView *)bgImg
{
    if(!_bgImg){
        _bgImg = UIImageView.new;
    }
    return _bgImg;
}

- (UIImageView *)diamodImg
{
    if(!_diamodImg){
        _diamodImg = UIImageView.new;
    }
    return _diamodImg;
}

- (UIImageView *)iconImg
{
    if(!_iconImg){
        _iconImg = UIImageView.new;
    }
    return _iconImg;
}

- (UIImageView *)tipsImgView
{
    if(!_tipsImgView){
        _tipsImgView = UIImageView.new;
    }
    return _tipsImgView;
}

- (UIView *)tipsView
{
    if(!_tipsView){
        _tipsView = UIView.new;
    }
    return _tipsView;
}

- (UILabel *)nickNameLabel
{
    if(!_nickNameLabel){
        _nickNameLabel = UILabel.new;
        _nickNameLabel.font = GCFont(14);
        _nickNameLabel.textColor = [UIColor colorWithHexString:@"#e6e2df"];
    }
    return _nickNameLabel;
}


- (UILabel *)desLabel
{
    if(!_desLabel){
        _desLabel = UILabel.new;
        _desLabel.font = GCFont(12);
        _desLabel.textColor = [UIColor colorWithHexString:@"#a6a19d"];
    }
    return _desLabel;
}



#pragma mark - public

- (CGFloat)cellHeight
{
    return _height;
}

@end
