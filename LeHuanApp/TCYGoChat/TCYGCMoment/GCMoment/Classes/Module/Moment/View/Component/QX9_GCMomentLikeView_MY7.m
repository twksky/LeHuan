//
//  GCMomentLikeView.m
//  GCIM
//
//  Created by HuanZheng on 2022/1/19.
//

#import "QX9_GCMomentLikeView_MY7.h"
#import <GCPublic/GCMomentModuleService.h>
#import <GCPublic/GCPublic.h>

@interface QX9_GCMomentLikeView_MY7 ()
@property (nonatomic, strong) UIImageView *iconView;
@end

@implementation QX9_GCMomentLikeView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self addSubview:self.iconView];
        [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)];
        [self addGestureRecognizer:tapGesture];
    }
    return self;
}

/// 点击事件
- (void)tapAction {
    !self.clickHandler ?: self.clickHandler();
}

#pragma mark - Getter

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.image = [GCMomentModuleService imageNamed:@"moment_icon_like"];
    }
    return _iconView;
}

- (void)setIsLiked:(BOOL)isLiked {
    _isLiked = isLiked;
    _iconView.image = [GCMomentModuleService imageNamed:isLiked ? @"moment_icon_gochat" : @"moment_icon_like"];
}

@end
