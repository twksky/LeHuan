//
//  MWApi.h
//  MWApi
//
//  Created by alfie on 2020/11/22.
//
//  Version 1.10.4
//  1、修复bug:下载失败的判断加上状态判断

#import <Foundation/Foundation.h>
#import "MWApiDelegate.h"
#import "MWResponseModel.h"
#import "MWApiGroup.h"

typedef void(^MWResponseBlock)(MWResponseModel *response);
typedef void(^MWProgressBlock)(NSProgress *progress);

@interface MWApi : NSObject

/** 配置代理 */
@property (class) id <MWApiDelegate> delegate;

/** 成功回调 */
@property (copy, nonatomic) MWResponseBlock       success;

/** 失败回调 */
@property (copy, nonatomic) MWResponseBlock       failure;

/** 失败回调 */
@property (copy, nonatomic) MWResponseBlock       completion;

/** 参数，一般为字典 */
@property (strong, nonatomic) id                  parameters;


/// target，一般为当前控制器UIViewController对象，用于管理API和HUD的生命周期，如果Target为空，则HUD会显示在Window上
- (instancetype)makeTarget:(id)target;

/// hud的父视图，如果Target是个控制器，则默认显示在target的View上，否则显示在window上
- (instancetype)makeHudSuperView:(UIView *)superView;

/// HUD的显示方式，如果当前请求在队列组事务（MOTaskTransaction）中，则该设置无效，需要外部自己管理HUD
- (instancetype)makeHudOption:(MWProgressHudOption)option;

/// 取消请求的时机，默认跟随Target，如果Target为空，则设置无效
- (instancetype)makeCancelOption:(MWApiCancelOption)option;

/// 重复请求的忽略方式，默认不忽略
- (instancetype)makeIgnoreOption:(MWApiIgnoreOption)option;

/// 设置请求的标识，用来判断是否重复请求，如果不设置，默认标识为url，如果tag和url都为空，则不会过滤请求
- (instancetype)makeIgnoreTag:(NSString *)tag;

/// 设置忽略重复请求的时间限制（单位：秒），默认0（不限制时间）
- (instancetype)makeIgnoreTimeInterval:(NSTimeInterval)timeInterval;

/// 将请求添加到持久化缓存，并设置缓存的过期时间戳（单位：秒），超过该时间后就会从缓存中移除，不再发起请求
/// 设置为0，代表不限制时间，设置的值 >= 0，则会在请求失败后自动添加到缓存
/// 最多只会重新尝试5次，如果尝试5次都没有请求成功，则不再重新发起，直接移除
/// @note 当应用未被杀死的情况，重新发起请求的回调始终都走api的回调
/// @note 当应用被杀死重新启动的情况，重新发起请求的回调会走MWApiDelegate的回调方法 [api:retryApiCacheCompletion:userInfo:]
/// @warning 使用该方法添加缓存，MWApi会强引用当前缓存的api直到api缓存失效，开发者需要在api的Block回调中使用__weak弱引用target以避免内存泄露

- (instancetype)makeRetryExpireTimeInterval:(NSTimeInterval)timeInterval;

/// 设置请求的自定义信息，Api会缓存这份数据，直到请求结束
/// 如果请求失败，并设置了重新请求，api会持久化这份数据，直到重新发起的请求结束或过期
- (instancetype)makeUserInfo:(NSDictionary *)userInfo;

/// 设置Socket的请求配置，由外部自定义模型
- (instancetype)makeReqModel:(id)req;

/// 设置请求依赖
- (instancetype)makeReqDependency:(MWApiReqDependency)dependency;

/// 参数
- (instancetype)makeParameters:(id)parameters;

/// 配置请求头
- (instancetype)makeHeaders:(NSDictionary *)headers;

/// 域名，不设置时为默认域名
- (instancetype)makeBaseUrl:(NSString *)baseUrl;

/// HTTP请求的url，不需要拼接域名，会自动拼接
- (instancetype)makeUrl:(NSString *)url;

/// 请求头ContentType
- (instancetype)makeApiContentType:(MWApiContentType)contentType;

/// 设置超时时间，默认为15秒
- (instancetype)makeTimeoutInterval:(NSTimeInterval)timeoutInterval;

