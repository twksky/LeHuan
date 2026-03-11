//
//  GCApi+Public.m
//  GCPublic
//
//  Created by apple on 2022/1/17.
//

#import "GCApi+Public.h"

#import "MWCache+Disk.h"
#import "GCPublic.h"

#import "OSSService.h"
#import "GCDataBase.h"

#import "GCGlobalConfigModel.h"

@implementation GCApi (Public)

#pragma mark - 获取域名配置

#pragma mark - 获取全局配置
/// 获取全局配置
- (void)getGlobalConfig {
    
    [[[self makeReqOp:(GCReqOp_GlobalConfig)] makeWillSuccessHandler:^(MWResponseModel *response) {
            
        // 保存配置到本地
        GCGlobalConfigModel *model = [GCGlobalConfigModel yy_modelWithJSON:response.data];
        model.isUpdateSuccess = YES;
        MWCache.globalConfig = model;
        // 通知
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_RecieveGlobalConfigSuccess object:nil];
    }] SOCKET];
}


#pragma mark - 活动助手消息

- (void)getAssistantMessageList {

}

#pragma mark - OSS
/// 获取OSS配置
- (void)getOssConfig {
    
    [[[[self makeReqOp:(GCReqOp_OssConfig)] makeWillSuccessHandler:^(MWResponseModel *response) {
                
        // 保存配置到本地
        GCOssModel *model = [GCOssModel yy_modelWithJSON:response.data];
        int64_t systemUptime = NSProcessInfo.processInfo.systemUptime * 1000;
        model.serviceTime_diff_systemUptime = model.serverTime - systemUptime;
        model.localTime_diff_systemUptime = NSDate.timeInterval - systemUptime;
        model.isUpdateSuccess = YES;
        MWCache.ossConfig = model;
            
    }] makeDataClass:GCOssModel.class] SOCKET];
}

/// 获取bucketModel
//+ (GCOssBucketModel *)bucketModelForType:(GCOssBucketType)type {
//    NSArray *buckets = MWCache.ossConfig.ossConfig.buckets;
//    for (GCOssBucketModel *bucket in buckets) {
//        if (bucket.type == type) {
//            return bucket;
//        }
//    }
//    return nil;
//}


+ (GCOssBucketModel *)getImgBucket
{
    NSArray *buckets = MWCache.ossConfig.ossConfig.buckets;
    GCOssBucketModel *rBucket = nil;
    
    for (GCOssBucketModel *bucket in buckets) {
        if (bucket.image) {
            rBucket = bucket;
            break;
        }
    }
    if(rBucket == nil){
        rBucket = GCOssBucketModel.new;
        rBucket.bucket = @"forever-pic";
        rBucket.endpoint = @"oss-cn-guangzhou.aliyuncs.com";
        rBucket.domain = @"https://oss-pic.qianxungz.com/";
    }
    
    return rBucket;
}


+ (GCOssBucketModel *)getOtherBucket
{
    NSArray *buckets = MWCache.ossConfig.ossConfig.buckets;
    GCOssBucketModel *rBucket = nil;
    
    for (GCOssBucketModel *bucket in buckets) {
        if (!bucket.image) {
            rBucket = bucket;
            break;
        }
    }
    if(rBucket == nil){
        rBucket = GCOssBucketModel.new;
        rBucket.bucket = @"forever-cdn";
        rBucket.endpoint = @"oss-cn-guangzhou.aliyuncs.com";
        rBucket.domain = @"https://oss-cdn.gxdaoqi.com/";
    }
    
    return rBucket;
}


/// 获取bucketModel
+ (GCOssBucketModel *)bucketModelForType:(GCFileType)fileType {
   
    if(fileType == GCFileTypeImage || fileType == GCFileTypeVideoImage){
        
        return [self getImgBucket];
    }

    return [self getOtherBucket];
}


/// 获取Client
static OSSClient *_client;
+ (OSSClient *)client {
    if (!_client) {
        GCOssModel *model = MWCache.ossConfig;
        id <OSSCredentialProvider> credential = [[OSSStsTokenCredentialProvider alloc] initWithAccessKeyId:model.ossConfig.token.accessKeyID secretKeyId:model.ossConfig.token.accessKeySecret  securityToken:model.ossConfig.token.token];
        OSSClientConfiguration *conf = [OSSClientConfiguration new];
        conf.maxRetryCount = 3; // 网络请求遇到异常失败后的重试次数
        conf.timeoutIntervalForRequest = 30; // 网络请求的超时时间
        conf.timeoutIntervalForResource = 1 * 60 * 60; // 允许资源传输的最长时间
        //NSString *ossEndPoint = @"https://oss-cn-beijing.aliyuncs.com";
        NSString *ossEndPoint = @"http://oss-cn-guangzhou.aliyuncs.com";
        
        _client = [[OSSClient alloc] initWithEndpoint:ossEndPoint credentialProvider:credential clientConfiguration:conf];
    }
    return _client;
}

