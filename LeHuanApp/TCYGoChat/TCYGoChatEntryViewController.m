
//
//  TCYGoChatEntryViewController.m
//  LeHuanApp
//
//  同城功能入口
//

#import "TCYGoChatEntryViewController.h"

@interface TCYGoChatEntryViewController ()

@end

@implementation TCYGoChatEntryViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"同城";
    self.view.backgroundColor = [UIColor whiteColor];
    
    // 添加返回按钮
    UIBarButtonItem *backButton = [[UIBarButtonItem alloc] initWithTitle:@"返回"
                                                           style:UIBarButtonItemStylePlain
                                                          target:self
                                                          action:@selector(backAction)];
    self.navigationItem.leftBarButtonItem = backButton;
    
    // 添加提示标签
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectZero];
    label.text = @"同城功能模块";
    label.font = [UIFont systemFontOfSize:24 weight:UIFontWeightMedium];
    label.textAlignment = NSTextAlignmentCenter;
    label.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:label];
    
    [NSLayoutConstraint activateConstraints:@[
        [label.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [label.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],
        [label.leadingAnchor constraintGreaterThanOrEqualToAnchor:self.view.leadingAnchor constant:20],
        [label.trailingAnchor constraintLessThanOrEqualToAnchor:self.view.trailingAnchor constant:-20],
    ]];
    
    // 注意：这里需要在后续实现具体的同城业务入口
    // 例如：TabBar、页面跳转等
}

- (void)backAction {
    [self.navigationController popViewControllerAnimated:YES];
}

@end
