//
//  GCGiftWallCell.m
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/22.
//

#import "QX9_GCGiftWallCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <SDWebImage/UIImageView+WebCache.h>


@interface QX9_GCGiftWallCell_MY7 ()
@property (nonatomic, strong) UIImageView *iconView;
@property (nonatomic, strong) UILabel *cTitleLabel;
@property (nonatomic, strong) UILabel *countLabel;
@property (nonatomic, strong) UIView *bgView;
@end

@implementation QX9_GCGiftWallCell_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self.contentView addSubview:self.bgView];
        [self.contentView addSubview:self.iconView];
        [self.contentView addSubview:self.countLabel];
        [self.contentView addSubview:self.cTitleLabel];
        [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.bottom.mas_equalTo(0);
            make.height.mas_equalTo(self.bgView.mas_width).offset(-5);
        }];
        [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(6);
            make.right.mas_equalTo(-6);
            make.top.mas_equalTo(0);
            make.height.mas_equalTo(self.iconView.mas_width);
        }];
        [self.cTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(6);
            make.right.mas_equalTo(-6);
            make.top.equalTo(self.iconView.mas_bottom).offset(1);
            make.height.mas_equalTo(14);
        }];
        [self.countLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(6);
            make.right.mas_equalTo(-6);
            make.top.equalTo(self.cTitleLabel.mas_bottom).offset(3);
            make.height.mas_equalTo(14);
        }];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)];
        [self.contentView addGestureRecognizer:tapGesture];
    }
    return self;
}

/// 通过item刷新cell
- (void)reloadWithItem:(QX9_GCGiftWallCellItem_MY7 *)item {
    _item = item;
    [self.iconView sd_setImageWithURL:[NSURL URLWithString:item.iconUrl] placeholderImage:PlaceholderImage_Default];
    self.cTitleLabel.text = item.name;
    self.countLabel.text = [NSString stringWithFormat:@"x%@", item.countStr];
}

/// 点击事件
- (void)tapAction {
    !self.item.clickHanlder ?: self.item.clickHanlder();
}

#pragma mark - Getter

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _iconView;
}

- (UILabel *)cTitleLabel {
    if (!_cTitleLabel) {
        _cTitleLabel = [[UILabel alloc] init];
        _cTitleLabel.font = GCFont_Regular(11);
        _cTitleLabel.textColor = GCColor_Text1;
        _cTitleLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _cTitleLabel;
}

- (UILabel *)countLabel {
    if (!_countLabel) {
        _countLabel = [[UILabel alloc] init];
        _countLabel.font = GCFont_GilroyBold(11);
        _countLabel.textColor = GCColor_Text1;
        _countLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _countLabel;
}

- (UIView *)bgView {
    if (!_bgView) {
        CGFloat width = (Screen_W - 16 * 2 - 9 * 3) / 4;
        _bgView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, width)];
        _bgView.layer.cornerRadius = 8;
        _bgView.backgroundColor = UIColor.whiteColor;
        UIBezierPath *maskPath = [UIBezierPath bezierPathWithRoundedRect:_bgView.bounds byRoundingCorners:UIRectCornerTopRight cornerRadii:CGSizeMake(39, 39)];
        CAShapeLayer *maskLayer = [[CAShapeLayer alloc] init];
        maskLayer.frame = _bgView.bounds;
        maskLayer.path = maskPath.CGPath;
        [_bgView.layer addSublayer:maskLayer];
        _bgView.layer.mask = maskLayer;
        _bgView.layer.masksToBounds = YES;
    }
    return _bgView;
}


@end
