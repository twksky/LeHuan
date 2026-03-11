//
//  GCMomentLikeView.m
//  GCIM
//
//  Created by HuanZheng on 2022/1/19.
//

#import "QX9_GCMomentLikeView_MY7.h"
#import "GCMomentModuleService.h"
#import "GCPublic.h"

@interface QX9_GCMomentLikeView_MY7 ()
@property (nonatomic, strong) UIImageView *iconView;
@end

@implementation QX9_GCMomentLikeView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor whiteColor];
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
        _iconView.image = [UIImage imageNamed:@"home_greet_icon"];
        _iconView.layer.cornerRadius = self.size.height/2.0;
        _iconView.layer.masksToBounds = YES;
    }
    return _iconView;
}


//
- (void)setIsLiked:(BOOL)isLiked {
    _isLiked = isLiked;
    
    _iconView.image = [UIImage imageNamed:isLiked ? @"home_chat2_icon" : @"home_greet_icon"];
    
}

@end
