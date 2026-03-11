//
//  MWDownloadTask.h
//  MWApi
//
//  Created by alfie on 2022/2/20.
//

#import <Foundation/Foundation.h>
#import "MWApiEnum.h"

@interface MWDownloadTask : NSObject

/** url */
@property (nonatomic, copy) NSString              *url;

/** 进度回调 */
@property (nonatomic, copy) MWDownloadProgress    progress;

/** 完成回调 */
@property (nonatomic, copy) MWDownloadCompletion  completion;

/** 是否缓存任务 */
@property (nonatomic, assign) BOOL                cacheTask;

/** 下载优先级 */
@property (nonatomic, assign) MWDownloadPriority  priority;

/*!
 * @brief 构造任务
 *
 * @param url        下载地址
 * @param priority   下载优先级
 * @param cacheTask  是否缓存任务
 * @param progress   下载进度回调
 * @param completion 下载完成回调
 *
 * @discussion
 * 如果选择缓存任务，则任务未下载完成之前或下载失败
 * MWDownloadGroup会存储任务到本地，可通过
 */
+ (instancetype)taskWithUrl:(NSString *)url priority:(MWDownloadPriority)priority cacheTask:(BOOL)cacheTask progress:(MWDownloadProgress)progress completion:(MWDownloadCompletion)completion;

@end



