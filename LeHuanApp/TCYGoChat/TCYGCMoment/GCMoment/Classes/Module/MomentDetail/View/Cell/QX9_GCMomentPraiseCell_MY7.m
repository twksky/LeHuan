//
//  GCMomentPraiseCell.m
//  Pods
//
//  Created by HuanZheng on 2022/2/16.
//

#import "QX9_GCMomentPraiseCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCMomentPraiseCell_MY7 ()
//头像
@property (nonatomic, strong) UIImageView *avatarView;
//名字
@property (nonatomic, strong) UILabel *nameLabel;
//事件
@property (nonatomic, strong) UILabel *timeLabel;
//沙发图标
@property (nonatomic, strong) UIImageView *sofaIcon;
//分割线
@property (nonatomic, strong) UIView *lineView;
//楼主标签
@property (nonatomic, strong) UILabel *isSelfLabel;
@end

@implementation QX9_GCMomentPraiseCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self.contentView addSubview:self.avatarView];
        [self.contentView addSubview:self.nameLabel];
        [self.contentView addSubview:self.isSelfLabel];
        [self.contentView addSubview:self.timeLabel];
        [self.contentView addSubview:self.sofaIcon];
        [self.contentView addSubview:self.lineView];
        [self.avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(40, 40));
            make.left.mas_equalTo(16);
            make.centerY.mas_equalTo(0);
        }];
        [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.avatarView.mas_right).offset(8);
            make.centerY.mas_equalTo(0);
            make.right.mas_lessThanOrEqualTo(-100);
        }];
        [self.isSelfLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(24, 14));
            make.centerY.equalTo(self.nameLabel.mas_centerY);
            make.left.equalTo(self.nameLabel.mas_right).offset(2);
        }];
        [self.timeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(24);
            make.right.mas_equalTo(-16);
            make.height.mas_equalTo(16);
        }];
        [self.sofaIcon mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(16, 16));
            make.right.mas_equalTo(-16);
            make.top.equalTo(self.timeLabel.mas_bottom).offset(8);
        }];
        [self.lineView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.mas_equalTo(0);
            make.left.mas_equalTo(64);
            make.right.mas_equalTo(-16);
            make.height.mas_equalTo(0.5);
        }];
    }
    return self;
}

/// 刷新cell数据
/// @param avatarUrl 头像
/// @param name 名字
/// @param timeStr 时间
/// @param showSofaIcon 是否显示沙发icon
/// @param isSelf 是否为楼主本身
/// @param showRedName 是否显示红名
- (void)reloadCellWithAvatarUrl:(NSString *)avatarUrl
                           name:(NSString *)name
                        timeStr:(NSString *)timeStr
                   showSofaIcon:(BOOL)showSofaIcon
                         isSelf:(BOOL)isSelf
                    showRedName:(BOOL)showRedName {
    [self.avatarView sd_setImageWithURL:[NSURL URLWithString:avatarUrl] placeholderImage:PlaceholderImage_Default];
    self.nameLabel.text = name;
    self.timeLabel.text = timeStr;
    self.sofaIcon.hidden = !showSofaIcon;
    self.nameLabel.textColor = showRedName ? GCColor_Red : GCColor_Text1;
    CGFloat top = 24;
    if (showSofaIcon) {
        top = 12.f;
    }
    self.isSelfLabel.hidden = !isSelf;
    [self.timeLabel mas_updateConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(top);
    }];
}

#pragma mark - Getter

- (UIImageView *)avatarView {
    if (!_avatarView) {
        _avatarView = [[UIImageView alloc] init];
        _avatarView.contentMode = UIViewContentModeScaleAspectFill;
        _avatarView.layer.masksToBounds = YES;
        _avatarView.layer.cornerRadius = 20.f;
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

- (UILabel *)timeLabel {
    if (!_timeLabel) {
        _timeLabel = [[UILabel alloc] init];
        _timeLabel.font = GCFont_Regular(12);
        _timeLabel.textColor = GCColor_Text4;
        _timeLabel.textAlignment = NSTextAlignmentRight;
    }
    return _timeLabel;
}

- (UIImageView *)sofaIcon {
    if (!_sofaIcon) {
        _sofaIcon = [[UIImageView alloc] init];
        _sofaIcon.image = [GCMomentModuleService imageNamed:@"moment_icon_comment_sofa"];
        _sofaIcon.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _sofaIcon;
}

- (UIView *)lineView {
    if (!_lineView) {
        _lineView = [[UIView alloc] initWithFrame:CGRectZero];
        _lineView.backgroundColor = [UIColor colorWithHexString:@"#0C101B" alpha:0.05];
    }
    return _lineView;
}

- (UILabel *)isSelfLabel {
    if (!_isSelfLabel) {
        _isSelfLabel = [[UILabel alloc] init];
        _isSelfLabel.font = GCFont_Regular(9);
        _isSelfLabel.textColor = UIColor.whiteColor;
        _isSelfLabel.textAlignment = NSTextAlignmentCenter;
        _isSelfLabel.backgroundColor = GCColor_Text4;
        _isSelfLabel.layer.masksToBounds = YES;
        _isSelfLabel.layer.cornerRadius = 3.f;
        _isSelfLabel.text = @"楼主";
    }
    return _isSelfLabel;
}

@end
