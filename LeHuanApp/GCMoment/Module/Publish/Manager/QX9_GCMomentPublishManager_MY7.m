//
//  GCMomentPublishManager.m
//  Pods
//
//  Created by HuanZheng on 2022/2/13.
//

#import "QX9_GCMomentPublishManager_MY7.h"
#import "TZImagePickerController.h"
#import "QX9_GCMomentPublishViewController_MY7.h"
#import "LeHuanApp-Swift.h"

#import "GCApi+Public.h"
#import "GCApi+Moment.h"
#import <YYModel/NSObject+YYModel.h>
#import "YYCategoriesMacro.h"
#import "QX9_GCFileTool_MY7.h"
#import "GCPublic.h"
#import "QX9_GCPermission_MY7.h"
#import "QX9_GCPublishPhotoView_MY7.h"
#import "LeHuanApp-Swift.h"

@interface QX9_GCMomentPublishManager_MY7 ()<TZImagePickerControllerDelegate>
//发布动态发起的控制器
@property (nonatomic, weak) UIViewController *fromVC;
//视频从asset导出到沙盒路径缓存
@property (nonatomic, strong) NSMutableDictionary *videoOutputCache;

@end

@implementation QX9_GCMomentPublishManager_MY7

#pragma mark - Public
/// 单例
+ (nonnull QX9_GCMomentPublishManager_MY7 *)shareInstance {
    static dispatch_once_t once;
    static QX9_GCMomentPublishManager_MY7 *instance;
    dispatch_once(&once, ^{
        instance = [[QX9_GCMomentPublishManager_MY7 alloc] init];
    });
    return instance;
}

/// 相册选择资源
- (void)startByPickImagesFromVC:(UIViewController *)viewController {
    [self getImagePickerWithSelectMaxCount:9 delegate:self completion:^(TZImagePickerController * _Nullable imagePickerController) {
        if (imagePickerController == nil) {
            return;
        }
        imagePickerController.allowPickingVideo = YES;
        imagePickerController.videoMaximumDuration = 60;
        imagePickerController.allowPickingMultipleVideo = NO;
        imagePickerController.autoDismiss = NO;
        imagePickerController.allowTakeVideo = YES;
        imagePickerController.allowTakePicture = YES;
        imagePickerController.showSelectedIndex = YES;
        imagePickerController.ignorePreViewVideo = YES;
        imagePickerController.canPlayOrTakeVideoHandler = ^BOOL {
//            BOOL canPlay = ![GCRtcModuleService tipRtcIfHasCall:YES];
//            return canPlay;
            return NO;
        };
        imagePickerController.modalPresentationStyle = UIModalPresentationFullScreen;
        [viewController presentViewController:imagePickerController animated:YES completion:nil];
        self.fromVC = viewController;
    }];
}

- (void)getImagePickerWithSelectMaxCount:(NSUInteger)maxCount delegate:(id)delegate completion:(void(^)(TZImagePickerController *_Nullable ctl))completion {
    [QX9_GCPermission_MY7 authorizeWithType:GCPermissionType_Photos completion:^(BOOL granted, BOOL firstTime) {
        if (granted) {
            TZImagePickerController *ctl = [[TZImagePickerController alloc] initForGoChatWithMaxImagesCount:maxCount delegate:delegate];
            ctl.canPlayOrTakeVideoHandler = ^BOOL{
//                BOOL canPlay = ![GCRtcModuleService tipRtcIfHasCall:YES];
                return NO;
            };
            dispatch_main_async_safe(^{
                !completion ?: completion(ctl);
            });
        } else {
            if (!granted && !firstTime) {
                NSString *msg = [NSString stringWithFormat:@"%@需要访问您的相册。点击“设置”前往系统设置允许%@访问您的相册",@"LeHuan",@"LeHuan"];
                
                [Global_lh_Current_VC.view showmsg:msg];
                
            }
            dispatch_main_async_safe(^{
                !completion ?: completion(nil);
            });
        }
    }];
}

