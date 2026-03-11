//
//  MWApiDelegate.h
//  MWApi
//
//  Created by alfie on 2020/11/22.
//

#import <Foundation/Foundation.h>
#import "MWApiEnum.h"

@class UIView, MWApi, MWDownloadTask, MWRequestModel, MWResponseModel, AFHTTPSessionManager;

@protocol MWSocketReqDelegate <NSObject>

- (NSString *)url;

- (NSUInteger)seq;

@end


@protocol MWApiDelegate <NSObject>

#pragma mark - 必须实现的方法
/// 请求失败的描述（提示语）
+ (NSString *)api:(MWApi *)api messageForRequestFailReason:(MWApiFailReason)reason;

/// 展示Hud
+ (void)api:(MWApi *)api showHudInView:(UIView *)view;

/// 展示提示信息
+ (void)api:(MWApi *)api showMsg:(NSString *)message inView:(UIView *)view completionHandle:(void (^)(void))completion;

/// 隐藏Hud
+ (void)hideHudForApi:(MWApi *)api;


@optional;


#pragma mark - Http请求
/// 默认的Http请求域名
+ (NSString *)baseHttpUrlForApi:(MWApi *)api;

/// Http请求域名数组，如果设置了域名数组，当请求失败（非业务错误）且网络正常时，会自动切换域名继续请求，直到所有域名都尝试失败了才算请求失败
+ (NSArray <NSString *> *)baseHttpUrlArrayForApi:(MWApi *)api;


#pragma mark - 如果有Socket请求，则以下方法必须实现
/// 默认的Socket请求域名
+ (NSString *)baseSocketUrlForApi:(MWApi *)api;

/// 返回Socket是否已连接
+ (BOOL)isConnectedSocketForApi:(MWApi *)api;

/// 返回Socket是否已登录认证
+ (BOOL)isLoginSocketForApi:(MWApi *)api;

/// 每次发起请求，如果检测到Socket未连接且网络正常的情况，api会尝试重新连接Socket
+ (void)connectSocketForApi:(MWApi *)api;

/// 为api添加Socket连接成功的通知
+ (void)api:(MWApi *)api addSocketConnectedNotificationWithSelector:(SEL)selector;

/// 为api添加Socket登录认证成功的通知
+ (void)api:(MWApi *)api addSocketLoginNotificationWithSelector:(SEL)selector;

/// 尝试重新连接Socket的超时时间，默认5秒
+ (NSUInteger)timeoutForReconnectSocket;

/// 发起socket请求
+ (void)api:(MWApi *)api socketRequestWithReq:(id)req;

/// 处理Socket请求的响应
+ (MWResponseModel *)api:(MWApi *)api receivedSocketResponse:(NSNotification *)notification;

/// 为api添加Socket回调的通知
+ (void)api:(MWApi *)api addSocketResponseNotificationWithReq:(MWRequestModel *)req selector:(SEL)selector;

/// api移除Socket回调的通知
+ (void)removeSocketResponseNotificationWithApi:(MWApi *)api req:(MWRequestModel *)req;

/// 构造seq
+ (NSUInteger)makeSeq;


#pragma mark - 选择实现方法
/// 如果使用继承MWApi的子类发起请求或者要自定义默认的构造方法，在这里返回Api的实例
+ (instancetype)api;

/// 配置默认的hudOption
+ (MWProgressHudOption)defaultHudOption;

/// 配置默认的contentType
+ (MWApiContentType)defaultContentType;

/// 配置默认的成功的code，如果不配置默认为200
+ (NSInteger)defaultSuccessCodeForResponse;

/// 配置默认的meta解析模型，如果不配置默认返回字典
+ (Class)defaultMetaClass;

/// 配置默认的请求依赖，如果不配置默认无依赖
+ (MWApiReqDependency)defaultReqDependency;

/// 设置默认的data的解析路径，默认为"data"
+ (NSString *)defaultDataKeyPath;

/// 设置默认的meta的解析路径，默认为"meta"
+ (NSString *)defaultMetaKeyPath;

/// 处理Api内部的日志，可用来输出日志和自定义上报日志
+ (void)api:(MWApi *)api logString:(NSString *)string;

/**
 *  @brief 即将发起Http请求
 *  @note  可以在这里做一些默认的配置，比如请求头的默认配置，以及token的设置以及日志的输出等等
 */
+ (void)api:(MWApi *)api willRequestHTTPSessionManager:(AFHTTPSessionManager *)manager;

/// 请求失败的处理（非业务错误），服务器没有返回数据
+ (void)api:(MWApi *)api didRequestFailure:(NSError *)error;

/// 请求错误的处理（业务错误），服务器有返回对应的数据和code，可以在这里处理一些特殊的错误，如token失效等
+ (void)api:(MWApi *)api didRequestError:(MWResponseModel *)response;

/// 缓存请求失败的api，对Api缓存属性的扩展
+ (NSDictionary *)extensionPropertyForApiCache:(MWApi *)api;

/// 即将对失败的api重新发起请求，在这里配置扩展属性
+ (BOOL)shouldRetryApiCache:(MWApi *)api withExtensionProperty:(NSDictionary *)extensions userInfo:(NSDictionary *)userInfo;

/// 请求失败后重新发起请求的回调
+ (void)api:(MWApi *)api retryApiCacheCompletion:(MWResponseModel *)response userInfo:(NSDictionary *)userInfo;


#pragma mark - 下载代理
/*!
 * @brief 下载完成，对文件进行处理（如格式转码）
 *
 * @param url 文件的下载地址
 * @param group 文件下载的队列名称
 * @param fromPath 文件下载完成后的临时地址
 * @param toPath 文件下载完成后的保存地址
 *
 * @discussion
 * 文件处理完成后，开发者可将新的处理完成的文件保存到toPath地址
 * 如果没有保存到toPath，则下载队列会自动保存
 */
+ (void)convertFormatForDownloadFile:(NSString *)url group:(NSString *)group fromPath:(NSURL *)fromPath toPath:(NSURL *)toPath;

/*!
 * @brief 下载失败回调
 *
 * @discussion
 * 如果下载失败，可在这里拦截查询数据是否违规，并将数据加入黑名单
 * group不负责违规查询，需要开发者自己调用接口查询
 * 如果属于违规状态，则可调用shouldBlockFailed(true);
 * 如果不加入黑名单，则调用shouldBlockFailed(false);
 */
+ (void)downloadGroup:(NSString *)group fileLoadFailed:(NSString *)url error:(NSError *)error shouldBlockFile:(void (^)(BOOL block))shouldBlockFile;

@end

