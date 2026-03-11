//
//  GCChatSettingUserInfoCell.m
//  GCIM-GCIM
//
//  Created by HuanZheng on 2022/1/17.
//

#import "QX9_GCChatSettingUserInfoCell_MY7.h"
#import "QX9_GCChatSettingCellInterface_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCIMModuleService.h>
#import <SDWebImage/UIImageView+WebCache.h>

@interface QX9_GCChatSettingUserInfoCell_MY7 ()<QX9_GCChatSettingCellInterface_MY7>
@property (nonatomic, strong) GCChatSettingUserInfoCellItem *item;
//头像
@property (nonatomic, strong) UIImageView *iconView;
//标题
@property (nonatomic, strong) UILabel *cTitleLabel;
//指示图标
@property (nonatomic, strong) UIImageView *indicatorView;
@end

@implementation QX9_GCChatSettingUserInfoCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self.contentView addSubview:self.iconView];
        [self.contentView addSubview:self.cTitleLabel];
        [self.contentView addSubview:self.indicatorView];
        [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(60, 60));
            make.left.mas_equalTo(16);
            make.centerY.mas_equalTo(0);
        }];
        [self.cTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(86);
            make.centerY.mas_equalTo(0);
            make.right.mas_equalTo(-50);
        }];
        [self.indicatorView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-16);
            make.centerY.mas_equalTo(0);
            make.size.mas_equalTo(CGSizeMake(22, 22));
        }];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(cellClickAction)];
        [self.contentView addGestureRecognizer:tap];
    }
    return self;
}

//刷新cell
- (void)reloadCellWithItem:(QX9_GCChatSettingCellItem_MY7 *)item {
    _item = (GCChatSettingUserInfoCellItem *)item;
    if (self.item.iconUrl.length) {
        [self.iconView sd_setImageWithURL:[NSURL URLWithString:self.item.iconUrl] placeholderImage:PlaceholderImage_UserAvatar];
    } else {
        self.iconView.image = PlaceholderImage_UserAvatar;
    }
    self.cTitleLabel.text = self.item.cTitle;
    self.cTitleLabel.textColor = self.item.titleColor ?  self.item.titleColor :GCColor_Text1;
}

//点击事件
- (void)cellClickAction {
    self.contentView.backgroundColor = [UIColor colorWithHexString:@"#DBDBDD"];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        self.contentView.backgroundColor = UIColor.clearColor;
    });
    !self.item.didSelectHandler ?: self.item.didSelectHandler(self);
}

#pragma mark - Getter

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.layer.masksToBounds = YES;
        _iconView.layer.cornerRadius = 8.f;
        _iconView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _iconView;
}

- (UILabel *)cTitleLabel {
    if (!_cTitleLabel) {
        _cTitleLabel = [[UILabel alloc] init];
        _cTitleLabel.textColor = GCColor_Text1;
        _cTitleLabel.font = GCFont_Regular(16);
    }
    return _cTitleLabel;
}
        
- (UIImageView *)indicatorView {
    if (!_indicatorView) {
        _indicatorView = [[UIImageView alloc] init];
        _indicatorView.image = [GCIMModuleService imageNamed:@"setting_icon_next_gray"];
    }
    return _indicatorView;
}

@end
