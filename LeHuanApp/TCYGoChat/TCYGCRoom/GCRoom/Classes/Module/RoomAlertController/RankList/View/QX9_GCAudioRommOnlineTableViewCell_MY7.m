//
//  GCAudioRommOnlineTableViewCell.m
//  Pods
//
//  Created by HuanZheng on 2022/4/6.
//

#import "QX9_GCAudioRommOnlineTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/QX9_GCSignView_MY7.h>

@interface QX9_GCAudioRommOnlineTableViewCell_MY7 ()
//头像
@property (nonatomic, strong) UIImageView *avatarView;
//名字
@property (nonatomic, strong) UILabel *nameLabel;
//性别+年龄
@property (nonatomic, strong) QX9_GCSignView_MY7 *sexAgeView;
//魅力
@property (nonatomic, strong) QX9_GCSignView_MY7 *charmView;
//贵族
@property (nonatomic, strong) UIImageView *nobleView;
@end

@implementation QX9_GCAudioRommOnlineTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = UIColor.clearColor;
        [self.contentView addSubview:self.avatarView];
        [self.avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.size.mas_equalTo(CGSizeMake(32, 32));
            make.centerY.mas_equalTo(0);
        }];
        [self.contentView addSubview:self.nameLabel];
        [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.avatarView.mas_right).offset(10);
            make.top.mas_equalTo(6);
            make.right.mas_lessThanOrEqualTo(-70);
            make.height.mas_equalTo(18);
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
- (void)reloadCellWithItem:(QX9_GCAudioRoomOnlineTableViewCellItem_MY7 *)item {
    _item = item;
    [self.avatarView sd_setImageWithURL:[NSURL URLWithString:NoneNullString(item.avatarUrl)] placeholderImage:PlaceholderImage_UserAvatar];
    self.nameLabel.text = item.nickName;
    [self.sexAgeView setDataWithType:item.isMan ? GCSignViewTypeAgeMale : GCSignViewTypeAgeFemale level:item.age iconUrl:@""];
    [self.nobleView sd_setImageWithURL:[NSURL URLWithString:NoneNullString(item.nobleIconUrl)] placeholderImage:nil];
    [self.charmView setDataWithType:item.isMan ? GCSignViewTypeRich : GCSignViewTypeFavorite level:item.level iconUrl:@""];
}

/// 点击事件
- (void)tapAction {
    !self.item ?: self.item.didSelectHandler(self.item.userId);
}

#pragma mark - Getter

- (UIImageView *)avatarView {
    if (!_avatarView) {
        _avatarView = [[UIImageView alloc] init];
        _avatarView.contentMode = UIViewContentModeScaleAspectFill;
        _avatarView.layer.masksToBounds = YES;
        _avatarView.layer.cornerRadius = 16;
    }
    return _avatarView;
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

@end
