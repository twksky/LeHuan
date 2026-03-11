//
//  GCUrlConfigModel.m
//  GCPublic
//
//  Created by alfie on 2022/3/18.
//

#import "GCUrlConfigModel.h"
#import "MWCache+Disk.h"
#import <GCPublic/GCDefines_Main.h>

#define kCustomDebug   0
@implementation GCUrlConfigModel

+ (NSArray<NSString *> *)modelPropertyBlacklist {
    return @[@"isUpdateSuccess"];
}

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"httpAddr" : @"syncAddr",
        @"webAddr" : @"shareAddr",
    };
}

/// 默认配置
+ (instancetype)defaultConfig {
    GCUrlConfigModel *model = GCUrlConfigModel.new;
    
    NSLog(@"MWCache.environment:%@",@(MWCache.environment));
    
#ifdef DEBUG
    
//    MWCache.environment = GCEnvironmentDev;
    switch (MWCache.environment) {
        case GCEnvironmentDev:
            
            /*
            if (kCustomDebug) {
                model.socket = @[GCBaseUrl_DefaultSocket_Dev];
                model.httpAddr = @[GCBaseUrl_DefaultHttp_Dev];
                model.webAddr = @[GCBaseUrl_DefaultWeb_Dev];
            }else{
                model.socket = @[GCBaseUrl_DefaultSocket_Release];
                model.httpAddr = @[GCBaseUrl_DefaultHttp_Release];
                model.webAddr = @[GCBaseUrl_DefaultWeb_Release];
            }*/
            
            model.socket = @[GCBaseUrl_DefaultSocket_Dev];
            model.httpAddr = @[GCBaseUrl_DefaultHttp_Dev];
            model.webAddr = @[GCBaseUrl_DefaultWeb_Dev];

            break;
            
        default:
            model.socket = @[GCBaseUrl_DefaultSocket_Release];
            model.httpAddr = @[GCBaseUrl_DefaultHttp_Release];
            model.webAddr = @[GCBaseUrl_DefaultWeb_Release];
            break;
    }
#else
    model.socket = @[GCBaseUrl_DefaultSocket_Release];
    model.httpAddr = @[GCBaseUrl_DefaultHttp_Release];
    model.webAddr = @[GCBaseUrl_DefaultWeb_Release];
#endif
    return model;
}


#pragma mark - 获取域名地址
/// 默认域名
+ (NSArray *)defaultConfigUrl {
#ifdef DEBUG
    switch (MWCache.environment) {
        case GCEnvironmentDev: return @[@""];
        default: return @[GCBaseUrl_Release];
    }
#else
    return @[GCBaseUrl_Release, @"https://api.gxmanq.com"];
#endif
}

/// 获取请求配置的地址，如果badUrl不为空，则切换下一个Url
+ (NSString *)getConfigUrlWithBadUrl:(NSString *)badUrl {
#ifdef DEBUG
    NSArray *domains = MWCache.defaultConfigUrl;
    NSLog(@"-------debug 模式-----------");
#else
    NSArray *domains = [self defaultConfigUrl];
    NSLog(@"-------realse 模式-----------");
#endif
    static int index = 0;
    // url有尝试失败，则切换下一个url
    if (badUrl) index ++;
    // 遍历完了，再从头遍历一遍
    if (index >= domains.count) index = 0;
    return domains[index];
}

/// 获取Socket连接地址，如果badUrl不为空，则切换下一个Url
- (NSString *)getSocketUrlWithBadUrl:(NSString *)badUrl {
    NSArray *domains = self.socket;
    if (!domains.count) domains = GCUrlConfigModel.defaultConfig.socket;
    static int index = 0;
    // url有尝试失败，则切换下一个url
    if (badUrl) index ++;
    // 遍历完了，再从头遍历一遍
    if (index >= domains.count) index = 0;
    return domains[index];
}

/// 获取Http请求域名，如果badUrl不为空，则切换下一个Url
- (NSString *)getHttpUrlWithBadUrl:(NSString *)badUrl {
    NSArray *domains = self.httpAddr;
    if (!domains.count) domains = GCUrlConfigModel.defaultConfig.httpAddr;
    static int index = 0;
    // url有尝试失败，则切换下一个url
    if (badUrl) index ++;
    // 遍历完了，再从头遍历一遍
    if (index >= domains.count) index = 0;
    return domains[index];
}

/// 获取H5域名，如果badUrl不为空，则切换下一个Url
- (NSString *)getWebUrlWithBadUrl:(NSString *)badUrl {
    
    NSArray *domains = self.webAddr;
    if (!domains.count) domains = GCUrlConfigModel.defaultConfig.webAddr;
    static int index = 0;
    // url有尝试失败，则切换下一个url
    if (badUrl) index ++;
    // 遍历完了，再从头遍历一遍
    if (index >= domains.count) index = 0;
    return domains[index];
}



@end
