//
//  MWViewController.m
//  MWCache
//
//  Created by yxh418983798 on 08/23/2020.
//  Copyright (c) 2020 yxh418983798. All rights reserved.
//

#import "MWViewController.h"
#import "MWModel.h"
#import "MWCache+Disk.h"

@interface MWViewController ()

@end

@implementation MWViewController
+ (NSString *)userId {
    return @"1";
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    MWCache.delegate = self.class;

    // 不解析38.1
    // 提前解析url 5.1
    // 提前解析 + item缓存数据 2.9
    
    // 测试Disk 主线程 1万 * 10次循环
    // 写入10万条数据，272毫秒
    // 读取10万条数据，59毫秒
    // 同时读写10万条数据，324毫秒
    
    // 测试Memory 主线程 10 * 1万次循环
    // 写入10万条数据，35毫秒
    // 读取10万条数据，32.4毫秒
    // 同时读写10万条数据，66.9毫秒
    
//    NSMutableDictionary *dic1 = NSMutableDictionary.dictionary;
//    NSMutableArray *array = NSMutableArray.array;
//    for (int i = 0; i < 100; i++) {
//        MWModel *model = MWModel.new;
//        model.name = [NSString stringWithFormat:@"aasidhioauhdioahsiodhjiahjsidhioahsoidhaiohdiahsiodhiahsiodhiahsiodhaioshdioashoidzhiaosohdoihassd%d", i];
//        [array addObject:model];
//        [dic1 setObject:@(i) forKey:[NSString stringWithFormat:@"asd%d", i]];
//    }
//
//
//    MWCache.dataArray = array;
////    MWCache.dic = dic1;
//    dispatch_queue_t queue = dispatch_queue_create("aaa", DISPATCH_QUEUE_SERIAL);
//
//    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//        NSTimeInterval t1 = NSDate.date.timeIntervalSince1970 * 1000;
//    //    dispatch_async(queue, ^{
//
//        for (int i = 0; i < 10000; i++) {
//    //        __block NSDictionary *dic;
//    //        NSTimeInterval t3 = NSDate.date.timeIntervalSince1970 * 1000;
//    //        dispatch_async(queue, ^{
//    //            NSTimeInterval t4 = NSDate.date.timeIntervalSince1970 * 1000;
//    //            NSLog(@"开辟时间：%g", t4 - t3);
//    //            dic = MWCache.dic;
//    //            dic1;
//    //            MWCache.dic = dic1;
//    //        @autoreleasepool {
//    //        NSArray *aa = [NSUserDefaults.standardUserDefaults objectForKey:@"dataArray"];// 0.01
//                NSArray *aa = MWCache.dataArray; // 0.06
//    //            MWCache.dataArray = array;
//
//    //        }
//    //        MWCache.dataArray = MWCache.dataArray;
//
//    //        });
//
//    //            dispatch_barrier_sync(queue, ^{
//    //
//    //            });
//        }
//    //    });
//    //
//    //    dispatch_barrier_sync(queue, ^{
//    //
//    //    });
//    //    NSLog(@"-------------------------- 222 --------------------------");
//        NSTimeInterval t2 = NSDate.date.timeIntervalSince1970 * 1000;
//
//        NSLog(@"时间1：%g, %g", t2 - t1, (t2 - t1)/10000.0);
//    });
//
//
    
    
    MWModel *model = MWModel.new;
    model.name = @"33";
    model.aa = 1;
    MWCache.data = model;
    MWCache.dataArray = @[model, model];
    MWCache.dic = [@{@"aa" : @"bb"} mutableCopy];

    MWCache.boolCache = YES;
//    MWCache.data = model;

    MWModel *mm = MWCache.data;
    model = MWCache.data;
    MWCache.color1 = nil;
    NSLog(@"-------------------------- 读取布尔数据：%d", MWCache.boolCache);
    NSLog(@"-------------------------- 读取int数据：%d", MWCache.intCache);
    NSLog(@"-------------------------- 读取浮点数据：%g", MWCache.floatCache.floatValue);
    NSLog(@"-------------------------- 读取字符串数据：%@", MWCache.stringCache);
    NSLog(@"-------------------------- 读取自定义数据：%@", MWCache.data.name);
    NSLog(@"-------------------------- 读取自定义数组数据：%@", MWCache.dataArray);
    NSLog(@"-------------------------- 读取字典数据：%@", MWCache.dic);

}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
