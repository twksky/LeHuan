//
//  MWViewController.m
//  MWAlerter
//
//  Created by yxh418983798 on 12/24/2020.
//  Copyright (c) 2020 yxh418983798. All rights reserved.
//

#import "MWViewController.h"
#import <MWAlerter/MWAlerter.h>  

@interface MWViewController ()

@end

@implementation MWViewController

- (void)viewDidLoad
{
    [super viewDidLoad];
//    MWMenuStyle *s = MWMenuStyle.new;
//    s.responseEventOutside = YES;
//    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//        MWMenuItem *item1 = [MWMenuItem itemWithTitle:@"静音播放" image:nil target:self selector:@selector(hah) userInfo:nil];
//        MWMenuItem *item2 = [MWMenuItem itemWithTitle:@"呵呵" image:nil target:nil selector:nil userInfo:nil];
//        MWMenuItem *item3 = [MWMenuItem itemWithTitle:@"嘿嘿嘿嘿" image:nil target:nil selector:nil userInfo:nil];
//        [MWAlerter alertMenuItems:@[item1, item2, item3] style:nil anchorPoint:CGPointMake(100, 500)];
//    });
    
	// Do any additional setup after loading the view, typically from a nib.
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    
//    [MWAlerter alertBottomStyleWithTitle:@"测试" message:@"来了" leftTitle:@"取消" leftAction:nil rightTitle:@"去掉的" rightAction:nil touchHide:YES];
    
    NSLog(@"-------------------------- touch --------------------------");
}



- (void)hah {
    NSLog(@"-------------------------- haha --------------------------");
}
@end
