//
//  MWApiEnum.h
//  Pods
//
//  Created by alfie on 2020/12/16.
//

#ifndef MWApiEnum_h
#define MWApiEnum_h

typedef void(^MWDownloadCompletion)(NSString *path, NSError *error);
typedef void(^MWDownloadGroupCompletion)(NSArray <NSString *> *successTasks, NSArray <NSString *> *failedTasks);
typedef void(^MWDownloadProgress)(float progress);

/*!
 * @enum MWProgressHudOption
 *
 * @brief HUD的展示方式，可以在代理方法中配置默认的hudOption
 */
typedef NS_OPTIONS(NSInteger, MWProgressHudOption) {
    MWProgressHudOptionNone,        ///< 默认，什么都没有
    MWProgressHudOptionOnlyMessage, ///< 只有错误提示，没有转
    MWProgressHudOptionOnlyHud,     ///< 只有转圈，没有错误提示
    MWProgressHudOptionAll,         ///< 转圈 + 错误提示
};
  
/*!
 * @enum MWApiContentType
 *
 * @brief Http请求头的ContentType类型
 */
typedef NS_OPTIONS(NSInteger, MWApiContentType) {
    MWApiContentTypeDefault, ///< 默认，application/x-www-form-urlencoded
    MWApiContentTypeJSON,    ///< application/json
};

/*!
 * @enum MWApiCancelOption
 *
 * @brief 请求的取消释放时机
 */
typedef NS_OPTIONS(NSInteger, MWApiCancelOption) {
    MWApiCancelOptionFollowTarget, ///< 默认，跟随Target，如果Target被释放，请求会马上取消并释放，否则会等待请求结束再释放
    MWApiCancelOptionAutomatic,    ///< 等待请求结束自动释放
};

/*!
 * @enum MWApiIgnoreOption
 *
 * @brief 重复请求的忽略方式，默认不忽略
 */
typedef NS_OPTIONS(NSInteger, MWApiIgnoreOption) {
    MWApiIgnoreOptionNone,       ///< 不忽略请求
    MWApiIgnoreOptionNewRequest, ///< 取消新请求，执行旧请求
    MWApiIgnoreOptionOldRequest, ///< 取消旧请求，执行新请求
};

/*!
 * @enum MWApiFailReason
 *
 * @brief 请求失败的原因
 */
typedef NS_OPTIONS(NSInteger, MWApiFailReason) {
    MWApiFailReasonUnknow,             ///< 未知错误，服务端返回了一个空的msg
    MWApiFailReasonNetworkUnreachable, ///< 网络问题，当前网络不可用
    MWApiFailReasonServiceUnreachable, ///< 服务器问题，网络正常，但无法连接到服务器
    MWApiFailReasonTimeout,            ///< 请求超时
    MWApiFailReasonCancel,             ///< 主动取消请求
};

/*!
 * @enum MWApiFailOption
 *
 * @brief 请求失败（断网，服务器挂掉等）的处理方式（不包含请求业务错误）
 */
typedef NS_OPTIONS(NSInteger, MWApiFailOption) {
    MWApiFailOptionNone,               ///< 默认，不处理
    MWApiFailOptionRetryWhenConnected, ///< 重新连接到服务器时再次发起请求
    MWApiFailOptionRetryWhen,          ///< 主动取消
};

/*!
 * @enum MWDownloadStauts
 *
 * @brief 下载状态
 */
typedef NS_ENUM(NSUInteger, MWDownloadStauts) {
    MWDownloadStautsDefault,  ///< 默认，未下载
    MWDownloadStautsCancel,   ///< 取消下载
    MWDownloadStautsLoading,  ///< 下载中
    MWDownloadStautsSuspend,  ///< 暂停下载
    MWDownloadStautsFinished, ///< 下载完成
};

/*!
 * @enum MWDownloadPriority
 *
 * @brief 下载优先级
 *
 * @discussion
 * MWDownloadPriorityLow
 * 低优先级，适合预加载数据，受并发量限制
 * 可存在多个低优先级任务
 *
 * MWDownloadPriorityNormal
 * 中优先级，适合预加载数据，受并发量限制
 * 开始下载后，已经在下载中的低优先级的任务会继续下载
 * 未开始下载的低优先级的任务会被暂停添加到队列，直到所有中高级的任务下载完毕
 * 可存在多个中优先级任务
 *
 * MWDownloadPriorityHigh
 * 高优先级，适合主动触发的下载任务，不受并发量限制，开始下载时，会暂停所有中低优先级的任务
 * 所有高优先级任务下载结束时，才会继续下载中低级的任务
 * 可存在多个高优先级任务
 *
 * MWDownloadPriorityHighest
 * 最高优先级，适合主动触发的下载任务，不受并发量限制，开始下载时，会暂停所有高中低优先级的任务
 * 最高优先级的任务只能存在一个，如果之前已经存在一个最高优先级任务，则之前的任务会自动被重置为MWDownloadPriorityHigh
 * 建议：如果主动触发下载的文件较大（消耗时间长），则可选择使用最高优先级来下载
 * 如果主动触发下载的文件较小，则选择高优先级会更合适
 */
typedef NS_ENUM(NSUInteger, MWDownloadPriority) {
    MWDownloadPriorityLow,     ///< 低优先级
    MWDownloadPriorityNormal,  ///< 中优先级
    MWDownloadPriorityHigh,    ///< 高优先级
    MWDownloadPriorityHighest, ///< 最高优先级
};

/*!
 * @enum MWApiReqDependency
 *
 * @brief 请求依赖
 */
typedef NS_ENUM(NSUInteger, MWApiReqDependency) {
    MWApiReqDependencyNone,    ///< 无依赖，直接发起请求
    MWApiReqDependencySocketConnected, ///< 如果Socket未连接，直接请求失败
    MWApiReqDependencySocketUntilConnected, ///< 只有Socket连接成功才会发起请求，否则接口会处于等待状态，直到连接成功或请求超时
    MWApiReqDependencyLogin,   ///< 如果Socket未认证成功，直接请求失败
    MWApiReqDependencyUntilLogin, ///< 只有登录认证成功后才会发起请求，否则接口会处于等待状态，直到登录认证成功或请求超时
};

#endif /* MWApiEnum_h */
