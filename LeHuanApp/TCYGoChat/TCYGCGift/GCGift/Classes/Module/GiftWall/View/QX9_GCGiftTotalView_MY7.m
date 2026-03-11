//
//  GCGiftTotalView.m
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/22.
//

#import "QX9_GCGiftTotalView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCModuleService.h>
#import <GCPublic/GCGiftModuleService.h>

@implementation QX9_GCGiftTotalView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = UIColor.whiteColor;
        [self addSubview:self.iconView];
        [self addSubview:self.titleLabel];
        [self addSubview:self.countLabel];
        [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(16, 16));
            make.centerY.mas_equalTo(0);
            make.left.mas_equalTo(16);
        }];
        [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.mas_equalTo(0);
            make.left.equalTo(self.iconView.mas_right).offset(4);
        }];
        [self.countLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.mas_equalTo(0);
            make.left.equalTo(self.titleLabel.mas_right).offset(4);
            make.right.mas_equalTo(-10);
            make.width.mas_greaterThanOrEqualTo(18);
        }];
    }
    return self;
}

#pragma mark - Getter

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.image = [GCGiftModuleService imageNamed:@"gift_icon_total"];
    }
    return _iconView;
}

- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.font = GCFont_Regular(12);
        _titleLabel.textColor = GCColor_Text1;
        _titleLabel.textAlignment = NSTextAlignmentLeft;
        _titleLabel.text = @"获得礼物:";
    }
    return _titleLabel;
}

- (UILabel *)countLabel {
    if (!_countLabel) {
        _countLabel = [[UILabel alloc] init];
        _countLabel.font = GCFont_GilroyBold(18);
        _countLabel.textColor = GCColor_Text1;
        _countLabel.textAlignment = NSTextAlignmentLeft;
        _countLabel.text = @"x0";
    }
    return _countLabel;
}

@end
