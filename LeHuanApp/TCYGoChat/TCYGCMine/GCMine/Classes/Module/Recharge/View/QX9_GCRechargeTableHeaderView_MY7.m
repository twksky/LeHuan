//
//  GCRechargeTableHeaderView.m
//  GCMine
//
//  Created by HuanZheng on 2022/5/11.
//

#import "QX9_GCRechargeTableHeaderView_MY7.h"
#import <GCPublic/GCPublic.h>

@implementation QX9_GCRechargeTableHeaderView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews {
    
    UIView *bgView = [UIView new];
    bgView.backgroundColor = UIColor.whiteColor;
    bgView.layer.masksToBounds = YES;
    bgView.layer.cornerRadius = 8.f;
    [self addSubview:bgView];
    [bgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.right.offset(-16);
        make.height.mas_equalTo(30);
        make.top.mas_equalTo(10);
    }];
    
    UILabel *label = [UILabel new];
    label.textColor = GCColor_Text4;
    label.text = @"充值金币余额:";
    label.font = GCFont_Regular(12);
    [bgView addSubview:label];
    [label mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(12);
        make.centerY.offset(0);
    }];
    
    UIImageView *coinIcon = [UIImageView new];
    coinIcon.image = [GCMineModuleService imageNamed:@"icon_coin_14x14"];
    [bgView addSubview:coinIcon];
    [coinIcon mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.left.equalTo(label.mas_right).offset(2);
        make.width.height.mas_offset(14);
    }];
    
    self.balanceLab = [UILabel new];
    self.balanceLab.textColor = GCColor_Text1;
    self.balanceLab.font = GCFont_GilroyBold(12);
    [bgView addSubview:self.balanceLab];
    [self.balanceLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.left.equalTo(coinIcon.mas_right).offset(2);
    }];

    
    UILabel *labelFake = [UILabel new];
    labelFake.textColor = GCColor_Text4;
    labelFake.text = @"赠送金币余额:";
    labelFake.font = GCFont_Regular(12);
    [bgView addSubview:labelFake];
    [labelFake mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.balanceLab.mas_right).offset(20);
        make.centerY.offset(0);
    }];
    
    
    UIImageView *coinIconFake = [UIImageView new];
    coinIconFake.image = [GCMineModuleService imageNamed:@"icon_coin_14x14"];
    [bgView addSubview:coinIconFake];
    [coinIconFake mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.left.equalTo(labelFake.mas_right).offset(2);
        make.width.height.mas_offset(14);
    }];
    
    self.fakeBalanceLab = [UILabel new];
    self.fakeBalanceLab.textColor = GCColor_Text1;
    self.fakeBalanceLab.font = GCFont_GilroyBold(12);
    [bgView addSubview:self.fakeBalanceLab];
    [self.fakeBalanceLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.left.equalTo(coinIconFake.mas_right).offset(2);
        make.right.mas_lessThanOrEqualTo(-20);
    }];

}

@end
