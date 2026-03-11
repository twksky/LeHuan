//
//  GCRoomOnMicRequestTableViewCell.m
//  Pods
//
//  Created by HuanZheng on 2022/6/22.
//

#import "QX9_GCRoomOnMicRequestTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/QX9_GCSignView_MY7.h>

@interface QX9_GCRoomOnMicRequestTableViewCell_MY7()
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
//取消按钮
@property (nonatomic, strong) UIButton *cancelBtn;
//同意按钮
@property (nonatomic, strong) UIButton *acceptBtn;
//拒绝按钮
@property (nonatomic, strong) UIButton *refuseBtn;
@end

@implementation QX9_GCRoomOnMicRequestTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = UIColor.clearColor;
        [self.contentView addSubview:self.avatarView];
        [self.avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(12);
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
            make.top.equalTo(self.nameLabel.mas_bottom).offset(0);
        }];
        [self.contentView addSubview:self.charmView];
        [self.charmView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.sexAgeView.mas_right).offset(2);
            make.centerY.equalTo(self.sexAgeView.mas_centerY);
        }];
        [self.contentView addSubview:self.nobleView];
        [self.nobleView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(14, 14));
            make.left.equalTo(self.charmView.mas_right).offset(2);
            make.centerY.equalTo(self.sexAgeView.mas_centerY);
        }];
        [self.contentView addSubview:self.cancelBtn];
        [self.cancelBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(64, 26));
            make.centerY.mas_equalTo(0);
            make.right.mas_equalTo(-12);
        }];
        [self.contentView addSubview:self.refuseBtn];
        [self.refuseBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(40, 26));
            make.centerY.mas_equalTo(0);
            make.right.mas_equalTo(-12);
        }];
        [self.contentView addSubview:self.acceptBtn];
        [self.acceptBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(60, 26));
            make.centerY.mas_equalTo(0);
            make.right.mas_equalTo(-60);
        }];
    }
    return self;
}

/// 刷新
- (void)reloadCellWithItem:(QX9_GCRoomOnMicRequestTableViewCellItem_MY7 *)item {
    _item = item;
    [self.avatarView sd_setImageWithURL:[NSURL URLWithString:NoneNullString(item.avatarUrl)] placeholderImage:PlaceholderImage_UserAvatar];
    self.nameLabel.text = item.nickName;
    [self.sexAgeView setDataWithType:item.isMan ? GCSignViewTypeAgeMale : GCSignViewTypeAgeFemale level:item.age iconUrl:@""];
    [self.nobleView sd_setImageWithURL:[NSURL URLWithString:NoneNullString(item.nobleIconUrl)] placeholderImage:nil];
    [self.charmView setDataWithType:item.isMan ? GCSignViewTypeRich : GCSignViewTypeFavorite level:item.level iconUrl:@""];
    if (item.mode == GCRoomOnMicRequestTableViewCellModeNormal) {
        self.acceptBtn.hidden = YES;
        self.refuseBtn.hidden = YES;
        self.cancelBtn.hidden = !item.showCancelBtn;
    } else {
        self.cancelBtn.hidden = YES;
        self.acceptBtn.hidden = NO;
        self.refuseBtn.hidden = NO;
    }
}

/// 点击事件
- (void)avatarClickAction {
    !self.item.avatarClickHandler ?: self.item.avatarClickHandler(self.item);
}

/// 取消事件
- (void)cancelAction {
    !self.item.cancelClickHandler ?: self.item.cancelClickHandler(self.item);
}

/// 同意上麦
- (void)acceptAction {
    !self.item.acceptClickHandler ?: self.item.acceptClickHandler(self.item);
}

/// 拒绝
- (void)refuseAction {
    !self.item.refuseClickHandler ?: self.item.refuseClickHandler(self.item);
}

#pragma mark - Getter

- (UIImageView *)avatarView {
    if (!_avatarView) {
        _avatarView = [[UIImageView alloc] init];
        _avatarView.contentMode = UIViewContentModeScaleAspectFill;
        _avatarView.layer.masksToBounds = YES;
        _avatarView.layer.cornerRadius = 16;
        _avatarView.userInteractionEnabled = YES;
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(avatarClickAction)];
        [_avatarView addGestureRecognizer:tapGesture];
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

- (UIButton *)cancelBtn {
    if (!_cancelBtn) {
        _cancelBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_cancelBtn setTitle:@"取消申请" forState:UIControlStateNormal];
        [_cancelBtn setTitleColor:GCColor_Text3 forState:UIControlStateNormal];
        _cancelBtn.titleLabel.font = GCFont_Regular(12);
        _cancelBtn.backgroundColor = GCColorFromString(@"#F7F7F8");
        _cancelBtn.layer.cornerRadius = 6.0f;
        _cancelBtn.hidden = YES;
        [_cancelBtn addTarget:self action:@selector(cancelAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _cancelBtn;
}

- (UIButton *)acceptBtn {
    if (!_acceptBtn) {
        _acceptBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_acceptBtn setTitle:@"同意上麦" forState:UIControlStateNormal];
        [_acceptBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _acceptBtn.titleLabel.font = GCFont_Regular(12);
        _acceptBtn.backgroundColor = GCColor_Red;
        _acceptBtn.hidden = YES;
        _acceptBtn.layer.cornerRadius = 6.0f;
        [_acceptBtn addTarget:self action:@selector(acceptAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _acceptBtn;
}

- (UIButton *)refuseBtn {
    if (!_refuseBtn) {
        _refuseBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_refuseBtn setTitle:@"拒绝" forState:UIControlStateNormal];
        [_refuseBtn setTitleColor:GCColor_Text3 forState:UIControlStateNormal];
        _refuseBtn.titleLabel.font = GCFont_Regular(12);
        _refuseBtn.backgroundColor = GCColorFromString(@"#F7F7F8");
        _refuseBtn.layer.cornerRadius = 6.0f;
        _refuseBtn.hidden = YES;
        [_refuseBtn addTarget:self action:@selector(refuseAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _refuseBtn;
}

@end
