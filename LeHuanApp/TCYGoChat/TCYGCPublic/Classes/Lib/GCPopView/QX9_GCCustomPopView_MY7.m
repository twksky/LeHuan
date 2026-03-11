//
//  CommentsPopView.m
//
//  Created by YuFei
//  Copyright © 2018年  All rights reserved.
//

#import "QX9_GCCustomPopView_MY7.h"

#define RGBA(r, g, b,a)     [UIColor colorWithRed:r/255.0 green:g/255.0 blue:b/255.0 alpha:a]

@interface QX9_GCCustomPopView_MY7 () <UIGestureRecognizerDelegate>

@property (nonatomic, strong) UIImageView * headerIconV;
@property (nonatomic, strong) UIView                           *container;
@property (nonatomic, strong) UIButton *closeBtn;

@property (nonatomic, strong) UIPanGestureRecognizer *panGestureRecognizer;
@property (nonatomic, strong) UIPanGestureRecognizer *panHeaderGestureRecognizer;
@property (nonatomic, strong) UITapGestureRecognizer *tapGestureRecognizer;
//当前正在拖拽的是否是tableView
@property (nonatomic, assign) BOOL isDragScrollView;
@property (nonatomic, strong) UIScrollView *scrollerView;
//向下拖拽最后时刻的位移
@property (nonatomic, assign) CGFloat lastDrapDistance;


@property (nonatomic, strong) NSString * dragHeaderIconName;
@property (nonatomic, strong) NSString * dragSelHeaderIconName;

@property (nonatomic, assign) BOOL isIgnoreView;

@property (nonatomic, copy) void(^disBlk)(void);

@property (nonatomic, assign) BOOL isAutoDis;
@property (nonatomic, assign) CGFloat disDuration;

@end


@implementation QX9_GCCustomPopView_MY7


+ (instancetype)popViewWithContainer:(UIView *)container {
    QX9_GCCustomPopView_MY7 *view = [[QX9_GCCustomPopView_MY7 alloc] initAutoHeightWithFrame:[UIScreen mainScreen].bounds dragHeaderIconName:@"RectangleForPop" dragSelHeaderIconName:nil container:container];
    return view;
}

- (instancetype)initAutoHeightWithFrame:(CGRect)frame dragHeaderIconName:(NSString *)dragHeaderIconName dragSelHeaderIconName:(NSString *)dragSelHeaderIconName container:(UIView *)container {
    self = [super initWithFrame:frame];
    if (self) {
        self.isDragScrollView = NO;
        self.lastDrapDistance = 0.0;
        self.frame = frame;
        self.backgroundColor = [UIColor colorWithWhite:0 alpha:0.5];
        UITapGestureRecognizer *tapGestureRecognizer = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleGuesture:)];
        self.tapGestureRecognizer = tapGestureRecognizer;
        tapGestureRecognizer.delegate = self;
        
        [self addGestureRecognizer:tapGestureRecognizer];
        
        
        self.container  = container;

        CGRect newFrame = self.container.frame;
        newFrame.origin.y = CGRectGetHeight(frame);
        self.container.frame = newFrame;
        [self addSubview:self.container];

        UIImage * dragHeaderIcon = [UIImage imageNamed:dragHeaderIconName];
        
        self.dragHeaderIconName = dragHeaderIconName;
        self.dragSelHeaderIconName = dragSelHeaderIconName;
        
        if (dragHeaderIcon) {
            UIImageView * headerIconV = [[UIImageView alloc] initWithFrame:CGRectMake(0, frame.size.height, 40, 15)];
            headerIconV.image = dragHeaderIcon;
            headerIconV.contentMode = UIViewContentModeScaleAspectFit;
            
            CGRect newFrame = headerIconV.frame;
            newFrame.origin.x = CGRectGetWidth(frame)/2 - CGRectGetWidth(headerIconV.frame)/2;
            newFrame.origin.y = CGRectGetMidY(self.container.frame) - CGRectGetHeight(headerIconV.frame);
            headerIconV.frame = newFrame;
            
            headerIconV.userInteractionEnabled = YES;
            [self addSubview:headerIconV];
            self.headerIconV = headerIconV;
            
            headerIconV.backgroundColor = [UIColor clearColor];
        }
        
        //添加拖拽手势
        self.panGestureRecognizer = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(pan:)];
        [self.container addGestureRecognizer:self.panGestureRecognizer];
        
        self.panGestureRecognizer.delegate = self;
        
        if (self.headerIconV) {
            self.panHeaderGestureRecognizer = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(pan:)];
            [self.headerIconV addGestureRecognizer:self.panHeaderGestureRecognizer];
            self.panHeaderGestureRecognizer.delegate = self;
        }
       

        
    }
    return self;
}

