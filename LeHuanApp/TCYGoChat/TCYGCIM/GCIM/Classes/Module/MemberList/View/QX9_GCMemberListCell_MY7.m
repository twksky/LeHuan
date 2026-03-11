//
//  GCMemberListCell.m
//  GCIM
//
//  Created by HuanZheng on 2022/1/14.
//

#import "QX9_GCMemberListCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <SDWebImage/UIImageView+WebCache.h>
#import <GCPublic/QX9_GCSignView_MY7.h>

@interface QX9_GCMemberListCell_MY7()
//头像
@property (nonatomic, strong) UIImageView *iconView;
//贵族标识
@property (nonatomic, strong) UIImageView *nobleIconView;
//名字
@property (nonatomic, strong) UILabel *nameLabel;
//性别+年龄
@property (nonatomic, strong) QX9_GCSignView_MY7 *sexAgeView;
//魅力等级
@property (nonatomic, strong) QX9_GCSignView_MY7 *charmLevelView;
//内容描述
@property (nonatomic, strong) UILabel *descLabel;
//自己的标识
@property (nonatomic, strong) UILabel *isMeLabel;

@end

@implementation QX9_GCMemberListCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self.contentView addSubview:self.iconView];
        [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.top.mas_equalTo(9);
            make.bottom.mas_equalTo(-9);
            make.size.mas_equalTo(CGSizeMake(50, 50));
        }];
        [self.contentView addSubview:self.nameLabel];
        [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(9);
            make.left.equalTo(self.iconView.mas_right).offset(12);
            make.right.mas_lessThanOrEqualTo(-58);
            make.height.mas_equalTo(20);
        }];
        [self.contentView addSubview:self.nobleIconView];
        [self.nobleIconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(14, 14));
            make.left.equalTo(self.nameLabel.mas_right).offset(2);
            make.centerY.equalTo(self.nameLabel.mas_centerY);
        }];
        [self.contentView addSubview:self.sexAgeView];
        [self.sexAgeView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.nameLabel.mas_bottom).offset(0);
            make.left.equalTo(self.iconView.mas_right).offset(12);
        }];
        [self.contentView addSubview:self.charmLevelView];
        [self.charmLevelView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.nameLabel.mas_bottom).offset(0);
            make.left.equalTo(self.sexAgeView.mas_right).offset(5);
        }];
        [self.contentView addSubview:self.descLabel];
        [self.descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.sexAgeView.mas_bottom).offset(1);
            make.left.equalTo(self.iconView.mas_right).offset(12);
            make.right.mas_equalTo(-58);
        }];
        [self.contentView addSubview:self.isMeLabel];
        [self.isMeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(40, 26));
            make.right.mas_equalTo(-16);
            make.centerY.mas_equalTo(0);
        }];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)];
        [self.contentView addGestureRecognizer:tapGesture];
    }
    return self;
}

/// 根据item刷新cell
/// @param item item
- (void)reloadWithItem:(QX9_GCMemberListCellItem_MY7 *)item {
    _item = item;
    if (item.avatarUrl.length) {
        [self.iconView sd_setImageWithURL:[NSURL URLWithString:item.avatarUrl] placeholderImage:PlaceholderImage_UserAvatar];
    } else {
        self.iconView.image = PlaceholderImage_UserAvatar;
    }
    self.nameLabel.text = item.nickName;
    self.nameLabel.textColor = item.showRedName ? GCColor_Red : GCColor_Text1;
    if (item.nobleIconUrl.length) {
        [self.nobleIconView sd_setImageWithURL:[NSURL URLWithString:item.nobleIconUrl] placeholderImage:PlaceholderImage_Default];
        self.nobleIconView.hidden = NO;
    } else {
        self.nobleIconView.hidden = YES;
    }
    GCSignViewType ageType = item.isMan ? GCSignViewTypeAgeMale : GCSignViewTypeAgeFemale;
    [self.sexAgeView setDataWithType:ageType level:item.age iconUrl:@""];
    if (item.charmLevel > 0) {
        GCSignViewType charmType = item.isMan ? GCSignViewTypeRich : GCSignViewTypeFavorite;
        [self.charmLevelView setDataWithType:charmType level:@(item.charmLevel).stringValue iconUrl:@""];
        self.charmLevelView.hidden = NO;
    } else {
        self.charmLevelView.hidden = YES;
    }
    self.descLabel.text = [NSString stringWithFormat:@"今日贡献：%lld威望", item.prestige];
    self.descLabel.hidden = !item.showPrestige;
    self.isMeLabel.hidden = !item.isMe;
}

/// 点击事件
- (void)tapAction {
    self.contentView.backgroundColor = GCColor_Line;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.15 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        self.contentView.backgroundColor = UIColor.whiteColor;
    });
    !self.item.didSelectHandler ?: self.item.didSelectHandler();
}

#pragma mark -Getter

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.layer.masksToBounds = YES;
        _iconView.layer.cornerRadius = 8.f;
        _iconView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _iconView;
}

- (UIImageView *)nobleIconView {
    if (!_nobleIconView) {
        _nobleIconView = [[UIImageView alloc] init];
    }
    return _nobleIconView;
}

- (UILabel *)nameLabel {
    if (!_nameLabel) {
        _nameLabel = [[UILabel alloc] init];
        _nameLabel.font = GCFont_Regular(14);
        _nameLabel.textColor = GCColor_Text1;
        _nameLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _nameLabel;
}

- (QX9_GCSignView_MY7 *)sexAgeView {
    if (!_sexAgeView) {
        _sexAgeView = [[QX9_GCSignView_MY7 alloc] init];
    }
    return _sexAgeView;
}

- (QX9_GCSignView_MY7 *)charmLevelView {
    if (!_charmLevelView) {
        _charmLevelView = [[QX9_GCSignView_MY7 alloc] init];
    }
    return _charmLevelView;
}

- (UILabel *)descLabel {
    if (!_descLabel) {
        _descLabel = [[UILabel alloc] init];
        _descLabel.font = GCFont_Regular(11);
        _descLabel.textColor = GCColor_Text4;
        _descLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _descLabel;
}

- (UILabel *)isMeLabel {
    if (!_isMeLabel) {
        _isMeLabel = [[UILabel alloc] init];
        _isMeLabel.font = GCFont_Regular(12);
        _isMeLabel.textColor = GCColor_Text3;
        _isMeLabel.textAlignment = NSTextAlignmentCenter;
        _isMeLabel.backgroundColor = [UIColor colorWithHexString:@"#EEEEEF"];
        _isMeLabel.layer.cornerRadius = 13.f;
        _isMeLabel.layer.masksToBounds = YES;
        _isMeLabel.text = @"我";
    }
    return _isMeLabel;
}

@end
