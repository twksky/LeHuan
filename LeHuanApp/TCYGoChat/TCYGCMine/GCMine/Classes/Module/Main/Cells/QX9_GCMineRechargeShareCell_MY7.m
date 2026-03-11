//
//  QX9_GCMineRechargeShareCell_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/11/1.
//

#import "QX9_GCMineRechargeShareCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCMineRechargeShareCell_MY7 ()

@property (nonatomic,strong)UILabel *rechargeDesLb;
@property (nonatomic,strong)UILabel *shareDesLb;

@end

@implementation QX9_GCMineRechargeShareCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.contentView.backgroundColor = [UIColor whiteColor];
        self.backgroundColor = [UIColor whiteColor];
        [self setUI];
        
    }
    return self;
}

- (void)setUI
{
    
    CGFloat topY = 10;
    CGFloat titleH = 58;
    if(Screen_W == 320){
        titleH = 50;
    }
    CGFloat titleW = titleH * 2.6;
    

    
    UIImageView *rechargeImgView = UIImageView.new;
    [self.contentView addSubview:rechargeImgView];
    [rechargeImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(topY);
        make.right.equalTo(self.contentView.mas_centerX).offset(-15);
        make.height.equalTo(@(titleH));
        make.width.equalTo(@(titleW));
    }];
    rechargeImgView.userInteractionEnabled = YES;
    rechargeImgView.image = [GCMineModuleService imageNamed:@"mmine_bags"];
    [self configItems:rechargeImgView];
    
    UILabel *rechargeTitleLb = (UILabel *)[rechargeImgView viewWithTag:100];
    rechargeTitleLb.text = @"收益";
    self.rechargeDesLb = (UILabel *)[rechargeImgView viewWithTag:101];
    
    
    UIImageView *shareImgView = UIImageView.new;
    [self.contentView addSubview:shareImgView];
    shareImgView.userInteractionEnabled = YES;
    
    [shareImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(topY);
        make.left.equalTo(self.contentView.mas_centerX).offset(15);
        make.height.equalTo(@(titleH));
        make.width.equalTo(@(titleW));
    }];
    shareImgView.image = [GCMineModuleService imageNamed:@"mmine_share"];
    [self configItems:shareImgView];
    
    UILabel *shareTitleLb = (UILabel *)[shareImgView viewWithTag:100];
    shareTitleLb.text = @"分享";
    self.shareDesLb = (UILabel *)[shareImgView viewWithTag:101];
    
    [self updateCell];

}


- (void)configItems:(UIView *)container
{
    UILabel *titleLabel = UILabel.new;
    titleLabel.font = GCFont_Bold(16);
    titleLabel.textColor = [UIColor whiteColor];
    titleLabel.tag = 100;
    [container addSubview:titleLabel];
    
    UILabel *desLabel = UILabel.new;
    desLabel.font = GCFont_Medium(12);
    desLabel.textColor = [UIColor whiteColor];
    [container addSubview:desLabel];
    desLabel.tag = 101;
    
    [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(container.mas_centerY).offset(-2);
        make.left.equalTo(container.mas_left).offset(10);
        make.height.equalTo(@(16));
    }];
    
    [desLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(container.mas_centerY).offset(3);
        make.left.equalTo(container.mas_left).offset(10);
        make.height.equalTo(@(11));
    }];
    
}


- (void)updateCell
{
    self.rechargeDesLb.text = @"0";
    self.shareDesLb.text = @"已邀请0人";
}

@end
