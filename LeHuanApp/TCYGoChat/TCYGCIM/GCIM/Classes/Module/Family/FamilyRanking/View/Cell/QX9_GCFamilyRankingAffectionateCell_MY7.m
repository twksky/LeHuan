//
//  GCFamilyRankingAffectionateCell.m
//  Pods
//
//  Created by HuanZheng on 2022/3/3.
//

#import "QX9_GCFamilyRankingAffectionateCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCFamilyRankingAffectionateCell_MY7 ()
//第一名图标
@property (nonatomic, strong) UIImageView *champView;
//头像1
@property (nonatomic, strong) UIImageView *avatarView;
//头像1
@property (nonatomic, strong) UIImageView *avatar2View;
//名次
@property (nonatomic, strong) UILabel *numberLabel;
//名字
@property (nonatomic, strong) UILabel *nameLabel;
//名字2
@property (nonatomic, strong) UILabel *name2Label;
//数值
@property (nonatomic, strong) UILabel *valueLabel;
//数字标题
@property (nonatomic, strong) UILabel *valueTitleLabel;
//第一名背景
@property (nonatomic, strong) CAGradientLayer *champBgLayer;
@end

@implementation QX9_GCFamilyRankingAffectionateCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self.contentView addSubview:self.champView];
        self.contentView.backgroundColor = UIColor.clearColor;
        [self.champView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.mas_equalTo(0);
            make.size.mas_equalTo(CGSizeMake(22, 16));
            make.left.mas_equalTo(13);
        }];
        [self.contentView addSubview:self.avatarView];
        [self.avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(40.5);
            make.size.mas_equalTo(CGSizeMake(39, 39));
            make.centerY.mas_equalTo(0);
        }];
        [self.contentView addSubview:self.avatar2View];
        [self.avatar2View mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(66.5);
            make.size.mas_equalTo(CGSizeMake(39, 39));
            make.centerY.mas_equalTo(0);
        }];
        [self.contentView addSubview:self.numberLabel];
        [self.numberLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.mas_equalTo(0);
            make.left.mas_equalTo(5);
            make.width.mas_equalTo(32);
        }];
        [self.contentView addSubview:self.nameLabel];
        [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.avatar2View.mas_right).offset(10);
            make.top.mas_equalTo(12);
            make.right.mas_lessThanOrEqualTo(-80);
            make.height.mas_equalTo(18);
        }];
        [self.contentView addSubview:self.name2Label];
        [self.name2Label mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.avatar2View.mas_right).offset(10);
            make.top.equalTo(self.nameLabel.mas_bottom).offset(0);
            make.right.mas_lessThanOrEqualTo(-80);
            make.height.mas_equalTo(18);
        }];
        [self.contentView addSubview:self.valueLabel];
        [self.valueLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(12);
            make.right.mas_equalTo(-16);
            make.height.mas_equalTo(18);
        }];
        [self.contentView addSubview:self.valueTitleLabel];
        [self.valueTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-16);
            make.height.mas_equalTo(18);
            make.top.equalTo(self.valueLabel.mas_bottom);
        }];
    }
    return self;
}

/// 刷新cell
- (void)reloadCellWithItem:(QX9_GCFamilyRankingAffectionateCellItem_MY7 *)item {
    _item = item;
    [self.avatarView sd_setImageWithURL:[NSURL URLWithString:NoneNullString(item.avatarUrl)] placeholderImage:PlaceholderImage_UserAvatar];
    [self.avatar2View sd_setImageWithURL:[NSURL URLWithString:NoneNullString(item.avatarUrl2)] placeholderImage:PlaceholderImage_UserAvatar];
    self.nameLabel.text = item.nickName;
    self.name2Label.text = item.nickName2;
    self.valueLabel.text = item.value;
    if (item.rank == 1) {
        [self.contentView.layer addSublayer:self.champBgLayer];
    } else {
        [self.champBgLayer removeFromSuperlayer];
    }
    self.champView.hidden = item.rank != 1;
    self.numberLabel.hidden = item.rank == 1;
    self.numberLabel.text = @(item.rank).stringValue;
}

#pragma mark - Getter

- (UIImageView *)champView {
    if (!_champView) {
        _champView = [[UIImageView alloc] init];
        _champView.image = [GCIMModuleService imageNamed:@"family_ranking_number_one"];
        _champView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _champView;
}

- (UIImageView *)avatarView {
    if (!_avatarView) {
        _avatarView = [[UIImageView alloc] init];
        _avatarView.contentMode = UIViewContentModeScaleAspectFill;
        _avatarView.layer.masksToBounds = YES;
        _avatarView.layer.cornerRadius = 19.5;
        _avatarView.layer.borderColor = UIColor.whiteColor.CGColor;
        _avatarView.layer.borderWidth = 1.5;
    }
    return _avatarView;
}

- (UIImageView *)avatar2View {
    if (!_avatar2View) {
        _avatar2View = [[UIImageView alloc] init];
        _avatar2View.contentMode = UIViewContentModeScaleAspectFill;
        _avatar2View.layer.masksToBounds = YES;
        _avatar2View.layer.cornerRadius = 19.5;
        _avatar2View.layer.borderColor = UIColor.whiteColor.CGColor;
        _avatar2View.layer.borderWidth = 1.5;
    }
    return _avatarView;
}

- (UILabel *)numberLabel {
    if (!_numberLabel) {
        _numberLabel = [[UILabel alloc] init];
        _numberLabel.font = GCFont_GilroyExtraBoldItalic(14);
        _numberLabel.textColor = GCColor_Text4;
        _numberLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _numberLabel;
}

- (UILabel *)nameLabel {
    if (!_nameLabel) {
        _nameLabel = [[UILabel alloc] init];
        _nameLabel.font = GCFont_Regular(12);
        _nameLabel.textColor = GCColor_Text1;
        _nameLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _nameLabel;
}

- (UILabel *)name2Label {
    if (!_name2Label) {
        _name2Label = [[UILabel alloc] init];
        _name2Label.font = GCFont_Regular(12);
        _name2Label.textColor = GCColor_Text1;
        _name2Label.textAlignment = NSTextAlignmentLeft;
    }
    return _name2Label;
}

- (UILabel *)valueLabel {
    if (!_valueLabel) {
        _valueLabel = [[UILabel alloc] init];
        _valueLabel.font = GCFont_GilroyRegular(12);
        _valueLabel.textColor = GCColor_Text1;
        _valueLabel.textAlignment = NSTextAlignmentRight;
    }
    return _valueLabel;
}

- (UILabel *)valueTitleLabel {
    if (!_valueTitleLabel) {
        _valueTitleLabel = [[UILabel alloc] init];
        _valueTitleLabel.font = GCFont_Regular(11);
        _valueTitleLabel.textColor = GCColor_Text4;
        _valueTitleLabel.textAlignment = NSTextAlignmentRight;
        _valueTitleLabel.text = @"亲密度";
    }
    return _valueTitleLabel;
}

- (CAGradientLayer *)champBgLayer {
    if (!_champBgLayer) {
        _champBgLayer = [[CAGradientLayer alloc] init];
        _champBgLayer.colors = @[(__bridge id)[UIColor colorWithHexString:@"#FFDF6F" alpha:0.3].CGColor, (__bridge id)[UIColor colorWithHexString:@"#FFDF6F" alpha:0.0].CGColor];
        _champBgLayer.startPoint = CGPointMake(0, 0);
        _champBgLayer.endPoint = CGPointMake(1, 0);
        _champBgLayer.frame = CGRectMake(0, 0, Screen_W, 60);
    }
    return _champBgLayer;
}

@end
