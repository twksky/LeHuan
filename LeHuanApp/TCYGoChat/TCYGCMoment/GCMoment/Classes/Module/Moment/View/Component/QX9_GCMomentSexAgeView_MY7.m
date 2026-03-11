//
//  GCMomentSexAgeView.m
//  GCIM
//
//  Created by HuanZheng on 2022/1/19.
//

#import "QX9_GCMomentSexAgeView_MY7.h"
#import <GCPublic/GCMomentModuleService.h>
#import <GCPublic/GCPublic.h>

@interface QX9_GCMomentSexAgeView_MY7 ()
@property (nonatomic, strong) UIImageView *iconView;
@property (nonatomic, strong) UIImageView *bgView;
@property (nonatomic, strong) UILabel *ageLabel;
@end

@implementation QX9_GCMomentSexAgeView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self addSubview:self.bgView];
        [self addSubview:self.iconView];
        [self.bgView addSubview:self.ageLabel];
        [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(7);
            make.right.top.bottom.mas_equalTo(0);
            make.width.mas_greaterThanOrEqualTo(24);
        }];
        [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.top.bottom.mas_equalTo(0);
            make.size.mas_equalTo(CGSizeMake(14, 14));
        }];
        [self.ageLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.bgView);
        }];
        
    }
    return self;
}

/// 刷新View
/// @param age 年龄
/// @param isMale 是否为男性
- (void)reloadWithAge:(NSString *)age isMale:(BOOL)isMale {
    self.ageLabel.text = age;
    self.iconView.image = [GCMomentModuleService imageNamed:isMale ? @"moment_icon_male" : @"moment_icon_female"];
    self.bgView.image = [GCMomentModuleService imageNamed:isMale ? @"moment_bg_male" : @"moment_bg_female"];
}

#pragma mark - Getter

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
    }
    return _iconView;
}

- (UIImageView *)bgView {
    if (!_bgView) {
        _bgView = [[UIImageView alloc] init];
    }
    return _bgView;
}

- (UILabel *)ageLabel {
    if (!_ageLabel) {
        _ageLabel = [[UILabel alloc] init];
        _ageLabel.font = GCFont_GilroyBold(9);
        _ageLabel.textColor = UIColor.whiteColor;
        _ageLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _ageLabel;
}

@end