/// 根据文件类型返回后缀
+ (NSString *)pathExtensionWithFileType:(GCFileType)type {
    switch (type) {
        case GCFileTypeImage:
            return @".jpg";
            
        case GCFileTypeVoice:
            return @".wav";
        
        case GCFileTypeVideo:
            return @".mp4";
            
        default:
            return @"";;
    }
}

/// 上传单个文件
+ (void)uploadFileWithData:(NSData *)data filePath:(NSString *)filePath fileType:(GCFileType)fileType bucketType:(GCOssBucketType)bucketType progress:(GCProgressBlock)progress completion:(MWResponseBlock)completion {
    
    MWResponseModel *response = MWResponseModel.new;

    if (!filePath.length && !data.length) {
        response.code = GCResponseCodeInvalidAttachment;
        if (completion) completion(response);
        return;
    }
    
    // 未请求到配置信息 或 token过期，需要先请求配置信息
    GCOssModel *model = MWCache.ossConfig;
    if (!model.ossConfig || model.ossConfig.isExpired) {
        _client = nil;
        [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
            if (response.isSuccess) {
                if (!MWCache.ossConfig.ossConfig.isExpired) {
                    [self uploadFileWithData:data filePath:filePath fileType:fileType bucketType:bucketType progress:progress completion:completion];
                } else {
                    response.code = GCResponseCodeError_88001;
                    response.msg = GCKey_UnknownError;
                    if (completion) completion(response);
                }
            } else {
                if (completion) completion(response);
            }
        }] getOssConfig];
        return;
    }
    
    // bucketModel
    GCOssBucketModel *bucketModel = [self bucketModelForType:fileType];
    NSString *fileName = data ? [OSSUtil dataMD5String:data] : [OSSUtil fileMD5String:filePath];
    if (!fileName) {
        response.code = GCResponseCodeInvalidAttachment;
        if (completion) completion(response);
        return;
    }
    
   // self.client.endpoint = bucketModel.endpoint;
    // put
    OSSPutObjectRequest *put = [OSSPutObjectRequest new];
    put.bucketName = bucketModel.bucket;
    
    NSString *pathExtension = filePath.pathExtension;
    if (!pathExtension.length) {
        pathExtension = [self pathExtensionWithFileType:fileType];
    } else {
        pathExtension = [NSString stringWithFormat:@".%@", pathExtension];
    }
    NSString *resourcePath = [model.ossConfig getResourceType:bucketType];
    
   // put.objectKey = [NSString stringWithFormat:@"%@/%@%@", bucketModel.dir, fileName, pathExtension];
    
    put.objectKey = [NSString stringWithFormat:@"%@/%@%@", resourcePath, fileName, pathExtension];
    if (data.length) {
        put.uploadingData = data; // 直接上传NSData
    } else if (filePath.length) {
        put.uploadingFileURL = [NSURL fileURLWithPath:filePath];
    }
    if (progress) {
        put.uploadProgress = ^(int64_t bytesSent, int64_t totalByteSent, int64_t totalBytesExpectedToSend) {
            // 指定当前上传长度、当前已经上传总长度、待上传的总长度。
            progress(1.f * totalByteSent / totalBytesExpectedToSend);
        };
    }
    
    
    // putTask上传
    OSSTask *putTask = [self.client putObject:put];
    [putTask continueWithBlock:^id(OSSTask *task) {
        //response.data = [NSString stringWithFormat:@"%@%@%@", bucketModel.domain, [bucketModel.domain hasSuffix:@"/"] ? @"" : @"/", put.objectKey];
        
       // NSString *realDomain = MWCache.ossConfig.ossConfig.domain;
        NSString *realDomain = bucketModel.domain;
        NSString *realPath = [NSString stringWithFormat:@"%@%@%@", realDomain, [realDomain hasSuffix:@"/"] ? @"" : @"/", put.objectKey];
        
        response.data = realPath;
        
        if (!task.error) {
            LHLog(@"消息附件上传成功:%@", response.data);
            response.code = GCResponseCodeSuccess;
        } else {
            LHLog(@"消息附件上传失败，过期： %d \n error : %@" , MWCache.ossConfig.ossConfig.isExpired, task.error);
            response.error = task.error;
            response.code = GCResponseCodeAttachmentUploadFailed;
            // 如果Socket没问题，这里重置下client，下次上传重新获取
//            if (GCModuleService.isSocketLoggedIn) _client = nil;
        }
        if (completion) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(response);
            });
        }
        return nil;
    }];
}

