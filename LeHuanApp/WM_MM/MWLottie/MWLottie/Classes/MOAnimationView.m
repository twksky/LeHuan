//
//  MOAnimationView.m
//  MWLottie
//
//  Created by apple on 2022/4/18.
//

#import "MOAnimationView.h"

@implementation MOAnimationView

- (instancetype)makeAnimationWithName:(NSString *)animationName subdirectory:(NSString *)subdir bundle:(NSBundle *)bundle {
    [self attachFileName:animationName bundle:bundle];
//    [self.animationView configAnimationWithName:animationName subdirectory:subdir bundle:bundle];
    return self;
}

- (instancetype)makeAnimationWithName:(NSString *)animationName filePath:(NSString *)filePath {
    [self attachFileName:animationName bundle:NSBundle.mainBundle];
    return self;
}

- (instancetype)makebackgroundBehavior:(MOLottieBehaviorType)backgroundBehavior {
    self.backgroundBehavior = (MWLottieBackgroundBehavior)backgroundBehavior;
    return self;
}

- (instancetype)makeContentModel:(UIViewContentMode)contentModel {
    self.contentMode = contentModel;
    return self;
}

- (void)playWithPlayTimes:(CGFloat)playTimes completeBlock:(void (^)(BOOL complete))complete {
    self.loopAnimationCount = playTimes > 0 ? playTimes : -1;
    [self playWithCompletion:complete];
}

- (void)playFromProgress:(CGFloat)fromProgress toProgress:(CGFloat)toProgress playTimes:(CGFloat)playTimes completeBlock:(void (^)(BOOL complete))complete {
    self.loopAnimationCount = playTimes > 0 ? playTimes : -1;
    [self playFromProgress:fromProgress toProgress:toProgress completion:complete];
}

- (void)playFromFrame:(CGFloat)fromFrame toFrame:(CGFloat)toFrame playTimes:(CGFloat)playTimes
        completeBlock:(void (^)(BOOL complete))complete {
    self.loopAnimationCount = playTimes > 0 ? playTimes : -1;
    [self playFromFrame:fromFrame toFrame:toFrame completion:complete];
}

@end
