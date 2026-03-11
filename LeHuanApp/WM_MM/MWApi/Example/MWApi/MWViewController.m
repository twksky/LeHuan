//
//  MWViewController.m
//  MWApi
//
//  Created by yxh418983798 on 05/24/2021.
//  Copyright (c) 2021 yxh418983798. All rights reserved.
//

#import "MWViewController.h"
#import <MWApi/MWApi.h>

@interface MWViewController ()

@end

@implementation MWViewController

- (void)viewDidLoad
{
    [super viewDidLoad];
    [[[[[[[[[MWApi new] makeTarget:self] makeBaseUrl:@"http://114.116.19.246:8080"] makeUrl:@"/renren-fast/app/login"]
             makeSuccessHandler:^(MWResponseModel *response) {
                    
                    NSLog(@"请求成功");
            //        NSData *data = response.data;
            //        NSError *error;
            //        NSDictionary *dict = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingAllowFragments error:&error];
            //        NSLog(@"请求成功：%@",dict);
            //        NSString *url = dict[@"url"];
            //        NSURL *photourl = [NSURL URLWithString:url];
            //        self.imgv.image = [UIImage imageWithData:[NSData dataWithContentsOfURL:photourl]];
            
        }] makeFailureHandler:^(MWResponseModel *response) {
            
            NSError *error = response.error;
            NSString *msg = response.msg;
            NSLog(@"请求失败:%@-%@",msg,error);
            
        }] makeCompletionHandler:^(MWResponseModel *response) {
            
            NSLog(@"请求完成");
            
        }] makeParameters:@{@"username":@"admin",@"pwd":@"123456"}] POST];
	// Do any additional setup after loading the view, typically from a nib.
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
