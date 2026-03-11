//
//  QX9_GCTVWallRollCell_MY7.m
//  GCHome
//
//  Created by Apple on 2024/2/26.
//

#import "QX9_GCTVWallRollCell_MY7.h"
#import "GCPublic.h"
#import "QX9_GCTVWallModel_MY7.h"
#import "AttributedStringCommon.h"

@interface QX9_GCTVWallRollCell_MY7 ()

@property (nonatomic, strong)UIImageView *tvIconImgV;

@property (nonatomic, strong)UILabel *nameLabel;

@property (nonatomic, strong)UILabel *giftLabel;

@property (nonatomic, strong)UIImageView *giftIconImgV;


@end

@implementation QX9_GCTVWallRollCell_MY7

- (instancetype)initWithReuseIdentifier:(NSString *)reuseIdentifier
{
    self = [super initWithReuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        self.contentView.backgroundColor = [UIColor clearColor];
        [self setupUI];
    }
    return self;
}

- (void)setupUI
{
    [self.contentView addSubview:self.tvIconImgV];
    [self.contentView addSubview:self.nameLabel];
    [self.contentView addSubview:self.giftLabel];
    [self.contentView addSubview:self.giftIconImgV];
    
    [self.tvIconImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        
        make.centerY.equalTo(self.contentView.mas_centerY);
        make.left.offset(0);
        
       // make.width.height.equalTo(@(44));
        make.width.equalTo(@(30));
        make.height.equalTo(@(30));
    }];
    
    [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.contentView.mas_centerY);
        make.left.equalTo(self.tvIconImgV.mas_right).offset(7);
    }];
    
    [self.giftLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.contentView.mas_centerY);
        make.left.equalTo(self.nameLabel.mas_right).offset(3);
    }];
    
    [self.giftIconImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.contentView.mas_centerY);
        make.left.equalTo(self.giftLabel.mas_right).offset(9);
        make.width.height.equalTo(@(22));
    }];
    
}


#pragma mark - getter

- (UIImageView *)tvIconImgV
{
    if (!_tvIconImgV) {
        _tvIconImgV = UIImageView.new;
        //_tvIconImgV.contentMode = UIViewContentModeScaleAspectFit;
        _tvIconImgV.image = [UIImage imageNamed:@"home_tv_wall_icon"];
        
    }
    return _tvIconImgV;
}



- (UILabel *)nameLabel
{
    if (!_nameLabel) {
        _nameLabel = UILabel.new;
        _nameLabel.font = Fnt(12);
        _nameLabel.textColor = Color(@"#4F4F4F");
    }
    return _nameLabel;
}

- (UILabel *)giftLabel
{
    if (!_giftLabel) {
        _giftLabel = UILabel.new;
        _giftLabel.font = Fnt(12);
        _giftLabel.textColor = Color(@"#FF3737");
    }
    return _giftLabel;
}


- (UIImageView *)giftIconImgV
{
    if (!_giftIconImgV) {
        _giftIconImgV = UIImageView.new;
        _giftIconImgV.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _giftIconImgV;
}

- (void)updateCellWithItem:(QX9_GCTVWallItem_MY7 *)item
{
   
    
    NSString *originName = item.originName ?: @"";
    NSString *targetName = item.targetName ?: @"";
    if (item.type == 0) {
        // 礼物
        self.nameLabel.text = [NSString stringWithFormat:@"%@赠送%@",originName,targetName];
       // self.nameLabel.attributedText = [self giftAs:originName targetName:targetName];
        
        self.giftLabel.text = [NSString stringWithFormat:@"%@个%@",@(item.productNum).stringValue,item.productName];
        [self.giftIconImgV sd_setImageWithURL:[NSURL URLWithString:item.productPic] placeholderImage:nil];
        
        self.giftLabel.textColor = Color(@"#3485FF");
    }else if(item.type == 1){
        // 充值
        
       // [self.giftIconImgV sd_setImageWithURL:[NSURL URLWithString:item.productPic] placeholderImage:nil];
        self.nameLabel.text = [NSString stringWithFormat:@"%@充值了",originName];
        
        //self.nameLabel.attributedText = [self rechargeAs:originName];
        self.giftLabel.text = [NSString stringWithFormat:@"%@元",@(item.productNum)];
        self.giftLabel.textColor = GCColor_Red;
        self.giftIconImgV.image = [UIImage imageNamed:@"icon_coin_24x24"];
    }else{
        
    }
    
}


- (NSMutableAttributedString *)giftAs:(NSString *)originName targetName:(NSString *)targetName
{
    NSMutableAttributedString *as = [AttributedStringCommon textAttributedString:originName font:Fnt(10) textColor:Color(@"#000000") scale:NO];
    NSMutableAttributedString *as2 = [AttributedStringCommon textAttributedString:@"赠送" font:Fnt(10) textColor:Color(@"#666666") scale:NO];
    NSMutableAttributedString *as3 = [AttributedStringCommon textAttributedString:targetName font:Fnt(10) textColor:Color(@"#000000") scale:NO];
    [as appendAttributedString:as2];
    [as appendAttributedString:as3];
    
    return as;
    
    
}

- (NSMutableAttributedString *)rechargeAs:(NSString *)originName
{
    NSMutableAttributedString *as = [AttributedStringCommon textAttributedString:originName font:Fnt(10) textColor:Color(@"#000000") scale:NO];
    NSMutableAttributedString *as2 = [AttributedStringCommon textAttributedString:@"充值了" font:Fnt(10) textColor:Color(@"#666666") scale:NO];
   
    [as appendAttributedString:as2];
   
    
    return as;
    
    
}

@end
