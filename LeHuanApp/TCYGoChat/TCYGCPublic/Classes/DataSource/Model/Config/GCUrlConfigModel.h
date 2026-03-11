//
//  GCUrlConfigModel.h
//  GCPublic
//
//  Created by alfie on 2022/3/18.
//
//  动态地址配置模型

#import <Foundation/Foundation.h>


@interface GCUrlConfigModel : NSObject

/** 记录此次App启动是否成功获取过配置 */
@property (nonatomic, assign) BOOL    isUpdateSuccess;

/** Socket连接地址 */
@property (nonatomic, strong) NSArray <NSString *>   *socket;

/** http的请求域名 */
@property (nonatomic, strong) NSArray <NSString *>   *httpAddr;

/** H5域名 */
@property (nonatomic, strong) NSArray <NSString *>   *webAddr;

/** 版本 */
@property (nonatomic, assign) int64_t                appVer;

/** 服务器时间戳，毫秒 */
@property (nonatomic, assign) int64_t                timestamp;

@property (nonatomic, copy) NSString    *report;

/// 默认配置
+ (instancetype)defaultConfig;

/// 默认域名
+ (NSArray *)defaultConfigUrl;

/// 获取请求配置的地址，如果badUrl不为空，则切换下一个Url
+ (NSString *)getConfigUrlWithBadUrl:(NSString *)badUrl;

/// 获取Socket连接地址，如果badUrl不为空，则切换下一个Url
- (NSString *)getSocketUrlWithBadUrl:(NSString *)badUrl;

/// 获取Http请求域名，如果badUrl不为空，则切换下一个Url
- (NSString *)getHttpUrlWithBadUrl:(NSString *)badUrl;

/// 获取H5域名，如果badUrl不为空，则切换下一个Url
- (NSString *)getWebUrlWithBadUrl:(NSString *)badUrl;

@end



