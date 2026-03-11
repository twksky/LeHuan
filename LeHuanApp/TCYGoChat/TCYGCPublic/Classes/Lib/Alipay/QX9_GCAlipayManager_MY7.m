//
//  QX9_GCAlipayManager_MY7.m
//  AFBrowser
//
//  Created by Apple on 2024/3/16.
//

#import "QX9_GCAlipayManager_MY7.h"


@implementation QX9_GCAlipayManager_MY7



+ (void)addAlipayWithInfo:(NSString *)al_orderInfo
{
    
    
    NSString *appschemeUrl = @"qxtongchengpay";
    
    [[AlipaySDK defaultService] payOrder:al_orderInfo fromScheme:appschemeUrl callback:^(NSDictionary *resultDic) {
        if(resultDic){
            NSLog(@"%@",resultDic);
        }
    }];
}

@end
