//
//  GCFamilyRankingView.m
//  Pods
//
//  Created by HuanZheng on 2022/3/3.
//

#import "QX9_GCFamilyRankingBgView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCFamilyRankingBgView_MY7 ()
//背景图
@property (nonatomic, strong) UIImageView *bgView;
//右上角背景图
@property (nonatomic, strong) UIImageView *rightIconView;
@end

@implementation QX9_GCFamilyRankingBgView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    CGFloat height = 386 / 375.0 * Screen_W;
    self = [super initWithFrame:CGRectMake(0, 0, Screen_W, height)];
    if (self) {
        self.layer.masksToBounds = YES;
        self.layer.cornerRadius = 16.f;
        [self addSubview:self.bgView];
        [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
        [self addSubview:self.rightIconView];
        [self.rightIconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(146, 98));
            make.top.mas_equalTo(0);
            make.right.mas_equalTo(0);
        }];
    }
    return self;
}

#pragma mark - Getter

- (UIImageView *)bgView {
    if (!_bgView) {
        _bgView = [[UIImageView alloc] init];
        _bgView.image = [GCModuleService imageNamed:@"AlertBg"];
        _bgView.contentMode = UIViewContentModeScaleToFill;
    }
    return _bgView;
}

- (UIImageView *)rightIconView {
    if (!_rightIconView) {
        _rightIconView = [[UIImageView alloc] init];
        _rightIconView.image = [GCIMModuleService imageNamed:@"family_ranking_icon_heart"];
        _rightIconView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _rightIconView;
}

@end
