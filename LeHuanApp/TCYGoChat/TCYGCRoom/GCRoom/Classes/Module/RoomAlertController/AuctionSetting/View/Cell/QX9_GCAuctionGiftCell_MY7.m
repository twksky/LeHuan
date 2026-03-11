//
//  GCAuctionGiftCell.m
//  Pods
//
//  Created by HuanZheng on 2022/6/17.
//

#import "QX9_GCAuctionGiftCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <YYCategories/NSObject+YYAddForKVO.h>
#import <YYCategories/YYCategoriesMacro.h>

@interface QX9_GCAuctionGiftCell_MY7()
//背景
@property (nonatomic, strong) UIView *bgView;
//图标
@property (nonatomic, strong) UIImageView *iconView;
//名称
@property (nonatomic, strong) UILabel *nameLabel;
//金币
@property (nonatomic, strong) UIButton *coinNumView;
@end

@implementation QX9_GCAuctionGiftCell_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self.contentView addSubview:self.bgView];
        [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];
        [self.contentView addSubview:self.iconView];
        [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(49, 49));
            make.top.mas_equalTo(0);
            make.centerX.mas_equalTo(0);
        }];
        [self.contentView addSubview:self.nameLabel];
        [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.mas_equalTo(0);
            make.top.equalTo(self.iconView.mas_bottom).offset(0);
            make.height.mas_equalTo(14);
        }];
        [self.contentView addSubview:self.coinNumView];
        [self.coinNumView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.mas_equalTo(-4);
            make.centerX.mas_equalTo(0);
            make.height.mas_equalTo(18);
            make.width.mas_greaterThanOrEqualTo(15);
        }];
    }
    return self;
}

/// 刷新
- (void)reloadCellWithItem:(QX9_GCAuctionGiftCellItem_MY7 *)item {
    _item = item;
    [self.iconView sd_setImageWithURL:[NSURL URLWithString:NoneNullString(item.iconUrl)] placeholderImage:PlaceholderImage_Default];
    self.nameLabel.text = item.name;
    [self.coinNumView setTitle:item.coinNum forState:UIControlStateNormal];
    [self refreshSelectedState];
    [self.item removeObserverBlocks];
    @weakify(self);
    [self.item addObserverBlockForKeyPath:GCKeyPath(self.item, isSelected) block:^(id  _Nonnull obj, id  _Nonnull oldVal, id  _Nonnull newVal) {
        @strongify(self);
        [self refreshSelectedState];
    }];
}

/// 刷新选中状态
- (void)refreshSelectedState {
    if (self.item.isSelected) {
        self.bgView.layer.borderColor = GCColor_Red.CGColor;
        self.bgView.layer.borderWidth = 2.f;
        self.bgView.backgroundColor = GCColorFromString(@"#FFE0E8");
    } else {
        self.bgView.layer.borderColor = GCColorFromString(@"#F7F7F8").CGColor;
        self.bgView.layer.borderWidth = 0.f;
        self.bgView.backgroundColor = GCColorFromString(@"#F7F7F8");
    }
}

#pragma mark - Getter

- (UIView *)bgView {
    if (!_bgView) {
        _bgView = [[UIView alloc] init];
        _bgView.backgroundColor = GCColorFromString(@"#F7F7F8");
        _bgView.layer.masksToBounds = YES;
        _bgView.layer.cornerRadius = 10.f;
    }
    return _bgView;
}

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _iconView;
}

- (UILabel *)nameLabel {
    if (!_nameLabel) {
        _nameLabel = [[UILabel alloc] init];
        _nameLabel.font = GCFont_Regular(10);
        _nameLabel.textColor = GCColor_Text4;
        _nameLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _nameLabel;
}

- (UIButton *)coinNumView {
    if (!_coinNumView) {
        _coinNumView = [UIButton buttonWithType:UIButtonTypeCustom];
        _coinNumView.titleLabel.font = GCFont_GilroyRegular(11);
        [_coinNumView setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
        [_coinNumView setImage:[GCGiftModuleService imageNamed:@"gift_icon_coin"] forState:UIControlStateNormal];
        _coinNumView.userInteractionEnabled = NO;
    }
    return _coinNumView;
}

@end
