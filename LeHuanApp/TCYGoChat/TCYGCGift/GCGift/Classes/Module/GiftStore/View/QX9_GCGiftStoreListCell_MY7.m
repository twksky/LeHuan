//
//  GCGiftStoreListCell.m
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/26.
//

#import "QX9_GCGiftStoreListCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCGiftModuleService.h>

@interface QX9_GCGiftStoreListCell_MY7 ()
//礼物图标
@property (nonatomic, strong) UIImageView *iconView;
//礼物名称
@property (nonatomic, strong) UILabel *nameLabel;
//金币数
@property (nonatomic, strong) UILabel *coinCountLabel;
//金币icon
@property (nonatomic, strong) UIImageView *coinIconView;
//金币描述部分布局使用
@property (nonatomic, strong) UIView *coinView;
//背景
@property (nonatomic, strong) UIView *bgView;

@property (nonatomic, strong) UIButton *bagNumBtn;

@property (nonatomic, strong) UIImageView *shititag;

@end

@implementation QX9_GCGiftStoreListCell_MY7


- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self.contentView addSubview:self.bgView];
        [self.bgView addSubview:self.iconView];
        [self.bgView addSubview:self.nameLabel];
        [self.bgView addSubview:self.coinView];
        [self.bgView addSubview:self.bagNumBtn];
        [self.bgView addSubview:self.shititag];
        
        [self.coinView addSubview:self.coinIconView];
        [self.coinView addSubview:self.coinCountLabel];
        [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.bottom.offset(0);
            make.width.mas_equalTo(80);
            make.centerX.offset(0);
        }];
        [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(0);
            make.left.mas_equalTo(6);
            make.right.mas_equalTo(-6);
            make.height.equalTo(self.iconView.mas_width);
        }];
        [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(6);
            make.right.mas_equalTo(-6);
            make.top.equalTo(self.iconView.mas_bottom).offset(0);
            make.height.mas_equalTo(14);
        }];
        [self.coinView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.mas_equalTo(0);
            make.height.mas_equalTo(14);
            make.width.mas_greaterThanOrEqualTo(30);
            make.top.equalTo(self.nameLabel.mas_bottom).offset(2);
        }];
        [self.coinIconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(12, 12));
            make.left.mas_equalTo(0);
            make.centerY.mas_equalTo(0);
        }];
        [self.coinCountLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.coinIconView.mas_right).offset(0);
            make.right.mas_equalTo(0);
            make.top.bottom.mas_equalTo(0);
        }];
        
        [self.bagNumBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.offset(-4);
            make.bottom.equalTo(self.iconView.mas_bottom);
            make.height.mas_equalTo(10);
        }];
        [self.shititag mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(0);
            make.right.offset(0);
        }];
    }
    return self;
}

/// 刷新cell数据
/// @param iconUrl 图标地址
/// @param name 礼物名
/// @param coinCount 礼物金币
- (void)reloadWithIconUrl:(NSString *)iconUrl name:(NSString *)name coinCount:(NSUInteger)coinCount bagNum:(int64_t)bagNum shiti:(BOOL)shiti{
    if (iconUrl.length) {
        [self.iconView sd_setImageWithURL:[NSURL URLWithString:iconUrl] placeholderImage:PlaceholderImage_Default];
    } else {
        self.iconView.image = PlaceholderImage_Default;
    }
    self.nameLabel.text = name;
    self.coinCountLabel.text = @(coinCount).stringValue;
    if (bagNum > 1) {
        self.bagNumBtn.hidden = NO;
        [self.bagNumBtn setTitle:[NSString stringWithFormat:@"×%lld",bagNum] forState:UIControlStateNormal];
    } else {
        self.bagNumBtn.hidden = YES;
    }
    if (coinCount == 0) {
        self.coinCountLabel.hidden = YES;
        self.coinIconView.hidden = YES;
    }else{
        self.coinCountLabel.hidden = NO;
        self.coinIconView.hidden = NO;
    }
    if (shiti) {
        self.shititag.hidden = NO;
    }else{
        self.shititag.hidden = YES;
    }
}

- (void)reloadBgColor:(UIColor *)color {
    self.bgView.backgroundColor = color;
}

#pragma mark - Getter

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.contentMode = UIViewContentModeScaleAspectFill;
        _iconView.clipsToBounds = YES;
    }
    return _iconView;
}

- (UILabel *)nameLabel {
    if (!_nameLabel) {
        _nameLabel = [[UILabel alloc] init];
        _nameLabel.font = GCFont_Regular(11);
        _nameLabel.textColor = GCColor_Text1;
        _nameLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _nameLabel;
}

- (UILabel *)coinCountLabel {
    if (!_coinCountLabel) {
        _coinCountLabel = [[UILabel alloc] init];
        _coinCountLabel.font = GCFont_Regular(11);
        _coinCountLabel.textColor = GCColor_Text3;
        _coinCountLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _coinCountLabel;
}

- (UIImageView *)coinIconView {
    if (!_coinIconView) {
        _coinIconView = [[UIImageView alloc] init];
        _coinIconView.image = [GCGiftModuleService imageNamed:@"gift_icon_coin"];
    }
    return _coinIconView;
}

-(UIImageView *)shititag{
    if (!_shititag) {
        _shititag = [[UIImageView alloc] init];
        _shititag.image = [GCGiftModuleService imageNamed:@"gift_shiti_tag"];
    }
    return _shititag;
}

- (UIView *)coinView {
    if (!_coinView) {
        _coinView = [[UIView alloc] initWithFrame:CGRectZero];
    }
    return _coinView;
}

- (UIView *)bgView {
    if (!_bgView) {
        _bgView = [[UIView alloc] initWithFrame:CGRectZero];
        _bgView.layer.cornerRadius = 8.f;
        _bgView.backgroundColor = UIColor.whiteColor;
    }
    return _bgView;
}

- (UIButton *)bagNumBtn {
    if (!_bagNumBtn) {
        _bagNumBtn = [UIButton new];
        _bagNumBtn.backgroundColor = GCColor_Yellow;
        [_bagNumBtn setContentEdgeInsets:UIEdgeInsetsMake(0, 3.5, 0, 3.5)];
        [_bagNumBtn setTitleColor:GCColor_Text2 forState:UIControlStateNormal];
        _bagNumBtn.titleLabel.font = GCFont_GilroyBold(8);
        [_bagNumBtn roundCornerRadius:5 borderWidth:0 borderColor:nil];
        _bagNumBtn.userInteractionEnabled = NO;
        _bagNumBtn.hidden = YES;
    }
    return _bagNumBtn;
}

@end
