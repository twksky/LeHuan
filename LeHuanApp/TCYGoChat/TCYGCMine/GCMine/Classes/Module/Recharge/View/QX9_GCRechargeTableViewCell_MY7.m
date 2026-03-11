//
//  GCRechargeTableViewCell.m
//  GCMine
//
//  Created by HuanZheng on 2022/5/10.
//

#import "QX9_GCRechargeTableViewCell_MY7.h"
#import "GCRechargeModel.h"
#import <GCPublic/GCPublic.h>
#import <YYCategories/NSObject+YYAddForKVO.h>
#import <YYCategories/YYCategoriesMacro.h>
#import "NSString+Extension.h"

@interface QX9_GCRechargeTableViewCell_MY7 ()
//金币icon
@property (nonatomic, strong) UIImageView *coinIcon;
//标题
@property (nonatomic, strong) UILabel *cTitleLabel;
//额外描述
@property (nonatomic, strong) UILabel *descLabel;
//价格
@property (nonatomic, strong) UILabel *priceLabel;
//标识
@property (nonatomic, strong) UIButton *flagView;
//总背景
@property (nonatomic, strong) UIView *bgView;
//小背景图片
@property (nonatomic, strong) UIImageView *samllBgView;
//单位
@property (nonatomic, strong) UILabel *unitLabel;
//选中view
@property (nonatomic, strong) UIView *selectedBgView;
@end

@implementation QX9_GCRechargeTableViewCell_MY7

- (void)dealloc {
    [self.item removeObserverBlocks];
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
        [self.contentView addSubview:self.selectedBgView];
        [self.selectedBgView  mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(13);
            make.right.mas_equalTo(-13);
            make.top.mas_equalTo(2);
            make.bottom.mas_equalTo(-2);
        }];
        [self.contentView addSubview:self.bgView];
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.right.mas_equalTo(-16);
            make.top.mas_equalTo(5);
            make.bottom.mas_equalTo(-5);
        }];
        [self.bgView addSubview:self.coinIcon];
        [self.coinIcon mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(24, 24));
            make.centerY.mas_equalTo(0);
            make.left.mas_equalTo(16);
        }];
        [self.bgView addSubview:self.cTitleLabel];
        [self.cTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(52);
            make.top.mas_equalTo(13);
            make.height.mas_equalTo(24);
            make.right.mas_lessThanOrEqualTo(-90);
        }];
        [self.bgView addSubview:self.unitLabel];
        [self.unitLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.cTitleLabel.mas_right).offset(1);
            make.bottom.equalTo(self.cTitleLabel.mas_bottom).offset(-1);
            make.right.mas_lessThanOrEqualTo(-70);
        }];
        [self.bgView addSubview:self.descLabel];
        [self.descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(52);
            make.bottom.mas_equalTo(-13);
            make.right.mas_lessThanOrEqualTo(-70);
        }];
        [self.bgView addSubview:self.priceLabel];
        [self.priceLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.mas_equalTo(0);
            make.right.mas_equalTo(-16);
        }];
        [self.bgView addSubview:self.flagView];
        [self.flagView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(0);
            make.top.mas_equalTo(0);
            make.size.mas_equalTo(CGSizeMake(46, 16));
        }];

        [self.bgView addSubview:self.samllBgView];
        [self.samllBgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.bottom.mas_equalTo(0);
            make.width.mas_equalTo(72);
            make.height.mas_equalTo(53);
        }];
    }
    return self;
}

/// 刷新cell
- (void)reloadCellWithModel:(GCRechargeItemModel *)model {
    _item = model;
    self.priceLabel.text = [NSString stringWithFormat:@"￥%@", [NSString gc_moneyStringWithPrice:model.price]] ;
    if (model.isFirst && model.firstExtGive) {
        self.flagView.hidden = NO;
        [self.flagView setTitle:@"首充特惠" forState:UIControlStateNormal];
        self.descLabel.text = [model.firstExtGive componentsJoinedByString:@"+"];
        self.cTitleLabel.text = [NSString stringWithFormat:@"%lld+%lld", model.coin/100, model.firstExtCoin/100];
    } else {
        self.cTitleLabel.text = [NSString stringWithFormat:@"%lld+%lld", model.coin/100, model.extCoin/100];
        if (model.extFlag.length) {
            self.flagView.hidden = NO;
            [self.flagView setTitle:model.extFlag forState:UIControlStateNormal];
        } else {
            self.flagView.hidden = YES;
        }
        self.descLabel.text = ((model.extCoin/100) > 0) ? [NSString stringWithFormat:@"赠送%lld金币",model.extCoin/100] : @"";
    }
    [self refreshSelectState];
    [self.item removeObserverBlocksForKeyPath:GCKeyPath(self.item, isSelected)];
    @weakify(self);
    [self.item addObserverBlockForKeyPath:GCKeyPath(self.item, isSelected) block:^(id  _Nonnull obj, id  _Nonnull oldVal, id  _Nonnull newVal) {
        @strongify(self);
        [self refreshSelectState];
    }];
}