/// 发布图片动态
/// @param model 请求model
/// @param photos 图片数组
/// @param completion 回调
- (void)publishMomentWithModel:(QX9_GCReqPublishMomentModel_MY7 *)model photos:(NSArray<UIImage *> *)photos completion:(void (^)(BOOL isSuccess, NSString *errStr))completion {
    @weakify(self);
    [self uploadMomentPhotos:photos completion:^(BOOL isSuccess, NSArray * _Nonnull urls) {
        @strongify(self);
        if (!isSuccess) {
            !completion ?: completion(NO, @"网络异常，请重试");
            return;
        }
        NSMutableArray *photoModels = [NSMutableArray array];
        [urls enumerateObjectsUsingBlock:^(NSString *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if (photos.count<= idx) {
                return;
            }
            GCPhotoModel *pModel = [GCPhotoModel new];
            pModel.src = obj;
            UIImage *ph = [photos objectAtIndex:idx];
            pModel.width = ph.size.width;
            pModel.height = ph.size.height;
            [photoModels addObject:pModel];
        }];
        model.pictures = [photoModels copy];
        model.video = nil;
        [self publishMomentWithModel:model completion:^(BOOL isSuccess, NSString *errStr) {
            !completion ?: completion(isSuccess, errStr);
        }];
    }];
}

/// 发布视频动态
/// @param model 请求model
/// @param video 视频asset
/// @param cover 视频封面
/// @param completion 回调
- (void)publishMomentWithModel:(QX9_GCReqPublishMomentModel_MY7 *)model video:(PHAsset *)video cover:(UIImage *)cover completion:(void (^)(BOOL isSuccess, NSString *errStr))completion {
    if (!video || !cover) {
        !completion ?: completion(NO, @"数据异常");
        return;
    }
    __block BOOL isSuccess = YES;
    dispatch_group_t group = dispatch_group_create();
    dispatch_group_enter(group);
    [self uploadMomentVideo:video completion:^(BOOL success, NSString *url) {
        if (!success) {
            isSuccess = NO;
        } else {
            model.video.src = url;
            model.pictures = nil;
        }
        dispatch_group_leave(group);
    }];
    dispatch_group_enter(group);
    [self uploadMomentPhotos:@[cover] completion:^(BOOL success, NSArray *urls) {
        if (!success) {
            isSuccess = NO;
        } else {
            NSString *pUrl = urls.firstObject;
            model.video.cover = pUrl;
        }
        dispatch_group_leave(group);
    }];
    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        if (!isSuccess) {
            !completion ?: completion(NO, @"网络异常，请重试");
            return;
        }
        [self publishMomentWithModel:model completion:^(BOOL isSuccess, NSString *errStr) {
            !completion ?: completion(isSuccess, errStr);
        }];
    });
}

/// 设置视频写入沙盒路径缓存
+ (void)setVideoOutputCache:(PHAsset *)videoAsset localPath:(NSString *)localPath {
    if (!videoAsset || localPath.length == 0) {
        return;
    }
    [[self shareInstance].videoOutputCache setObject:localPath forKey:videoAsset.localIdentifier];
}

/// 获取视频导出到沙盒路径缓存
+ (NSString *)getVideoOutputCacheWithAsset:(PHAsset *)videoAsset {
    if (!videoAsset) {
        return nil;
    }
    NSString *localPath = [[self shareInstance].videoOutputCache objectForKey:videoAsset.localIdentifier];
    if (![[NSFileManager defaultManager] fileExistsAtPath:localPath]) {
        [[self shareInstance].videoOutputCache removeObjectForKey:videoAsset.localIdentifier];
        return nil;
    }
    return localPath;
}
/// 发布动态
/// @param model 动态内容
/// @param completion 回调
- (void)publishMomentWithModel:(QX9_GCReqPublishMomentModel_MY7 *)model completion:(void(^)(BOOL isSuccess, NSString *errStr))completion {
    [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
        !completion ?: completion(YES, nil);
        [[NSNotificationCenter defaultCenter] postNotificationName:GCNotification_SendMomentSuccess object:nil];
    }] makeFailureHandler:^(MWResponseModel *response) {
        !completion ?: completion(NO, response.msg);
    }] publishMomentWithParam:[model yy_modelToJSONObject]];
}

#pragma mark - Private



