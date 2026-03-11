//
//  GCGiftWallHeaderView.m
//  GCGift
//
//  Created by HuanZheng on 2022/1/22.
//

#import "QX9_GCGiftWallHeaderView_MY7.h"
#import "QX9_GCGiftTotalView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCGiftWallCell_MY7.h"

@interface QX9_GCGiftWallHeaderView_MY7 ()
//头像
@property (nonatomic, strong) UIImageView *avatarView;
//昵称
@property (nonatomic, strong) UILabel *nameLabel;
//礼物总数
@property (nonatomic, strong) QX9_GCGiftTotalView_MY7 *giftTotalView;
//礼物表标题
@property (nonatomic, strong) UILabel *giftListTitleLabel;
@end

@implementation QX9_GCGiftWallHeaderView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self addSubview:self.avatarView];
        [self.avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(80, 80));
            make.top.mas_equalTo(26);
            make.left.mas_equalTo(10);
        }];
        [self addSubview:self.nameLabel];
        [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.avatarView.mas_top);
            make.left.equalTo(self.avatarView.mas_right).offset(20);
            make.right.mas_equalTo(-26);
            make.height.mas_equalTo(30);
        }];
        [self addSubview:self.giftTotalView];
        [self.giftTotalView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.nameLabel.mas_bottom).offset(12);
            make.left.equalTo(self.avatarView.mas_right).offset(20);
            make.height.mas_equalTo(38);
            make.width.mas_greaterThanOrEqualTo(129);
        }];
        [self addSubview:self.giftListTitleLabel];
        [self.giftListTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(0);
            make.top.equalTo(self.avatarView.mas_bottom).offset(44);
        }];
    }
    return self;
}

/// 刷新数据
- (void)reloadWithItem:(QX9_GCGiftWallHeaderItem_MY7 *)item {
    _item = item;
    [self.avatarView sd_setImageWithURL:[NSURL URLWithString:item.avatarUrl] placeholderImage:PlaceholderImage_UserAvatar];
    self.nameLabel.text = item.name;
    self.giftTotalView.countLabel.text = item.countStr;
}

#pragma mark - Getter

- (UIImageView *)avatarView {
    if (!_avatarView) {
        _avatarView = [[UIImageView alloc] init];
        _avatarView.contentMode = UIViewContentModeScaleAspectFill;
        _avatarView.layer.masksToBounds = YES;
        _avatarView.layer.cornerRadius = 40.f;
    }
    return _avatarView;
}

- (UILabel *)nameLabel {
    if (!_nameLabel) {
        _nameLabel = [[UILabel alloc] init];
        _nameLabel.font = GCFont_Bold(22);
        _nameLabel.textColor = GCColor_Text1;
        _nameLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _nameLabel;
}

- (QX9_GCGiftTotalView_MY7 *)giftTotalView {
    if (!_giftTotalView) {
        _giftTotalView = [[QX9_GCGiftTotalView_MY7 alloc] init];
        _giftTotalView.layer.masksToBounds = YES;
        _giftTotalView.layer.cornerRadius = 19.f;
    }
    return _giftTotalView;
}

- (UILabel *)giftListTitleLabel {
    if (!_giftListTitleLabel) {
        _giftListTitleLabel = [[UILabel alloc] init];
        _giftListTitleLabel.font = GCFont_Regular(12);
        _giftListTitleLabel.textColor = GCColor_Text3;
        _giftListTitleLabel.textAlignment = NSTextAlignmentLeft;
        _giftListTitleLabel.text = @"收到的礼物";
    }
    return _giftListTitleLabel;
}

@end
