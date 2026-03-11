//
//  MWDownloadGroup.h
//  MWApi
//
//  Created by alfie on 2022/2/15.
//
//  控制下载任务的组
//  通常一种下载类别使用一个Group，可用于控制最大并发量、及完成回调

#import <Foundation/Foundation.h>
#import "MWDownloadTask.h"

static int const MWDownloadBlockCode = 6666;

@interface MWDownloadGroup : NSObject


/// 默认下载队列（最大并发数：3）
+ (instancetype)defaultGroup;

/*!
 * @brief 构造自定义下载队列
 *
 * @param name 队列的名称（下载任务的类别）
 * @param maxConcurrentCount 最大并发下载量，建议控制在3个左右
 * @return 返回 <MWDownloadGroup> 实例
 */
+ (instancetype)groupWithName:(NSString *)name maxConcurrentCount:(int)maxConcurrentCount;

/*!
 * @brief 获取文件下载成功后的本地路径
 *
 * @param url 文件下载地址
 * @return 返回文件的本地路径，如果文件未下载完成或不存在，会返回nil
 */
+ (NSString *)filePathForUrl:(NSString *)url;

/*!
 * @brief 获取文件是否在黑名单中
 */
+ (BOOL)isBlockFile:(NSString *)url;

/*!
 * @brief 获取所有下载失败的任务（前提是任务有开启失败缓存功能）
 */
+ (NSArray <NSString *> *)allFailedTasks;

/*!
 * @brief 获取某个队列下载失败的任务（前提是任务有开启失败缓存功能）
 *
 * @param groupName 队列名称，如果为空则为默认队列
 */
+ (NSArray <NSString *> *)failedTasksForGroup:(NSString *)groupName;

/*!
 * @brief 下载单个任务
 *
 * @param task 任务
 */
- (void)startTask:(MWDownloadTask *)task;

/*!
 * @brief 下载一组任务
 *
 * @param tasks 任务数组
 * @param completion 全部任务下载结束的回调
 */
- (void)startTasks:(NSArray <MWDownloadTask *> *)tasks completion:(MWDownloadGroupCompletion)completion;


@end