/// 上传图片集
- (void)uploadMomentPhotos:(NSArray<UIImage *> *)photos completion:(void(^)(BOOL isSuccess, NSArray *))completion {
    dispatch_semaphore_t semaphore = dispatch_semaphore_create(0);
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        NSMutableArray *urls = [NSMutableArray array];
        __block BOOL errorHappen = NO;
        [photos enumerateObjectsUsingBlock:^(UIImage * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            NSData *imgData = UIImageJPEGRepresentation(obj, 1.0);
            if (imgData) {
                [GCApi uploadFileWithData:imgData filePath:nil fileType:GCFileTypeImage bucketType:GCOssBucketType_Moment progress:^(float progress) {
                        
                } completion:^(MWResponseModel *response) {
                    if (!response.isSuccess) {
                        errorHappen = YES;
                    } else {
                        NSString *url = response.data;
                        if (url.length) {
                            [urls addObject:url];
                        }
                    }
                    dispatch_semaphore_signal(semaphore);
                }];
            }
            dispatch_semaphore_wait(semaphore, DISPATCH_TIME_FOREVER);
            if (errorHappen) {
                *stop = YES;
            }
        }];
        dispatch_async(dispatch_get_main_queue(), ^{
            if (!errorHappen) {
                !completion ?: completion(YES, urls);
            } else {
                !completion ?: completion(NO, nil);
            }
        });
    });
}

/// 上传视频
- (void)uploadMomentVideo:(PHAsset *)videoAsset completion:(void (^)(BOOL, NSString *))completion {
    NSString *videoLocalPath = [QX9_GCMomentPublishManager_MY7 getVideoOutputCacheWithAsset:videoAsset];
    if (videoLocalPath.length) {
        [GCApi uploadFileWithData:nil filePath:videoLocalPath fileType:GCFileTypeVideo bucketType:GCOssBucketType_Moment progress:^(float progress) {
            
        } completion:^(MWResponseModel *response) {
            if (!response.isSuccess) {
                !completion ?: completion(NO, nil);
                return;
            }
            NSString *url = response.data;
            !completion ?: completion(YES, url);
        }];
    } else {
        [[TZImageManager manager] getVideoOutputPathWithAsset:videoAsset success:^(NSString *outputPath) {
            if (outputPath.length == 0) {
                !completion ?: completion(NO, nil);
                return;
            }
            [QX9_GCMomentPublishManager_MY7 setVideoOutputCache:videoAsset localPath:outputPath];
            [GCApi uploadFileWithData:nil filePath:outputPath fileType:GCFileTypeVideo bucketType:GCOssBucketType_Moment progress:^(float progress) {
                
            } completion:^(MWResponseModel *response) {
                if (!response.isSuccess) {
                    !completion ?: completion(NO, nil);
                    return;
                }
                NSString *url = response.data;
                !completion ?: completion(YES, url);
            }];
        } failure:^(NSString *errorMessage, NSError *error) {
            !completion ?: completion(NO, nil);
        }];
    }

}

/// 跳转到发布编辑页
- (void)jump2PublishViewControllerWithPhotos:(NSArray<UIImage *> *)photos sourceAssets:(NSArray *)assets videoCover:(UIImage *)videoCover videoAsset:(PHAsset *)videoAsset {
    QX9_GCMomentPublishViewController_MY7 *ctl = [[QX9_GCMomentPublishViewController_MY7 alloc] init];
    if (photos.count) {
        ctl.selectedPhotos = [NSMutableArray arrayWithArray:photos];
    }
    if (assets) {
        ctl.selectedAssets = [NSMutableArray arrayWithArray:assets];
    }
    ctl.videoCover = videoCover;
    ctl.videoAsset = videoAsset;
    LHBaseNavigationController *nav = [[LHBaseNavigationController alloc] initWithRootViewController:ctl];
    [self.fromVC presentViewController:nav animated:YES completion:nil];
}

#pragma mark - TZImagePickerControllerDelegate

- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingPhotos:(NSArray<UIImage *> *)photos sourceAssets:(NSArray *)assets isSelectOriginalPhoto:(BOOL)isSelectOriginalPhoto infos:(NSArray<NSDictionary *> *)infos {
    [picker dismissViewControllerAnimated:YES completion:nil];
    [self jump2PublishViewControllerWithPhotos:photos sourceAssets:assets videoCover:nil videoAsset:nil];
}

- (void)tz_imagePickerControllerDidCancel:(TZImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES completion:nil];
}

- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingVideo:(UIImage *)coverImage sourceAssets:(PHAsset *)asset {
    if (asset.duration > 60.5) {
        [Global_lh_Current_VC.view showmsg:@"不可上传超过60s的视频"];
        return;
    }
    [picker dismissViewControllerAnimated:YES completion:nil];
    [self jump2PublishViewControllerWithPhotos:nil sourceAssets:nil videoCover:coverImage videoAsset:asset];
}

#pragma mark - Getter

- (NSMutableDictionary *)videoOutputCache {
    if (!_videoOutputCache) {
        _videoOutputCache = [NSMutableDictionary dictionary];
    }
    return _videoOutputCache;
}

@end
