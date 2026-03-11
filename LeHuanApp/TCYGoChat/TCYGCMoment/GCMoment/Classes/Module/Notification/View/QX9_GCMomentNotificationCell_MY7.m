//
//  GCMomentNotificationCell.m
//  Pods
//
//  Created by HuanZheng on 2022/2/22.
//

#import "QX9_GCMomentNotificationCell_MY7.h"
#import "QX9_GCMomentNotificationModel_MY7.h"
#import <GCPublic/GCPublic.h>
#import "NSString+Extension.h"

@interface QX9_GCMomentNotificationCell_MY7 ()
//头像
@property (nonatomic, strong) UIImageView *avatarView;
//名字
@property (nonatomic, strong) UILabel *nameLabel;
//评论内容
@property (nonatomic, strong) UILabel *contentLabel;
//时间
@property (nonatomic, strong) UILabel *timeLabel;
//分割线
@property (nonatomic, strong) UIView *lineView;
//动态图片或视频预览
@property (nonatomic, strong) UIImageView *contentImageView;
//点赞view
@property (nonatomic, strong) UIImageView *praiseMarkView;
//视频标识
@property (nonatomic, strong) UIImageView *videoMarkView;
@end
@implementation QX9_GCMomentNotificationCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self.contentView addSubview:self.avatarView];
        [self.contentView addSubview:self.nameLabel];
        [self.contentView addSubview:self.timeLabel];
        [self.contentView addSubview:self.contentLabel];
        [self.contentView addSubview:self.lineView];
        [self.contentView addSubview:self.contentImageView];
        [self.contentView addSubview:self.praiseMarkView];
        [self.contentImageView addSubview:self.videoMarkView];
        [self.avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(40, 40));
            make.top.mas_equalTo(10);
            make.left.mas_equalTo(16);
        }];
        [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(10);
            make.left.mas_equalTo(64);
            make.right.mas_equalTo(-96);
            make.bottom.mas_lessThanOrEqualTo(-51);
        }];
        [self.contentLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(64);
            make.right.mas_equalTo(-96);
            make.height.mas_greaterThanOrEqualTo(22);
            make.top.equalTo(self.nameLabel.mas_bottom).offset(1);
            make.bottom.mas_equalTo(-33);
        }];
        [self.timeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(64);
            make.bottom.mas_equalTo(-11);
        }];
        [self.praiseMarkView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(64);
            make.top.equalTo(self.nameLabel.mas_bottom).offset(6);
            make.size.mas_equalTo(CGSizeMake(16, 16));
        }];
        [self.lineView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.mas_equalTo(0);
            make.left.mas_equalTo(16);
            make.right.mas_equalTo(-16);
            make.height.mas_equalTo(0.5);
        }];
        [self.contentImageView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(10);
            make.right.mas_equalTo(-16);
            make.size.mas_equalTo(CGSizeMake(52, 52));
        }];
        [self.videoMarkView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(22, 22));
            make.centerX.mas_equalTo(0);
            make.centerY.mas_equalTo(0);
        }];
    }
    return self;
}