/// 并发上传多个文件，必须同个类型的文件
+ (void)uploadFilesWithDataArray:(NSArray <NSData *> *)dataArray filePathArray:(NSArray <NSString *> *)filePathArray fileType:(GCFileType)fileType bucketType:(GCOssBucketType)bucketType progress:(GCProgressBlock)progress completion:(MWResponseBlock)completion {
    
    BOOL isData = NO;
    NSArray *fileArray;
    if (dataArray.count) {
        isData = YES;
        fileArray = dataArray;
    } else if (filePathArray.count) {
        fileArray = filePathArray;
    } else {
        MWResponseModel *response = MWResponseModel.new;
        response.code = GCResponseCodeInvalidAttachment;
        if (completion) completion(response);
        return;
    }
    
    __block BOOL isSuccess = YES; // 是否上传成功
    NSMutableArray *responseArray = NSMutableArray.array; // 保存上传结果的数组
    dispatch_group_t group = dispatch_group_create();
    for (int i = 0; i < fileArray.count; i++) {
        dispatch_group_enter(group);
        id file = fileArray[i];
        [self uploadFileWithData:isData ? file : nil filePath:isData ? nil : file fileType:(fileType) bucketType:bucketType progress:i == 0 ? progress : nil completion:^(MWResponseModel *response) {
            [responseArray addObject:response];
            if (!response.isSuccess) isSuccess = NO;
            dispatch_group_leave(group);
        }];
    }
    
    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        if (completion) {
            MWResponseModel *response = MWResponseModel.new;
            response.data = responseArray;
            response.code = isSuccess ? GCResponseCodeSuccess : GCResponseCodeAttachmentUploadFailed;
            completion(response);
        }
    });
}

/// 上传视频/封面图文件
+ (void)uploadVideoWithPath:(NSString *)filePath coverImagePath:(NSString *)coverImagePath bucketType:(GCOssBucketType)bucketType progress:(GCProgressBlock)progress completion:(MWResponseBlock)completion {
    
    __block MWResponseModel *videoResponse;
    __block MWResponseModel *imageResponse;
    dispatch_group_t group = dispatch_group_create();
    dispatch_group_enter(group);
    [self uploadFileWithData:nil filePath:filePath fileType:(GCFileTypeVideo) bucketType:bucketType progress:progress completion:^(MWResponseModel *response) {
        videoResponse = response;
        dispatch_group_leave(group);
    }];
    
    dispatch_group_enter(group);
    [self uploadFileWithData:nil filePath:coverImagePath fileType:(GCFileTypeImage) bucketType:bucketType progress:nil completion:^(MWResponseModel *response) {
        imageResponse = response;
        dispatch_group_leave(group);
    }];
    
    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        if (videoResponse.isSuccess && imageResponse.isSuccess) {
            if (completion) {
                videoResponse.data = @[videoResponse.data, imageResponse.data];
                completion(videoResponse);
            }
        } else {
            if (completion) completion(videoResponse.isSuccess ? imageResponse : videoResponse);
        }
    });
}

#pragma mark - app配置信息

- (void)appConfigUpdate
{
    [[self makeReqOp:(GCReqOp_AppConfigUpdate)] SOCKET];
}


- (void)appConfigQuery{
    [[self makeReqOp:(GCReqOp_AppConfigQuery)] SOCKET];
}

#pragma mark - 一键搭讪

- (void)getOneKeyAccostList
{
    [[self makeReqOp:GCReqOp_ChatUpOnceList] SOCKET];
}

- (void)requestOneKeyAccost:(NSArray *)userIds
{
    [[[self makeParameters:@{@"userIds":userIds}] makeReqOp:GCReqOp_ChatUpOnce] SOCKET];
}


- (void)requestOneKeyAccostInIM
{
    [[self makeReqOp:GCReqOp_IMChatUpOnce] SOCKET];
    
}

#pragma mark - 获取视频卡、语音卡、聊天卡信息

- (void)requestFreeCardInfo
{
    
}

@end
