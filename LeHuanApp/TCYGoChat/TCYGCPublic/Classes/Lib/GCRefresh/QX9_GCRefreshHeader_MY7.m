//
//  GCRefreshHeader.m
//  GCPublic
//
//  Created by alfie on 2022/1/22.
//

#import "QX9_GCRefreshHeader_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCRefreshHeader_MY7()

@property (nonatomic, strong) MOAnimationView *animationView;

@end

@implementation QX9_GCRefreshHeader_MY7

- (MOAnimationView *)animationView {
    if (!_animationView) {
        _animationView = MOAnimationView.new;
        [_animationView makeAnimationWithName:@"refresh" subdirectory:@"Assets" bundle:GCModuleService.assetsBundle];
        _animationView.userInteractionEnabled = NO;
        [_animationView makebackgroundBehavior:MOLottieBehaviorTypePauseAndRestore];
        [_animationView makeContentModel:UIViewContentModeScaleAspectFill];
    }
    return _animationView;
}

- (void)prepare {
    [super prepare];
    self.mj_h = 50;
    [self addSubview:self.animationView];
}

- (void)placeSubviews {
    [super placeSubviews];
    self.animationView.frame = CGRectMake((self.mj_w-self.mj_h)/2.0, 0, self.mj_h, self.mj_h);
}

- (void)setState:(MJRefreshState)state {
    MJRefreshCheckState
    // 根据状态做事情
    if (state == MJRefreshStatePulling || state == MJRefreshStateRefreshing) {
        [self.animationView stop];
        [self.animationView playWithPlayTimes:0 completeBlock:^(BOOL complete) {
            
        }];
    } else if (state == MJRefreshStateIdle) {
        [self.animationView stop];
    }
}
  
@end

