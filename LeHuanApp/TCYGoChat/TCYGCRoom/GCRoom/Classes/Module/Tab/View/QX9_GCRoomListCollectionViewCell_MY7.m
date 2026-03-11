//
//  GCRoomListCollectionViewCell.m
//  GCRoom
//
//  Created by HuanZheng on 2022/6/20.
//

#import "QX9_GCRoomListCollectionViewCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCRoomListCollectionViewCell_MY7()
//背景
@property (nonatomic, strong) UIView *bgView;
//背景悬浮内容
@property (nonatomic, strong) UIImageView *bgSuspendView;
//名称
@property (nonatomic, strong) UILabel *nameLabel;
//图标
@property (nonatomic, strong) UIImageView *iconView;
//类型标签
@property (nonatomic, strong) YYLabel *tagLabel;
//状态
@property (nonatomic, strong) UIImageView *statusView;
//头像容器
@property (nonatomic, strong) UIView *avatarContainer;
@end

@implementation QX9_GCRoomListCollectionViewCell_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self.contentView addSubview:self.bgView];
        [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];
        [self.bgView addSubview:self.bgSuspendView];
        [self.bgSuspendView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.bgView);
        }];
        [self.contentView addSubview:self.iconView];
        [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(54, 54));
            make.top.left.mas_equalTo(12);
        }];
        [self.contentView addSubview:self.nameLabel];
        [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(72);
            make.left.mas_equalTo(12);
            make.right.mas_equalTo(-12);
        }];
        [self.contentView addSubview:self.tagLabel];
        [self.tagLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(12);
            make.bottom.mas_equalTo(-12);
            make.height.mas_equalTo(18);
            make.width.mas_greaterThanOrEqualTo(32);
        }];
        [self.contentView addSubview:self.statusView];
        [self.statusView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(12);
            make.bottom.mas_equalTo(-12);
            make.height.mas_equalTo(18);
            make.width.mas_equalTo(56);
        }];
        [self.contentView addSubview:self.avatarContainer];
        [self.avatarContainer mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-12);
            make.bottom.mas_equalTo(-13);
            make.height.mas_equalTo(16);
            make.width.mas_greaterThanOrEqualTo(16);
        }];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)];
        [self.contentView addGestureRecognizer:tapGesture];
    }
    return self;
}

/// 刷新cell数据
- (void)reloadCellWithItem:(QX9_GCRoomListCollectionViewCellItem_MY7 *)item {
    _item = item;
    self.bgView.backgroundColor = GCColorFromString(item.bgColorStr);
    [self.iconView sd_setImageWithURL:[NSURL URLWithString:item.iconUrl] placeholderImage:PlaceholderImage_UserAvatar];
    self.nameLabel.text = item.name;
    if (item.status == 1) {
        self.tagLabel.hidden = YES;
        self.statusView.hidden = NO;
    } else {
        self.tagLabel.hidden = NO;
        self.statusView.hidden = YES;
        self.tagLabel.text = item.statusText;
    }
    self.bgSuspendView.image = [GCRoomModuleService imageNamed:item.suspendImgName];
    [self setupAvatars];
}

/// 点击
- (void)tapAction {
    !self.item.didSelectHandler ?: self.item.didSelectHandler(self.item);
}

