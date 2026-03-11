//
//  MWTestViewController.m
//  MWUIKit_Example
//
//  Created by alfie on 2022/3/27.
//  Copyright © 2022 Alfie. All rights reserved.
//

#import "MWTestViewController.h"
#import <MWUIKit/MWTransitionAnimator.h>
#import <Lottie/Lottie.h>

@interface MWTestViewController ()

/** 转场动画 */
@property (nonatomic, strong) MWTransitionAnimator *transitionAnimator;

/** table */
@property (nonatomic, strong) UITableView          *tableView;
@end

@implementation MWTestViewController

- (instancetype)init {
    if (self = [super init]) {
//        self.transitionAnimator = MWTransitionAnimator.new;
//        self.transitionAnimator.interactiveRectEdge = MWTransitionInteractiveOptionsDown | MWTransitionInteractiveOptionsEdgeLeft;
//        self.transitionAnimator.duration = 1.f;
//        self.transitionAnimator.presentedVcCornerRadius = 24.f;
//        static CGFloat height = 200;
//        height += 100;
//        if (height > 700) {
//            height = 300;
//        }
//        self.transitionAnimator.presentedVcPresentEndFrame = CGRectMake(0, UIScreen.mainScreen.bounds.size.height - height, UIScreen.mainScreen.bounds.size.width, height);
//        self.transitioningDelegate = self.transitionAnimator;
    }
    return self;
}
- (void)pushAction {
    MWTestViewController *vc = MWTestViewController.new;
    [self.navigationController pushViewController:vc animated:YES];
}
- (void)popAction {
    [self.navigationController popViewControllerAnimated:YES];
}


- (void)viewDidLoad {
    [super viewDidLoad];
//    self.view.frame = CGRectMake(0, UIScreen.mainScreen.bounds.size.height - 300, UIScreen.mainScreen.bounds.size.width, 300);
    CGFloat red = ( arc4random() % 255 / 255.0 );
    CGFloat green = ( arc4random() % 255 / 255.0 );
    CGFloat blue = ( arc4random() % 255 / 255.0 );
    self.view.backgroundColor = UIColor.blackColor;
    UIView *view = UIView.new;
    view.backgroundColor = [UIColor colorWithRed:red green:green blue:blue alpha:1.0];
    view.frame = CGRectMake(0, 150, self.view.frame.size.width, 300);
    [self.view addSubview:view];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"push" style:(UIBarButtonItemStylePlain) target:self action:@selector(pushAction)];
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Pop" style:(UIBarButtonItemStylePlain) target:self action:@selector(popAction)];
    
    
    self.tableView = [[UITableView alloc] initWithFrame:self.view.bounds style:(UITableViewStylePlain)];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    [self.view addSubview:self.tableView];
    
    LOTAnimationView *animationView;
    if (!animationView) {
        animationView =  LOTAnimationView.new;
        [animationView setAnimationNamed:@"bubble" inBundle:NSBundle.mainBundle];
        animationView.contentMode =  UIViewContentModeCenter;
        animationView.frame = CGRectMake(0, 100, UIScreen.mainScreen.bounds.size.width, 200);
        animationView.loopAnimation = YES;
//        animationView setTransform:(CGAffineTransform)
        [self.view addSubview:animationView];
        [animationView playWithCompletion:nil];
    }
    
    LOTAnimationView *animationView2;
    if (!animationView2) {
        animationView2 =  LOTAnimationView.new;
        [animationView2 setAnimationNamed:@"bubble" inBundle:NSBundle.mainBundle];
//        animationView.contentMode =  UIViewContentModeScaleAspectFill;
        animationView2.frame = CGRectMake(0, 350, UIScreen.mainScreen.bounds.size.width, 200);
        animationView2.loopAnimation = YES;
        animationView2.isCustom = YES;
//        animationView setTransform:(CGAffineTransform)
        [self.view addSubview:animationView2];
        [animationView2 playWithCompletion:nil];
    }
}

- (nullable id <UIViewControllerInteractiveTransitioning>)navigationController:(UINavigationController *)navigationController
                                   interactionControllerForAnimationController:(id <UIViewControllerAnimatedTransitioning>) animationController API_AVAILABLE(ios(7.0)) {
    return self.transitionAnimator;
}

- (nullable id <UIViewControllerAnimatedTransitioning>)navigationController:(UINavigationController *)navigationController
                                            animationControllerForOperation:(UINavigationControllerOperation)operation
                                                         fromViewController:(UIViewController *)fromVC
                                                           toViewController:(UIViewController *)toVC  API_AVAILABLE(ios(7.0)) {
    return [self.transitionAnimator animationNavigationControllerOperation:operation];
}



#pragma mark - UITableViewDelegate
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [self.tableView dequeueReusableCellWithIdentifier:@"UITableViewCell"];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:(UITableViewCellStyleDefault) reuseIdentifier:@"UITableViewCell"];
        cell.textLabel.text = [NSString stringWithFormat:@"第%lu个Cell", indexPath.row];

    }
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 200;
}


@end