/// 底部弹窗 自动消失
/// @param frame 容器大小
/// @param container 内容
- (instancetype)initAutoDisWithFrame:(CGRect)frame container:(UIView *)container bottomOffset:(CGFloat)bottomOffset dismisDuration:(CGFloat)dismisDuration {
    self = [super initWithFrame:frame];
    if (self) {
        
        self.isAutoDis = YES;
        self.disDuration = dismisDuration;
        
        self.isDragScrollView = NO;
        self.lastDrapDistance = 0.0;
        self.frame = frame;
        self.backgroundColor = RGBA(0, 0, 0, 0.5);
        UITapGestureRecognizer *tapGestureRecognizer = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleGuesture:)];
        self.tapGestureRecognizer = tapGestureRecognizer;
        tapGestureRecognizer.delegate = self;
        
        [self addGestureRecognizer:tapGestureRecognizer];
     
        self.container  = container;
    
        CGRect newFrame = self.container.frame;
        newFrame.origin.y = CGRectGetHeight(frame) - bottomOffset;
        self.container.frame = newFrame;
        [self addSubview:self.container];
        //添加拖拽手势
        self.panGestureRecognizer = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(pan:)];
        [self.container addGestureRecognizer:self.panGestureRecognizer];
        
        self.panGestureRecognizer.delegate = self;
    }
    return self;
}
/// 底部弹窗 自动消失
/// @param frame 容器大小
/// @param container 内容
+ (instancetype)popViewAutoDisWithFrame:(CGRect)frame container:(UIView *)container bottomOffset:(CGFloat)bottomOffset autoDisDuration:(CGFloat)autoDisDuration {
    QX9_GCCustomPopView_MY7 *view = [[QX9_GCCustomPopView_MY7 alloc] initAutoDisWithFrame:frame container:container bottomOffset:bottomOffset dismisDuration:autoDisDuration];
    return view;
    
}
#pragma mark- Get
+ (UIViewController *)getCurrentVC {
    UIWindow * window = [[UIApplication sharedApplication] keyWindow];
    if (window.windowLevel != UIWindowLevelNormal){
        NSArray *windows = [[UIApplication sharedApplication] windows];

        for(UIWindow * tmpWin in windows){

            if (tmpWin.windowLevel == UIWindowLevelNormal){

                window = tmpWin;

                break;

            }

        }

    }

    UIViewController *result = window.rootViewController;

    while (result.presentedViewController) {
        result = result.presentedViewController;
    }
    if ([result isKindOfClass:[UITabBarController class]]) {
        result = [(UITabBarController *)result selectedViewController];
    }
    if ([result isKindOfClass:[UINavigationController class]]) {
        result = [(UINavigationController *)result topViewController];
    }
    return result;
}

+ (UITabBarController *)getTabBarVC {
    UIWindow * window = [[UIApplication sharedApplication] keyWindow];
    if (window.windowLevel != UIWindowLevelNormal){
        NSArray *windows = [[UIApplication sharedApplication] windows];

        for(UIWindow * tmpWin in windows){

            if (tmpWin.windowLevel == UIWindowLevelNormal){

                window = tmpWin;

                break;

            }

        }

    }
    UIViewController *result = window.rootViewController;
    if ([result isKindOfClass:[UITabBarController class]]) {
        return (UITabBarController *)result;
    }
    return nil;
}