/// 右下角头像集合
- (void)setupAvatars {
    [self.avatarContainer.subviews enumerateObjectsUsingBlock:^(__kindof UIView * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        [obj removeFromSuperview];
    }];
    CGFloat width = 0;
    switch (self.item.onlineNums) {
        case 1:
            width = 16;
            break;
        case 2:
            width = 27;
            break;
        case 3:
            width = 38;
            break;
        default:
            width = 49;
            break;
    }
    [self.avatarContainer mas_updateConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(width);
    }];
    [self.item.avatarUrls enumerateObjectsUsingBlock:^(NSString * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        UIImageView *imgView = [[UIImageView alloc] init];
        imgView.layer.masksToBounds = YES;
        imgView.layer.cornerRadius = 8.f;
        imgView.layer.borderColor = UIColor.whiteColor.CGColor;
        imgView.layer.borderWidth = 1;
        imgView.contentMode = UIViewContentModeScaleAspectFill;
        [imgView sd_setImageWithURL:[NSURL URLWithString:obj] placeholderImage:PlaceholderImage_UserAvatar];
        imgView.frame = CGRectMake(idx * 11, 0, 16, 16);
        [self.avatarContainer addSubview:imgView];
        if (idx >= 2) {
            *stop = YES;
        }
    }];
    if (self.item.onlineNums > 3) {
        UIView *bgView = [[UIView alloc] initWithFrame:CGRectMake(33, 0, 16, 16)];
        bgView.backgroundColor = UIColor.blackColor;
        bgView.layer.masksToBounds = YES;
        bgView.layer.cornerRadius = 8.f;
        UILabel *label = UILabel.new;
        label.textAlignment = NSTextAlignmentCenter;
        label.textColor = UIColor.whiteColor;
        label.backgroundColor = GCColorFromStringA(self.item.bgColorStr, 0.4);
        label.layer.borderColor = UIColor.whiteColor.CGColor;
        label.layer.borderWidth = 1;
        label.text = @(self.item.onlineNums).stringValue;
        label.font = GCFont_GilroyMedium(9);
        label.frame = CGRectMake(0, 0, 16, 16);
        label.layer.masksToBounds = YES;
        label.layer.cornerRadius = 8.f;
        [bgView addSubview:label];
        [self.avatarContainer addSubview:bgView];
    }
}

#pragma mark - Getter

- (UIView *)bgView {
    if (!_bgView) {
        _bgView = [[UIView alloc] init];
        _bgView.layer.masksToBounds = YES;
        _bgView.layer.cornerRadius = 16;
        _bgView.layer.borderColor = GCColorFromStringA(@"#000000", 0.01).CGColor;
        _bgView.layer.borderWidth = 2;
    }
    return _bgView;
}

- (UIImageView *)bgSuspendView {
    if (!_bgSuspendView) {
        _bgSuspendView = [[UIImageView alloc] init];
        _bgSuspendView.image = [GCRoomModuleService imageNamed:@"room_cell_suspend"];
        _bgSuspendView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _bgSuspendView;
}

- (UILabel *)nameLabel {
    if (!_nameLabel) {
        _nameLabel = [[UILabel alloc] init];
        _nameLabel.font = GCFont_Medium(14);
        _nameLabel.textColor = GCColorFromStringA(@"#2F2F31", 0.9);
        _nameLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _nameLabel;
}

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.contentMode = UIViewContentModeScaleAspectFill;
        _iconView.layer.masksToBounds = YES;
        _iconView.layer.cornerRadius = 10.f;
    }
    return _iconView;
}

- (YYLabel *)tagLabel {
    if (!_tagLabel) {
        _tagLabel = [[YYLabel alloc] init];
        _tagLabel.textContainerInset = UIEdgeInsetsMake(0, 6, 0, 6);
        _tagLabel.font = GCFont_Regular(10);
        _tagLabel.textColor = GCColorFromStringA(@"#2F2F31", 0.7);
        _tagLabel.backgroundColor = GCColorFromStringA(@"#2F2F31", 0.1);
        _tagLabel.layer.masksToBounds = YES;
        _tagLabel.layer.cornerRadius = 9.f;
    }
    return _tagLabel;
}

- (UIImageView *)statusView {
    if (!_statusView) {
        _statusView = [[UIImageView alloc] init];
        _statusView.image = [GCRoomModuleService imageNamed:@"room_bg_auction"];
        _statusView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _statusView;
}

- (UIView *)avatarContainer {
    if (!_avatarContainer) {
        _avatarContainer = [[UIView alloc] init];
    }
    return _avatarContainer;
}

@end
