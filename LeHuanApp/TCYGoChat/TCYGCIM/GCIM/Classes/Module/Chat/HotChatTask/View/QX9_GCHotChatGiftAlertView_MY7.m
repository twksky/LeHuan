//
//  GCHotChatGiftAlertView.m
//  GCIM
//
//  Created by HuanZheng on 2022/4/15.
//

#import "QX9_GCHotChatGiftAlertView_MY7.h"
#import "QX9_GCStrokeLabel_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCHotChatGiftAlertView_MY7 ()
//内容容器
@property (nonatomic, strong) UIView *contentView;
//模糊背景
@property (nonatomic, strong) UIImageView *bgView;
//礼物icon
@property (nonatomic, strong) UIImageView *giftIconView;
//礼物名字
@property (nonatomic, strong) UILabel *giftNameLabel;
//标题
@property (nonatomic, strong) QX9_GCStrokeLabel_MY7 *titleLabel;
@end

@implementation QX9_GCHotChatGiftAlertView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self addSubview:self.contentView];
        [self.contentView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(GCScaleFloat(279),GCScaleFloat(266)));
            make.top.mas_equalTo(GCScaleFloat(34));
            make.centerX.mas_equalTo(0);
        }];
        [self.contentView addSubview:self.bgView];
        [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];
        [self.contentView addSubview:self.giftIconView];
        self.giftIconView.frame = CGRectMake(GCScaleFloat(90), 61, 100, 100);
        [self.contentView addSubview:self.giftNameLabel];
        [self.giftNameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.mas_equalTo(0);
            make.left.right.mas_equalTo(0);
            make.top.mas_equalTo(161);
        }];
        [self.contentView addSubview:self.titleLabel];
        [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.mas_equalTo(0);
            make.left.right.mas_equalTo(0);
            make.top.equalTo(self.giftNameLabel.mas_bottom).offset(8);
        }];
    }
    return self;
}

/// 礼物icon
- (QX9_GCHotChatGiftAlertView_MY7 *(^)(NSString *))giftIconUrl {
    return ^QX9_GCHotChatGiftAlertView_MY7 * (NSString *url) {
        [self.giftIconView sd_setImageWithURL:[NSURL URLWithString:NoneNullString(url)]];
        return self;
    };
}

/// 礼物名字
- (QX9_GCHotChatGiftAlertView_MY7 *(^)(NSString *))giftName {
    return ^QX9_GCHotChatGiftAlertView_MY7* (NSString *name) {
        self.giftNameLabel.text = name;
        return self;
    };
}

- (void)showFromSuperView:(UIView *)superView giftIconTargetFrame:(CGRect)targetFrame cmpletion:(void(^)(void))completion {
    [superView addSubview:self];
    self.contentView.transform = CGAffineTransformScale(self.contentView.transform, 0.1, 0.1);
    [UIView animateWithDuration:0.3 animations:^{
        self.contentView.transform = CGAffineTransformIdentity;
    } completion:^(BOOL finished) {
        [UIView animateWithDuration:0.3 delay:2 options:UIViewAnimationOptionCurveEaseInOut animations:^{
            self.maskView.alpha = 0;
            self.titleLabel.alpha = 0;
            self.giftNameLabel.alpha = 0;
            self.giftIconView.frame = [self.contentView convertRect:targetFrame fromView:superView];
        } completion:^(BOOL finished) {
            !completion ?: completion();
            [self removeFromSuperview];
        }];
    }];
    
}

#pragma mark - Getter

- (UIImageView *)bgView {
    if (!_bgView) {
        _bgView = [[UIImageView alloc] init];
        _bgView.image = [GCIMModuleService imageNamed:@"hotchat_bg_alert"];
        _bgView.contentMode = UIViewContentModeScaleToFill;
    }
    return _bgView;
}

- (UIImageView *)giftIconView {
    if (!_giftIconView) {
        _giftIconView = [[UIImageView alloc] init];
        _giftIconView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _giftIconView;
}

- (UILabel *)giftNameLabel {
    if (!_giftNameLabel) {
        _giftNameLabel = [[UILabel alloc] init];
        _giftNameLabel.font = GCFont_GilroyRegular(10);
        _giftNameLabel.textColor = [UIColor colorWithHexString:@"#FFFFFF" alpha:0.5];
        _giftNameLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _giftNameLabel;
}

- (QX9_GCStrokeLabel_MY7 *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[QX9_GCStrokeLabel_MY7 alloc] init];
        _titleLabel.font = GCFont_GilroyRegular(14);
        _titleLabel.textColor = UIColor.whiteColor;
        _titleLabel.strokeColor = [UIColor colorWithHexString:@"#A170FF" alpha:0.73];
        _titleLabel.strokeWidth = 3;
        _titleLabel.layer.shadowRadius = 6;
        _titleLabel.layer.shadowColor = [UIColor colorWithHexString:@"#A170FF" alpha:1.0].CGColor;
        _titleLabel.layer.shadowOffset = CGSizeMake(0, 0);
        _titleLabel.layer.shadowOpacity = 1.0;
        _titleLabel.textAlignment = NSTextAlignmentCenter;
        _titleLabel.text = @"免费获得";
    }
    return _titleLabel;
}

- (UIView *)contentView {
    if (!_contentView) {
        _contentView = [[UIView alloc] init];
    }
    return _contentView;
}

@end