#pragma mark - Action

//update method
- (void)showToView:(UIView *)view{
    
    [self removeFromSuperview];
    [view addSubview:self];
    [UIView animateWithDuration:0.15f
                          delay:0.0f
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{
        
        
        CGRect frame = self.container.frame;
        frame.origin.y = frame.origin.y - frame.size.height;
        self.container.frame = frame;
        
        [self updateHeaderIconVAndIsSel:NO];
        
    }  completion:^(BOOL finished) {
        if (self.isAutoDis) {
            [self performSelector:@selector(dismiss) withObject:nil afterDelay:self.disDuration];
        }
    }];
    
   
    
}

- (void)dismiss {
    
    [UIView animateWithDuration:0.15f
                          delay:0.0f
                        options:UIViewAnimationOptionCurveEaseIn
                     animations:^{
        CGRect frame = self.container.frame;
        frame.origin.y = frame.origin.y + frame.size.height;
        self.container.frame = frame;
        
        [self updateHeaderIconVAndIsSel:NO];
        
    } completion:^(BOOL finished) {
        !self.disBlk?:self.disBlk();
        [self removeFromSuperview];
        
    }];
}

- (void)dismissCompleteWithBlk:(void(^)(void))blk {
    self.disBlk = blk;
}

#pragma mark - UIGestureRecognizerDelegate
//1
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch {
    
    if(gestureRecognizer == self.panGestureRecognizer) {
        UIView *touchView = touch.view;
        while (touchView != nil) {
            for (Class class in self.ignoreClassArr) {
                if([touchView isMemberOfClass:class]) {
                    self.isIgnoreView = YES;
                    return YES;
                }
            }
            
            if([touchView isKindOfClass:[UIScrollView class]]) {
                self.isIgnoreView = NO;
                self.isDragScrollView = YES;
                self.scrollerView = (UIScrollView *)touchView;
                break;
            } else if(touchView == self.container) {
                self.isIgnoreView = NO;
                self.isDragScrollView = NO;
                break;
            }
            touchView = [touchView nextResponder];
        }
    }
    if(gestureRecognizer == self.panHeaderGestureRecognizer) {
        UIView *touchView = touch.view;
        while (touchView != nil) {
            if(touchView == self.headerIconV) {
                self.isDragScrollView = NO;
                break;
            }
            touchView = [touchView nextResponder];
        }
    }
    return YES;
}

//2.
- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)gestureRecognizer {
    if(gestureRecognizer == self.tapGestureRecognizer) {
        //如果是点击手势
        CGPoint point = [gestureRecognizer locationInView:_container];
        if([_container.layer containsPoint:point] && gestureRecognizer.view == self) {
            return NO;
        }
    } else if(gestureRecognizer == self.panGestureRecognizer){
        //如果是自己加的拖拽手势
        NSLog(@"gestureRecognizerShouldBegin");
    }
    return YES;
}

