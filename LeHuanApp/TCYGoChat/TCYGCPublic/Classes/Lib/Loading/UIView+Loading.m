//
//  UIView+Loading.m
//  AFBrowser
//
//  Created by Apple on 2023/7/24.
//

#import "UIView+Loading.h"
#import "MOAnimationView.h"
#import "GCModuleService.h"


//类 Loading的视图tag
#define  kGCLoadingViewTag 98986589


// 实例
#define  kGCInstLoadingViewTag 98986587

@implementation UIView (Loading)


#pragma mark - get window
+ (UIWindow *)topWindow {
    UIWindow *window = [[UIApplication sharedApplication].delegate window];
    if (!window) {
        window = [[[UIApplication sharedApplication] windows] lastObject];
    }
    if (window.windowLevel != UIWindowLevelNormal) {
        NSArray *windows = [[UIApplication sharedApplication] windows];
        for(UIWindow * tmpWin in windows) {
            if (tmpWin.windowLevel == UIWindowLevelNormal) {
                window = tmpWin;
                break;
            }
        }
    }
    return window;
}


+ (void)showLoading
{
    [self showLoading:@"" offsetY:0];
}

+ (void)hideLoading
{
    UIWindow *topWindow = [self topWindow];
    UIView *loadingView = (UIView *)[topWindow viewWithTag:kGCLoadingViewTag];
    if (loadingView) {
        //动画隐藏
        [loadingView removeFromSuperview];
    }
}

+ (void)showLoading:(NSString *)message
            offsetY:(CGFloat)offsetY
{
    
    UIWindow *topWindow = [self topWindow];
    
    //先移除上一次的Loading视图，解决连续调用导致的loading界面不显示
    //这句是解决连续调用的显示问题的关键，确保每次显示都是创建新的loading界面，避免上次的loading界面还存在从而导致相互影响
    [self removePreLoadingView:topWindow];
    
    
    //创建新的loading视图
    UIView *loadingView = [[UIView alloc] initWithFrame:CGRectZero];
    loadingView.tag = kGCLoadingViewTag;
    loadingView.layer.zPosition = 101;
    [topWindow addSubview:loadingView];
    [loadingView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(topWindow);
    }];
    
    UIView *hubView = [self customToastForHud];
    CGFloat hubWidth = hubView.size.width;
    CGFloat hubHeight = hubView.size.height;
    [loadingView addSubview:hubView];
    
    if(offsetY <= 0){
        [hubView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(loadingView.mas_centerY);
            make.centerX.equalTo(loadingView.mas_centerX);
            make.width.equalTo(@(hubWidth));
            make.height.equalTo(@(hubHeight));
        }];
    }else{
        [hubView mas_makeConstraints:^(MASConstraintMaker *make) {
            //make.centerY.equalTo(loadingView.mas_centerY);
            make.top.equalTo(loadingView.mas_top).offset(offsetY);
            make.centerX.equalTo(loadingView.mas_centerX);
            make.width.equalTo(@(hubWidth));
            make.height.equalTo(@(hubHeight));
        }];
    }

}

+ (void)removePreLoadingView:(UIWindow *)topWindow {
    //先移除上一次的Loading视图，解决连续调用导致的loading界面不显示
    UIView *loadingView = (UIView *)[topWindow viewWithTag:kGCLoadingViewTag];
    if (loadingView) {
        [loadingView removeFromSuperview];
    }
}




/// 返回自定义的默认Hud样式，如果不设置，默认为系统转圈样式
+ (UIView *)customToastForHud {
    MOAnimationView *animationView = [[MOAnimationView alloc] initWithFrame:CGRectMake(0, 0, 80, 80)];
    animationView.userInteractionEnabled = NO;
    [animationView makebackgroundBehavior:MOLottieBehaviorTypePauseAndRestore];
    [animationView makeContentModel:UIViewContentModeScaleAspectFill];
    [animationView makeAnimationWithName:@"loading" subdirectory:@"Assets" bundle:GCModuleService.assetsBundle];
    [animationView playWithPlayTimes:0 completeBlock:^(BOOL complete){}];
    return animationView;
}
@end
