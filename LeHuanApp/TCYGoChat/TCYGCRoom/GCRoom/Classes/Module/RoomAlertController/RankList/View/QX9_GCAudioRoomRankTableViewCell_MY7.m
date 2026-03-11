//
//  GCAudioRoomRankTableViewCell.m
//  Pods
//
//  Created by HuanZheng on 2022/4/6.
//

#import "QX9_GCAudioRoomRankTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/QX9_GCSignView_MY7.h>

@interface QX9_GCAudioRoomRankTableViewCell_MY7 ()
//第一名图标
@property (nonatomic, strong) UIImageView *champView;
//头像
@property (nonatomic, strong) UIImageView *avatarView;
//名次
@property (nonatomic, strong) UILabel *numberLabel;
//名字
@property (nonatomic, strong) UILabel *nameLabel;
//数值
@property (nonatomic, strong) UILabel *valueLabel;
//性别+年龄
@property (nonatomic, strong) QX9_GCSignView_MY7 *sexAgeView;
//魅力
@property (nonatomic, strong) QX9_GCSignView_MY7 *charmView;
//贵族
@property (nonatomic, strong) UIImageView *nobleView;
//第一名背景
@property (nonatomic, strong) CAGradientLayer *champBgLayer;
@end

@implementation QX9_GCAudioRoomRankTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = UIColor.clearColor;
        [self.contentView addSubview:self.champView];
        [self.champView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.mas_equalTo(0);
            make.size.mas_equalTo(CGSizeMake(22, 16));
            make.left.mas_equalTo(16);
        }];
        [self.contentView addSubview:self.avatarView];
        [self.avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(48);
            make.size.mas_equalTo(CGSizeMake(32, 32));
            make.centerY.mas_equalTo(0);
        }];
        [self.contentView addSubview:self.numberLabel];
        [self.numberLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.mas_equalTo(0);
            make.left.mas_equalTo(5);
            make.width.mas_equalTo(38);
        }];
        [self.contentView addSubview:self.nameLabel];
        [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.avatarView.mas_right).offset(10);
            make.top.mas_equalTo(6);
            make.right.mas_lessThanOrEqualTo(-70);
            make.height.mas_equalTo(18);
        }];
        [self.contentView addSubview:self.valueLabel];
        [self.valueLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-16);
            make.height.mas_equalTo(18);
            make.centerY.mas_equalTo(0);
        }];
        [self.contentView addSubview:self.sexAgeView];
        [self.sexAgeView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nameLabel.mas_left);
            make.top.equalTo(self.nameLabel.mas_bottom).offset(2);
        }];
        [self.contentView addSubview:self.charmView];
        [self.charmView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.sexAgeView.mas_right).offset(4);
            make.centerY.equalTo(self.sexAgeView.mas_centerY);
        }];
        [self.contentView addSubview:self.nobleView];
        [self.nobleView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(14, 14));
            make.left.equalTo(self.charmView.mas_right).offset(4);
            make.centerY.equalTo(self.sexAgeView.mas_centerY);
        }];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)];
        [self.contentView addGestureRecognizer:tapGesture];
    }
    return self;
}

/// 刷新
- (void)reloadCellWithItem:(QX9_GCAudioRoomRankTableViewCellItem_MY7 *)item {
    _item = item;
    [self.avatarView sd_setImageWithURL:[NSURL URLWithString:NoneNullString(item.avatarUrl)] placeholderImage:PlaceholderImage_UserAvatar];
    self.champView.hidden = item.rank != 1;
    self.numberLabel.hidden = item.rank == 1;
    self.numberLabel.text = @(item.rank).stringValue;
    self.nameLabel.text = item.nickName;
    self.valueLabel.text = item.value;
    [self.sexAgeView setDataWithType:item.isMan ? GCSignViewTypeAgeMale : GCSignViewTypeAgeFemale level:item.age iconUrl:@""];
    [self.nobleView sd_setImageWithURL:[NSURL URLWithString:NoneNullString(item.nobleIconUrl)] placeholderImage:nil];
    [self.charmView setDataWithType:item.isMan ?  GCSignViewTypeRich : GCSignViewTypeFavorite level:item.level iconUrl:@""];
    if (item.rank == 1) {
        [self.contentView.layer addSublayer:self.champBgLayer];
    } else {
        [self.champBgLayer removeFromSuperlayer];
        if (item.rank == 2) {
            self.numberLabel.textColor = [UIColor colorWithHexString:@"#ACCDFF"];
        } else if (item.rank == 3) {
            self.numberLabel.textColor = [UIColor colorWithHexString:@"#C3B2A9"];
        } else {
            self.numberLabel.textColor = GCColor_Text4;
        }
    }
}

/// 点击事件
- (void)tapAction {
    !self.item ?: self.item.didSelectHandler(self.item.userId);
}

#pragma mark - Getter

- (UIImageView *)champView {
    if (!_champView) {
        _champView = [[UIImageView alloc] init];
        _champView.image = [GCRoomModuleService imageNamed:@"room_rank_number_one"];
        _champView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _champView;
}

- (UIImageView *)avatarView {
    if (!_avatarView) {
        _avatarView = [[UIImageView alloc] init];
        _avatarView.contentMode = UIViewContentModeScaleAspectFill;
        _avatarView.layer.masksToBounds = YES;
        _avatarView.layer.cornerRadius = 16;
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

- (UILabel *)valueLabel {
    if (!_valueLabel) {
        _valueLabel = [[UILabel alloc] init];
        _valueLabel.font = GCFont_GilroyRegular(14);
        _valueLabel.textColor = GCColor_Text1;
        _valueLabel.textAlignment = NSTextAlignmentRight;
    }
    return _valueLabel;
}

- (QX9_GCSignView_MY7 *)sexAgeView {
    if (!_sexAgeView) {
        _sexAgeView = [[QX9_GCSignView_MY7 alloc] init];
    }
    return _sexAgeView;
}

- (QX9_GCSignView_MY7 *)charmView {
    if (!_charmView) {
        _charmView = [[QX9_GCSignView_MY7 alloc] init];
    }
    return _charmView;
}

- (UIImageView *)nobleView {
    if (!_nobleView) {
        _nobleView = [[UIImageView alloc] init];
        _nobleView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _nobleView;
}

- (CAGradientLayer *)champBgLayer {
    if (!_champBgLayer) {
        _champBgLayer = [[CAGradientLayer alloc] init];
        _champBgLayer.colors = @[(__bridge id)[UIColor colorWithHexString:@"#FFDF6F" alpha:0.3].CGColor, (__bridge id)[UIColor colorWithHexString:@"#FFDF6F" alpha:0.0].CGColor];
        _champBgLayer.startPoint = CGPointMake(0, 0);
        _champBgLayer.endPoint = CGPointMake(1, 0);
        _champBgLayer.frame = CGRectMake(0, 0, Screen_W, 44);
    }
    return _champBgLayer;
}

@end
