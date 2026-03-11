//
//  GCApi+Public.h
//  GCPublic
//
//  Created by apple on 2022/1/17.
//
//  通用接口

#import "GCApi.h"

#import "GCOssModel.h"

@interface GCApi (Public)

/// 获取域名配置

/// 获取Oss配置
- (void)getOssConfig;

/// 获取全局配置
- (void)getGlobalConfig;

/*!
 * @brief 上传单个文件
 *
 * @param data       上传二进制数据，和 filePath 二选一上传
 * @param filePath   上传本地文件，和 data 二选一上传
 * @param fileType   文件类型
 * @param bucketType OSSBucket类型
 * @param progress   上传进度回调
 * @param completion 上传完成回调，response.data 为上传后的地址字符串
 */
+ (void)uploadFileWithData:(NSData *)data filePath:(NSString *)filePath fileType:(GCFileType)fileType bucketType:(GCOssBucketType)bucketType progress:(GCProgressBlock)progress completion:(MWResponseBlock)completion;

/*!
 * @brief 并发上传多个文件，必须同个类型的文件
 *
 * @param dataArray     上传二进制数据，和 filePathArray 二选一上传
 * @param filePathArray 上传本地文件，和 dataArray 二选一上传
 * @param fileType      文件类型
 * @param bucketType    OSSBucket类型
 * @param progress      上传进度回调
 * @param completion    上传完成回调，response.data 为MWResponseModel数组，可通过response.isSuccess来判断是否全部上传成功
 */
+ (void)uploadFilesWithDataArray:(NSArray <NSData *> *)dataArray filePathArray:(NSArray <NSString *> *)filePathArray fileType:(GCFileType)fileType bucketType:(GCOssBucketType)bucketType progress:(GCProgressBlock)progress completion:(MWResponseBlock)completion;

/*!
 * @brief 同时上传视频和视频封面
 *
 * @param filePath       视频本地地址
 * @param coverImagePath 封面图本地地址
 * @param bucketType     OSSBucket类型
 * @param progress       视频上传进度回调
 * @param completion     上传完成回调，response.data 是一个上传成功后的地址数组，@[videoUrl, coverImgUrl]
 */
+ (void)uploadVideoWithPath:(NSString *)filePath coverImagePath:(NSString *)coverImagePath bucketType:(GCOssBucketType)bucketType progress:(GCProgressBlock)progress completion:(MWResponseBlock)completion;

- (void)getAssistantMessageList;


- (void)appConfigUpdate;


- (void)appConfigQuery;


- (void)getOneKeyAccostList;
- (void)requestOneKeyAccost:(NSArray *)userIds;

- (void)requestOneKeyAccostInIM;


- (void)requestFreeCardInfo;

@end



