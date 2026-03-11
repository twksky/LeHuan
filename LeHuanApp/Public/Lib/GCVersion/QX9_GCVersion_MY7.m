//
//  GCVersion.m
//  GCLogin
//
//  Created by pst on 2022/1/20.
//

#import "QX9_GCVersion_MY7.h"

@implementation QX9_GCVersion_MY7
+ (NSString *)version {
    NSDictionary *infoDictionary = [[NSBundle mainBundle] infoDictionary];
    NSString *app_Version = [infoDictionary objectForKey:@"CFBundleShortVersionString"];
    NSArray *array = [app_Version componentsSeparatedByString:@"."];
    NSInteger innV = 1;
    if (array.count == 2) {
        NSInteger fir = [array[0] integerValue] * 10000;
        NSInteger sec = [array[1] integerValue] * 100;
        innV = fir + sec;
    } else if (array.count == 3) {
        NSInteger fir = [array[0] integerValue] * 10000;
        NSInteger sec = [array[1] integerValue] * 100;
        NSInteger thr = [array[2] integerValue];
        innV = fir + sec + thr;
    }
    
    NSString *version = [NSString stringWithFormat:@"%ld", innV];
    return version;
}


+ (NSString *)originVersion
{
    NSDictionary *infoDictionary = [[NSBundle mainBundle] infoDictionary];
    NSString *app_Version = [infoDictionary objectForKey:@"CFBundleShortVersionString"];
    return app_Version;
}

@end