/// 设置请求成功的code识别数组，默认为200
/// 如果想设置 code等于0和200 时为成功，则调用 makeSuccessCodes:@[@(0), @(200)]
/// 如果请求的结果code是成功的code，会走SuccessHandle，否则会走FailureHandle
- (instancetype)makeSuccessCodes:(NSArray <NSNumber *> *)codes;

/// 设置请求成功的msg识别数组，此时不管code为多少，只要服务端返回的msg在数组里，就会走成功回调
- (instancetype)makeSuccessMsgs:(NSArray <NSString *> *)msgs;

/// 转换data模型类
- (instancetype)makeDataClass:(Class)dataClass;

/// 转化Data模型的keyPath，默认为@"data"
- (instancetype)makeDataKeyPath:(NSString *)keyPath;

/// 转换meta模型类，可以在代理方法中，配置默认的meta模型
- (instancetype)makeMetaClass:(Class)metaClass;

/// 转化Meta的keyPath，默认@"meta"
- (instancetype)makeMetaKeyPath:(NSString *)keyPath;

/// 转化Code的keyPath，默认为@"code"
- (instancetype)makeCodeKeyPath:(NSString *)keyPath;

/// 转化msg的keyPath，默认为@"msg",  如果想转化的数据路径不是"msg"，可以修改keyPath,比如@"reason"
- (instancetype)makeMsgKeyPath:(NSString *)keyPath;

/// 进度回调
- (instancetype)makeProgressHandler:(MWProgressBlock)progress;

/// successHandler 之前执行的回调
- (instancetype)makeWillSuccessHandler:(MWResponseBlock)willSuccess;

/// successHandler 成功回调
- (instancetype)makeSuccessHandler:(MWResponseBlock)success;

/// successHandler 之后执行的回调
- (instancetype)makeDidSuccessHandler:(MWResponseBlock)didSuccess;

/// failureHandler 之前执行的回调
- (instancetype)makeWillFailureHandler:(MWResponseBlock)willFailure;

/// failureHandler 失败回调
- (instancetype)makeFailureHandler:(MWResponseBlock)failure;

/// failureHandler 之后执行的回调
- (instancetype)makeDidFailureHandler:(MWResponseBlock)didFailure;

/// completion 完成回调，不管成功或失败都会走，completion的优先级 低于successHandler和failureHandler
- (instancetype)makeCompletionHandler:(MWResponseBlock)completion;

/// 回调线程，默认为主线程
- (instancetype)makeCompletionQueue:(dispatch_queue_t)completionQueue;


#pragma mark -- 发送请求，链式调用的时候一定要最后调用该方法
/// HTTP-GET
- (NSURLSessionDataTask *)GET;

/// HTTP-POST
- (NSURLSessionDataTask *)POST;

/// HTTP-DELETE
- (NSURLSessionDataTask *)DELETE;

/// HTTP-PATCH
- (NSURLSessionDataTask *)PATCH;

/// HTTP-PUT
- (NSURLSessionDataTask *)PUT;

/// HTTP-HEAD
- (NSURLSessionDataTask *)HEAD;

/// Socket
- (void)SOCKET;

/// 优先发送Socket请求，如果Socket请求失败（这里的失败是服务器或接口问题，不是业务错误），则调用HTTP的GET请求
- (void)SOCKET_FAILED_GET;

/// 优先发送Socket请求，如果Socket请求失败（这里的失败是服务器或接口问题，不是业务错误），则调用HTTP的POST请求
- (void)SOCKET_FAILED_POST;

/**
 * @brief 取消任务
 */
- (void)cancelTask;

/**
 * @brief 缓存失败的Api，用于重新发起请求
 * @note  一般不需要调用这个方法，如果要缓存一个api，直接设置makeRetryExpireTimeInterval的时间即可
 */
+ (void)addApiCache:(MWApi *)api;

/**
 * @brief 对已失败的且有缓存的请求 重新发起请求
 * @note  如果APP使用长连接，建议在Socket重新连接上且认证成功的时候调用一次
 * @note  如果APP使用短连接，建议在监听网络恢复时，调用一次
 */
+ (void)retryApiCache;


@end

