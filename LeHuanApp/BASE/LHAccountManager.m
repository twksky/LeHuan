//
//  LHAccountManager.m
//  LeHuanApp
//
//  Created by twksky on 2025/2/17.
//

#import "LHAccountManager.h"

@implementation LHAccountManager

+(void)lh_config_login:(NSString *)str{
    
    // 将字符串转换为 NSData
    NSData *jsonData = [str dataUsingEncoding:NSUTF8StringEncoding];

    NSError *error;
    NSDictionary *dictionary = [NSJSONSerialization JSONObjectWithData:jsonData
                                                                options:NSJSONReadingMutableContainers
                                                                  error:&error];
    if (!error) {
        NSLog(@"转换成功: %@", dictionary);
    } else {
        NSLog(@"转换失败: %@", error.localizedDescription);
    }
    NSNumber *authKey = [dictionary valueForKey:@"authKey"];
    if (authKey) MWCache.authKey = authKey;
    int64_t offlineTime = [[dictionary valueForKey:@"offlineTime"] longLongValue];
    if (MWCache.offlineTime < offlineTime) {
        MWCache.offlineTime = offlineTime;
    }
    MWCache.user = [TAUserModel yy_modelWithDictionary:[dictionary valueForKey:@"user"]];
    
    LHLog(@"QX9_GCHomeViewController_MY7-----test-无法打开数据库:%@",dictionary);
    LHLog(@"QX9_GCHomeViewController_MY7-----test-无法打开数据库:%zd-%@",MWCache.user.userId,MWCache.user);
    
}
+(void)lh_config_logout{
    MWCache.authKey = nil;
    MWCache.user = nil;
}

@end
