//
//  GCBaseViewController.m
//  Pods
//
//  Created by alfie on 2022/1/11.
//

#import "GCBaseViewController.h"
#import <GCPublic/GCPublic.h>

@implementation GCBaseViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.whiteColor;
    self.automaticallyAdjustsScrollViewInsets = NO;
    self.popGestureRecognizerOption = MWPopGestureRecognizerOptionFullScreen;
    self.navigationItem.backBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"" style:UIBarButtonItemStylePlain target:nil action:nil];
    self.hidesNavigationBar = NO;
    self.statusBarStyle = MWStatusBarStyleDarkContent;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    GCLog(@"【viewWillAppear】 -- %@",NSStringFromClass([self class]));
    

    
}

- (void)viewWillDisappear:(BOOL)animated {
    [self.view endEditing:YES];
    [super viewWillDisappear:animated];
}

- (void)dealloc{
    GCLog(@"【♻️ dealloc ♻️】 %@",NSStringFromClass([self class]));
}


#pragma mark - 默认竖屏
- (BOOL)shouldAutorotate {
    return NO;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations{
    return UIInterfaceOrientationMaskPortrait;
}

- (UIInterfaceOrientation)preferredInterfaceOrientationForPresentation {
    return UIInterfaceOrientationPortrait;
}

- (UIStatusBarStyle)preferredStatusBarStyle {
    if (self.statusBarStyle == MWStatusBarStyleLightContent) return UIStatusBarStyleLightContent;
    return (@available(iOS 13.0, *)) ? UIStatusBarStyleDarkContent : UIStatusBarStyleDefault;
}

- (UIViewController *)childViewControllerForStatusBarStyle {
    UIViewController *childVc = self.navigationController.topViewController;
    return childVc == self ? nil : childVc;
}

@end
