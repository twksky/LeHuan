//
//  HttpUtil.m
//  AFBrowser
//
//  Created by Apple on 2023/6/3.
//


#import "HttpUtil.h"
#import <AFNetworking/AFHTTPSessionManager.h>
#import "GCDefines_Macro.h"
#import "GCDefines_Main.h"
#import <GCPublic/QX9_GCPlistInfo_MY7.h>
#import <GCPublic/QX9_GCDevice_MY7.h>
#import "GCUrlConfigModel.h"
#import <YYModel/YYModel.h>
#import "MWCache+MemoryAndDisk.h"
@interface HttpUtil ()


@end


@implementation HttpUtil


+ (instancetype)sharedHttp {
    static HttpUtil *_sharedSingleton = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
//        NSLog(@"old MWCache.urlConfig.socket:%@",MWCache.urlConfig.socket);
        _sharedSingleton = [[self alloc] init];
    });
    return _sharedSingleton;
}


- (void)commonRequestWithTarget:(NSString *)target
                        parames:(NSDictionary *)parames
{
   // NSString *domain = @"https://behavior.mowanggz.com";
    
    NSString *domain = nil;

#ifdef DEBUG
    domain = GCBaseUrl_BehaviorHttp_Dev;
#else
    domain = GCBaseUrl_BehaviorHttp_Release;
#endif

    NSString *url = [NSString stringWithFormat:@"%@/%@",domain,target];

    AFHTTPSessionManager *manager = [AFHTTPSessionManager manager];
    manager.requestSerializer = [AFJSONRequestSerializer serializer];
    [manager.requestSerializer setValue:@"application/json; charset=UTF-8" forHTTPHeaderField:@"Content-type"];

    [manager POST:url parameters:parames headers:nil progress:^(NSProgress * _Nonnull uploadProgress) {

    } success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {

       // MWLog(@"app report suceess");
        MWLog(@"app report suceess：%@",responseObject);
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
       // MWLog(@"app report suceess");
        MWLog(@"app report fail：%@",error.description);
    }];
}


// app埋点
- (void)appReportRequest:(NSDictionary*)parames
{
    NSString *targert = @"behavior";

    [self commonRequestWithTarget:targert parames:parames];
}




// convdata 买点
- (void)appReportConvdata:(NSDictionary*)parames
{
    NSString *target = @"convdata";
    [self commonRequestWithTarget:target parames:parames];
}

- (void)getAppBaseConfigWith:(void(^)(BOOL isS))block{
    
    NSString *domain = nil;
//    NSString *url = @"";
#ifdef DEBUG
    block(YES);
    return;
#else
    
#endif
    NSString *url = GCBaseUrl_Release;
//    NSString *url = domain;
    NSDictionary *param = @{@"AppId":@(kAppId),@"source":@"appstore_on",@"device":QX9_GCDevice_MY7.deviceInfo};
    AFHTTPSessionManager *manager = [AFHTTPSessionManager manager];
    manager.requestSerializer = [AFJSONRequestSerializer serializer];
    [manager.requestSerializer setValue:@"application/json; charset=UTF-8" forHTTPHeaderField:@"Content-type"];
    manager.responseSerializer.acceptableContentTypes =  [NSSet setWithObjects:@"application/json", @"text/json", @"text/javascript",@"text/html",@"application/xml",@"application/octet-stream", nil];
    [manager GET:url parameters:param headers:nil progress:^(NSProgress * _Nonnull uploadProgress) {
         
    } success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        
        NSInteger code = [[NSString stringWithFormat:@"%@",responseObject[@"code"]] integerValue];
        if(code == 200){
            NSLog(@"old MWCache.urlConfig.socket:%@",MWCache.urlConfig.socket);
            NSDictionary *resDic = responseObject[@"data"];
            NSLog(@"resDic:%@",resDic);
            GCUrlConfigModel *model = [GCUrlConfigModel yy_modelWithJSON:resDic];
            model.isUpdateSuccess = YES;
            MWCache.urlConfig = model;
            NSLog(@"new MWCache.urlConfig.socket:%@",MWCache.urlConfig.socket);
            block(YES);
        }else{
            block(NO);
        }
        MWLog(@"app report suceess：%@",responseObject);
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
       // MWLog(@"app report suceess");
//        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(5.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//            [self getAppBaseConfigWith:block];
//        });
        block(NO);
        
        MWLog(@"app report fail：%@",error.description);
    }];
    
}





@end
