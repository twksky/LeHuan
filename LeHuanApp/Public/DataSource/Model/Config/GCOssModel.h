//
//  GCOssModel.h
//  GCPublic
//
//  Created by apple on 2022/1/28.
//
//  OSS配置、服务器时间
#import <Foundation/Foundation.h>


@class GCOssConfigModel, GCOssBucketModel, GCOssTokenModel;
@class GCOssRouterModel;

typedef NS_ENUM(NSUInteger, GCOssBucketType){
    GCOssBucketType_Common         = 1, ///< 用于存储例如用户头像群组头像之类的通用资源
    GCOssBucketType_Audio          = 2, ///< 用于存储语音资源
    GCOssBucketType_File           = 3, ///< 用于存储发送文件资源
    GCOssBucketType_Image          = 4, ///< 用于存储聊天图片资源
    GCOssBucketType_Video          = 5, ///< 用于存储聊天视频及首帧图片资源
    GCOssBucketType_VoiceSignature = 6, ///< 语音签名
    GCOssBucketType_Album          = 7, ///< 个人相册
    GCOssBucketType_Moment         = 8, ///< 动态的文件
    GCOssBucketType_AccostImage    = 9, ///< 图片搭讪
    GCOssBucketType_VideoShow      = 10, ///<  视频秀

};

@interface GCOssModel : NSObject

/** Oss配置 */
@property (nonatomic, strong) GCOssConfigModel   *ossConfig;

/** 服务器时间 */
@property (nonatomic, assign) int64_t            serverTime;

/** 记录此次App启动是否成功获取过配置 */
@property (nonatomic, assign) BOOL               isUpdateSuccess;

/** 记录服务器时间与开机时间差值 */
@property (nonatomic, assign) int64_t            serviceTime_diff_systemUptime;

/** 记录本地时间与开机时间差值 */
@property (nonatomic, assign) int64_t            localTime_diff_systemUptime;

@end


@interface GCOssConfigModel : NSObject

/** token信息 */
@property (nonatomic, strong) GCOssTokenModel  *token;

@property (nonatomic, copy) NSString *domain;

/** buckets数组 */
@property (nonatomic, strong) NSArray <GCOssBucketModel *> *buckets;

@property (nonatomic, strong) NSArray <GCOssRouterModel *> *fileDir;

/// 判断是否过期
- (BOOL)isExpired;

- (NSString *)getResourceType:(NSInteger)ossBucketType;

@end


@interface GCOssBucketModel : NSObject

/** 存储类型 */
@property (nonatomic, assign) GCOssBucketType   type;

/** domain */
@property (nonatomic, copy) NSString            *domain;

/** bucket */
@property (nonatomic, copy) NSString            *bucket;

/** dir */
//@property (nonatomic, copy) NSString            *dir;

@property (nonatomic, copy) NSString *        endpoint;

// 是否是图片
@property (nonatomic ,assign)BOOL image;


@end


@interface GCOssTokenModel : NSObject

/** token */
@property (nonatomic, copy) NSString            *token;

/** accessKey */
@property (nonatomic, copy) NSString            *accessKeyID;

/** secret */
@property (nonatomic, copy) NSString            *accessKeySecret;

/** 过期时间戳 */
@property (nonatomic, assign) int64_t           expireIn;

@end

@interface GCOssRouterModel : NSObject

@property (nonatomic, copy)NSString *path;

/** 存储类型 */
@property (nonatomic, assign) GCOssBucketType   type;

@end
