//
//  MWProgressView.m
//  MWUIKit
//
//  Created by apple on 2022/1/28.
//

#import "MWProgressView.h"

/// 样式类型
typedef NS_ENUM(NSUInteger, MWProgressType) {
    MWProgressTypeAnimation, ///< 动画转圈类型
};


@interface MWProgressView ()

/** 样式类型 */
@property (nonatomic, assign) MWProgressType     type;

@end


@implementation MWProgressView

#pragma mark - 生命周期
- (void)removeFromSuperview {
    [self stopAnimating];
    [super removeFromSuperview];
}


#pragma mark - 动画转圈类型
+ (instancetype)animationView:(UIImage *)image {
    if (!image) return nil;
    MWProgressView *progressView = MWProgressView.new;
    progressView.type = MWProgressTypeAnimation;
    progressView.layer.contents = (__bridge id)image.CGImage;
    return progressView;
}

- (void)startAnimating {
    if (self.type != MWProgressTypeAnimation) return;
    self.hidden = NO;
    CABasicAnimation *animation = [CABasicAnimation animationWithKeyPath:@"transform.rotation"];
    animation.fromValue = (id) 0;
    animation.toValue = @(M_PI*2);
    animation.duration = 1;
//    animation.timingFunction = linearCurve;
    animation.removedOnCompletion = NO;
    animation.repeatCount = INFINITY;
    animation.fillMode = kCAFillModeForwards;
    animation.autoreverses = NO;
    [self.layer addAnimation:animation forKey:@"rotate"];
}


- (void)stopAnimating {
    if (self.type != MWProgressTypeAnimation) return;
    self.hidden = YES;
    [self.layer removeAllAnimations];
}



@end