//3. 是否与其他手势共存，一般使用默认值(默认返回NO：不与任何手势共存)
- (BOOL)gestureRecognizer:(UIPanGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer {
    if(gestureRecognizer == self.panGestureRecognizer) {
        if ([otherGestureRecognizer isKindOfClass:NSClassFromString(@"UIScrollViewPanGestureRecognizer")] || [otherGestureRecognizer isKindOfClass:NSClassFromString(@"UIPanGestureRecognizer")] ) {
            if([otherGestureRecognizer.view isKindOfClass:[UIScrollView class]] ) {
                
                return YES;
            }
            
        }
    }
    return NO;
}

//拖拽手势
- (void)pan:(UIPanGestureRecognizer *)panGestureRecognizer {
    // 获取手指的偏移量
    if (!self.canDrag) {
        return;
    }
    if (self.isIgnoreView) {
        return;
    }
    
    CGPoint transP = [panGestureRecognizer translationInView:self.container];
    if(self.isDragScrollView) {
        //如果当前拖拽的是tableView
        if(self.scrollerView.contentOffset.y <= 0) {
            //如果tableView置于顶端
            if(transP.y > 0) {
                //如果向下拖拽
                self.scrollerView.contentOffset = CGPointMake(0, 0 );
                self.scrollerView.panGestureRecognizer.enabled = NO;
                self.scrollerView.panGestureRecognizer.enabled = YES;
                self.isDragScrollView = NO;
                //向下拖
                self.container.frame = CGRectMake(self.container.frame.origin.x, self.container.frame.origin.y + transP.y, self.container.frame.size.width, self.container.frame.size.height);
                
                [self updateHeaderIconVAndIsSel:NO];
            } else {
                //如果向上拖拽
            }
        }
    } else {

        
        if(transP.y > 0) {
            //向下拖
            self.container.frame = CGRectMake(self.container.frame.origin.x, self.container.frame.origin.y + transP.y, self.container.frame.size.width, self.container.frame.size.height);
            [self updateHeaderIconVAndIsSel:YES];
            
        } else if(transP.y < 0 && self.container.frame.origin.y > (self.frame.size.height - self.container.frame.size.height)){
            //向上拖
            self.container.frame = CGRectMake(self.container.frame.origin.x, (self.container.frame.origin.y + transP.y) > (self.frame.size.height - self.container.frame.size.height) ? (self.container.frame.origin.y + transP.y) : (self.frame.size.height - self.container.frame.size.height), self.container.frame.size.width, self.container.frame.size.height);
            
            [self updateHeaderIconVAndIsSel:YES];
        } else {
            
        }
    }
    
    [panGestureRecognizer setTranslation:CGPointZero inView:self.container];
    if(panGestureRecognizer.state == UIGestureRecognizerStateEnded) {
        
        self.headerIconV.image = [UIImage imageNamed:@"03"];
        
        NSLog(@"transP : %@",NSStringFromCGPoint(transP));
        if(self.lastDrapDistance > 10 && self.isDragScrollView == NO) {
            //如果是类似轻扫的那种
            [self dismiss];
        } else {
            
            if (self.isAutoDis) {
                [self dismiss];
                return;
            }
            
            //如果是普通拖拽
            if(self.container.frame.origin.y >= [UIScreen mainScreen].bounds.size.height - self.container.frame.size.height/2) {
                [self dismiss];
            } else {
                [UIView animateWithDuration:0.15f
                                      delay:0.0f
                                    options:UIViewAnimationOptionCurveEaseOut
                                 animations:^{
                    CGRect frame = self.container.frame;
                    frame.origin.y = self.frame.size.height - self.container.frame.size.height;
                    self.container.frame = frame;
                    
                    [self updateHeaderIconVAndIsSel:NO];
                }
                                 completion:^(BOOL finished) {
                    NSLog(@"结束");
                }];
            }
        }
    }
    self.lastDrapDistance = transP.y;
}

//点击手势
- (void)handleGuesture:(UITapGestureRecognizer *)sender {
    
    CGPoint point = [sender locationInView:_container];
    if(![_container.layer containsPoint:point] && sender.view == self) {
        [self dismiss];
        return;
    }
}

- (void)updateHeaderIconVAndIsSel:(BOOL)isSel {
    if (self.headerIconV) {
        CGRect newFrame = self.headerIconV.frame;
        newFrame.origin.y = self.container.frame.origin.y - CGRectGetHeight(self.headerIconV.frame);
        self.headerIconV.frame = newFrame;
        if (isSel) {
            self.headerIconV.image = [UIImage imageNamed:self.dragSelHeaderIconName?:self.dragHeaderIconName];
        } else {
            self.headerIconV.image = [UIImage imageNamed:self.dragHeaderIconName];
        }
    }
}

#pragma mark - lazyLoad

- (void)dealloc {
    [[NSNotificationCenter defaultCenter]removeObserver:self];
    
}

#pragma mark- Getting
- (NSMutableArray <Class> *)ignoreClassArr {
    if (!_ignoreClassArr) {
        _ignoreClassArr = [NSMutableArray array];
    }
    return _ignoreClassArr;
}


@end