/// 刷新cell数据
- (void)reloadCellWithModel:(QX9_GCMomentNotificationModel_MY7 *)model {
    if (model.actionUser.avatar.length) {
        [self.avatarView sd_setImageWithURL:[NSURL URLWithString:[model.actionUser.avatar gc_imageUrlWithQuality:20]] placeholderImage:PlaceholderImage_UserAvatar];
    } else {
        self.avatarView.image = PlaceholderImage_UserAvatar;
    }
    self.nameLabel.text = model.actionUser.disPlayName;
    self.nameLabel.textColor = [model.actionUser getRedNameRights] ? GCColor_Red : GCColor_Text4;
    self.timeLabel.text =  [NSDate stringFromTimeInterval:model.timestamp dateFormat:GCDateFormatMomentList];
    if (model.moment) {
        switch (model.moment.contentType) {
            case GCMomentContentTypeSignature:
                self.videoMarkView.hidden = YES;
                self.contentImageView.image = [GCMomentModuleService imageNamed:@"moment_icon_notify_signature"];
                break;
            case GCMomentContentTypeTextPhoto:
            case GCMomentContentTypePhoto: {
                self.videoMarkView.hidden = YES;
                GCPhotoModel *photoModel = model.moment.pictures.firstObject;
                NSString *imgUrl = [photoModel.src gc_imageUrlWithQuality:20];
                [self.contentImageView sd_setImageWithURL:[NSURL URLWithString:imgUrl ? imgUrl : @""] placeholderImage:PlaceholderImage_Default];
            }
                break;
            case GCMomentContentTypeVideo:
            case GCMomentContentTypeTextVideo: {
                self.videoMarkView.hidden = NO;
                NSString *imgUrl = [model.moment.video.cover gc_imageUrlWithQuality:20];
                [self.contentImageView sd_setImageWithURL:[NSURL URLWithString:imgUrl ? imgUrl : @""] placeholderImage:PlaceholderImage_Default];
            }
                break;
            default:
                break;
        }
    }
    if (model.actionType == GCMomentNotifyTypePraise) {
        self.praiseMarkView.hidden = NO;
        self.contentLabel.hidden = YES;
    } else {
        self.praiseMarkView.hidden = YES;
        self.contentLabel.hidden = NO;
        if (model.comment.targetUserInfo) {
            NSString *content = [NSString stringWithFormat:@"回复@%@：%@",model.comment.targetUserInfo.nickname, model.comment.content];
            NSRange range = [content rangeOfString:[NSString stringWithFormat:@"@%@",model.comment.targetUserInfo.nickname]];
            NSMutableAttributedString *attr = [[NSMutableAttributedString alloc] initWithString:content];
            attr.yy_lineHeightMultiple = 1.1;
            attr.yy_lineBreakMode = NSLineBreakByTruncatingTail;
            [attr yy_setColor:[UIColor colorWithHexString:@"#F53A67"] range:range];
            self.contentLabel.attributedText = attr;
        } else {
            NSMutableAttributedString *attr = [[NSMutableAttributedString alloc] initWithString:model.comment.content];
            attr.yy_lineHeightMultiple = 1.1;
            attr.yy_lineBreakMode = NSLineBreakByTruncatingTail;
            self.contentLabel.attributedText = attr;
        }
    }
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
        _nameLabel.textColor = GCColor_Text4;
        _nameLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _nameLabel;
}

- (UILabel *)contentLabel {
    if (!_contentLabel) {
        _contentLabel = [[UILabel alloc] init];
        _contentLabel.font = GCFont_Regular(14);
        _contentLabel.textColor = GCColor_Text1;
        _contentLabel.textAlignment = NSTextAlignmentLeft;
        _contentLabel.numberOfLines = 3;
        _contentLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    }
    return _contentLabel;
}

- (UILabel *)timeLabel {
    if (!_timeLabel) {
        _timeLabel = [[UILabel alloc] init];
        _timeLabel.font = GCFont_Regular(12);
        _timeLabel.textColor = GCColor_Text4;
        _timeLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _timeLabel;
}

- (UIView *)lineView {
    if (!_lineView) {
        _lineView = [[UIView alloc] initWithFrame:CGRectZero];
        _lineView.backgroundColor = [UIColor colorWithHexString:@"#0C101B" alpha:0.05];
    }
    return _lineView;
}

- (UIImageView *)contentImageView {
    if (!_contentImageView) {
        _contentImageView = [[UIImageView alloc] init];
        _contentImageView.contentMode = UIViewContentModeScaleAspectFill;
        _contentImageView.layer.masksToBounds = YES;
        _contentImageView.layer.cornerRadius = 6.f;
    }
    return _contentImageView;
}

- (UIImageView *)praiseMarkView {
    if (!_praiseMarkView) {
        _praiseMarkView = [[UIImageView alloc] init];
        _praiseMarkView.image = [GCMomentModuleService imageNamed:@"moment_icon_already_praise"];
        _praiseMarkView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _praiseMarkView;
}

- (UIImageView *)videoMarkView {
    if (!_videoMarkView) {
        _videoMarkView = [[UIImageView alloc] init];
        _videoMarkView.image = [GCMomentModuleService imageNamed:@"moment_icon_video_indicator"];
        _videoMarkView.contentMode = UIViewContentModeScaleAspectFill;
        _videoMarkView.hidden = YES;
    }
    return _videoMarkView;
}

@end
