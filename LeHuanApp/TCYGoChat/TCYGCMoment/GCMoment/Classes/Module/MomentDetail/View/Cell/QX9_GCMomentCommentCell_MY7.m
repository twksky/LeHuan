//
//  GCMomentCommentCell.m
//  GCMoment
//
//  Created by HuanZheng on 2022/2/16.
//

#import "QX9_GCMomentCommentCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "TCYGCMomentCommentListModel.h"
#import <GCPublic/MWCache+MemoryAndDisk.h>
#import "NSDate+Extension.h"
#import <YYText/NSAttributedString+YYText.h>
#import <YYCategories/YYCategoriesMacro.h>

@interface QX9_GCMomentCommentCell_MY7 ()
//头像
@property (nonatomic, strong) UIImageView *avatarView;
//名字
@property (nonatomic, strong) UILabel *nameLabel;
//楼主标签
@property (nonatomic, strong) UILabel *isSelfLabel;
//评论内容
@property (nonatomic, strong) YYLabel *contentLabel;
//时间
@property (nonatomic, strong) UILabel *timeLabel;
//沙发
@property (nonatomic, strong) UIImageView *sofaIcon;
//分割线
@property (nonatomic, strong) UIView *lineView;
@end

@implementation QX9_GCMomentCommentCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self.contentView addSubview:self.avatarView];
        [self.contentView addSubview:self.nameLabel];
        [self.contentView addSubview:self.isSelfLabel];
        [self.contentView addSubview:self.timeLabel];
        [self.contentView addSubview:self.sofaIcon];
        [self.contentView addSubview:self.contentLabel];
        [self.contentView addSubview:self.lineView];
        [self.avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(40, 40));
            make.left.mas_equalTo(16);
            make.top.mas_equalTo(16);
        }];
        [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(16);
            make.left.equalTo(self.avatarView.mas_right).offset(8);
            make.right.mas_lessThanOrEqualTo(-110);
            make.height.mas_equalTo(16);
        }];
        [self.isSelfLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(24, 14));
            make.centerY.equalTo(self.nameLabel.mas_centerY);
            make.left.equalTo(self.nameLabel.mas_right).offset(2);
        }];
        [self.contentLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(64);
            make.right.mas_equalTo(-84);
            make.top.equalTo(self.nameLabel.mas_bottom).offset(6);
            make.bottom.mas_equalTo(-17);
            make.height.mas_greaterThanOrEqualTo(14);
        }];
        [self.lineView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.mas_equalTo(0);
            make.left.mas_equalTo(64);
            make.right.mas_equalTo(-16);
            make.height.mas_equalTo(0.5);
        }];
        [self.timeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-16);
            make.top.mas_equalTo(16);
        }];
        [self.sofaIcon mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(16, 16));
            make.right.mas_equalTo(-16);
            make.top.equalTo(self.timeLabel.mas_bottom).offset(8);
        }];
        UILongPressGestureRecognizer *longGesture = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(longPressAction:)];
        [self.contentView addGestureRecognizer:longGesture];
    }
    return self;
}

/// 刷新cell 数据
- (void)reloadCellWithModel:(QX9_GCMomentCommentModel_MY7 *)model {
    if (model.owner.avatar.length) {
        [self.avatarView sd_setImageWithURL:[NSURL URLWithString:model.owner.avatar] placeholderImage:PlaceholderImage_UserAvatar];
    } else {
        self.avatarView.image = PlaceholderImage_UserAvatar;
    }
    self.nameLabel.text = model.owner.disPlayName;
    self.nameLabel.textColor = [model.owner getRedNameRights] ? GCColor_Red : GCColor_Text4;
    self.isSelfLabel.hidden = !model.isSelf;
    NSString *timeStr = [NSDate stringFromTimeInterval:model.createTime dateFormat:GCDateFormatMomentList];
    self.timeLabel.text = timeStr;
    self.sofaIcon.hidden = !model.isSofa;
    if (model.content.length == 0) {
        return;
    }
    if (model.targetUserInfo) {
        NSString *content = [NSString stringWithFormat:@"%@@%@", model.content, model.targetUserInfo.nickname];
        NSRange range = NSMakeRange(content.length - model.targetUserInfo.nickname.length - 1, model.targetUserInfo.nickname.length + 1);
        NSMutableAttributedString *attr = [[NSMutableAttributedString alloc] initWithString:content];
        attr.yy_lineHeightMultiple = 1.1;
        attr.yy_font = GCFont_Regular(14);
        attr.yy_lineBreakMode = NSLineBreakByTruncatingTail;
        [attr yy_setColor:[UIColor colorWithHexString:@"#F53A67"] range:range];
        YYTextHighlight *hightText = [YYTextHighlight new];
        @weakify(self);
        hightText.tapAction = ^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
            @strongify(self);
            !self.highlightTextClickHandler ?: self.highlightTextClickHandler();
        };
        [attr yy_setTextHighlight:hightText range:range];
        self.contentLabel.attributedText = attr;
    } else {
        NSMutableAttributedString *attr = [[NSMutableAttributedString alloc] initWithString:model.content];
        attr.yy_lineHeightMultiple = 1.1;
        attr.yy_font = GCFont_Regular(14);
        attr.yy_lineBreakMode = NSLineBreakByTruncatingTail;
        self.contentLabel.attributedText = attr;
    }
}

/// 长按事件
- (void)longPressAction:(UILongPressGestureRecognizer *)sender {
    if (sender.state == UIGestureRecognizerStateBegan) {
        !self.longPressHandler ?: self.longPressHandler();
    }
}

/// 头像点击
- (void)avatarClickAction {
    !self.avatarClickHandler ?: self.avatarClickHandler();
}

#pragma mark - Getter

- (UIImageView *)avatarView {
    if (!_avatarView) {
        _avatarView = [[UIImageView alloc] init];
        _avatarView.contentMode = UIViewContentModeScaleAspectFill;
        _avatarView.layer.masksToBounds = YES;
        _avatarView.layer.cornerRadius = 20.f;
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
        _nameLabel.textColor = GCColor_Text4;
        _nameLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _nameLabel;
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

- (YYLabel *)contentLabel {
    if (!_contentLabel) {
        _contentLabel = [[YYLabel alloc] init];
        _contentLabel.font = GCFont_Regular(14);
        _contentLabel.textColor = GCColor_Text1;
        _contentLabel.textAlignment = NSTextAlignmentLeft;
        _contentLabel.numberOfLines = 0;
        _contentLabel.userInteractionEnabled = YES;
        _contentLabel.preferredMaxLayoutWidth = Screen_W - 148;
    }
    return _contentLabel;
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

@end