- (void)refreshSelectState {
    if (self.item.isSelected) {
        self.bgView.backgroundColor = [UIColor colorWithHexString:@"#FFE0E8"];
        self.cTitleLabel.textColor = GCColor_Red;
        self.priceLabel.textColor = GCColor_Red;
        self.selectedBgView.hidden = NO;
    } else {
        self.bgView.backgroundColor = UIColor.whiteColor;
        self.cTitleLabel.textColor = GCColor_Text1;
        self.priceLabel.textColor = GCColor_Text4;
        self.selectedBgView.hidden = YES;
    }
}

#pragma mark - Getter

- (UIImageView *)coinIcon {
    if (!_coinIcon) {
        _coinIcon = [[UIImageView alloc] init];
        _coinIcon.image = [GCMineModuleService imageNamed:@"icon_coin_24x24"];
        _coinIcon.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _coinIcon;
}

- (UILabel *)cTitleLabel {
    if (!_cTitleLabel) {
        _cTitleLabel = [[UILabel alloc] init];
        _cTitleLabel.font = GCFont_GilroyBold(22);
        _cTitleLabel.textColor = GCColor_Text1;
        _cTitleLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _cTitleLabel;
}

- (UILabel *)descLabel {
    if (!_descLabel) {
        _descLabel = [[UILabel alloc] init];
        _descLabel.font = GCFont_Regular(10);
        _descLabel.textColor = GCColor_Red;
        _descLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _descLabel;
}

- (UILabel *)priceLabel {
    if (!_priceLabel) {
        _priceLabel = [[UILabel alloc] init];
        _priceLabel.font = GCFont_GilroyMedium(18);
        _priceLabel.textColor = GCColor_Text4;
        _priceLabel.textAlignment = NSTextAlignmentRight;
    }
    return _priceLabel;
}

- (UILabel *)unitLabel {
    if (!_unitLabel) {
        _unitLabel = [[UILabel alloc] init];
        _unitLabel.font = GCFont_Regular(12);
        _unitLabel.textColor = GCColor_Text1;
        _unitLabel.textAlignment = NSTextAlignmentLeft;
        _unitLabel.text = @"金币";
    }
    return _unitLabel;
}

- (UIButton *)flagView {
    if (!_flagView) {
        UIImage *img = [UIImage mwui_imageWithGradientColors:@[[UIColor colorWithHexString:@"#F53A67"],[UIColor colorWithHexString:@"#FF773D"]] type:MWUIImageGradientTypeHorizontal locations:nil size:CGSizeMake(46, 16) cornerRadiusArray:@[@0,@8,@0,@8]];
        _flagView = [UIButton buttonWithType:UIButtonTypeCustom];
        [_flagView setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _flagView.titleLabel.font = GCFont_Medium(9);
        [_flagView setBackgroundImage:img forState:UIControlStateNormal];
        _flagView.layer.cornerRadius = 0.0f;
        _flagView.userInteractionEnabled = NO;
    }
    return _flagView;
}

- (UIView *)bgView {
    if (!_bgView) {
        _bgView = [[UIView alloc] init];
        _bgView.backgroundColor = UIColor.whiteColor;
        _bgView.layer.masksToBounds = YES;
        _bgView.layer.cornerRadius = 8.f;
    }
    return _bgView;
}

- (UIImageView *)samllBgView {
    if (!_samllBgView) {
        _samllBgView = [[UIImageView alloc] init];
        _samllBgView.image = [GCMineModuleService imageNamed:@"recharge_bg_coin"];
        _samllBgView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _samllBgView;
}

- (UIView *)selectedBgView {
    if (!_selectedBgView) {
        _selectedBgView = [[UIView alloc] init];
        _selectedBgView.backgroundColor = GCColor_Red;
        _selectedBgView.layer.masksToBounds = YES;
        _selectedBgView.layer.cornerRadius = 9.5f;
    }
    return _selectedBgView;
}

@end
