//
//  GCFileTool.m
//  GCPublic
//
//  Created by apple on 2022/1/26.
//

#import "QX9_GCFileTool_MY7.h"
#import <YYCategories/NSString+YYAdd.h>

#import "GCDataSource.h"
#import <SDWebImage/SDImageCache.h>

#import "QX9_GCPermissionPhotos_MY7.h"
#import "GCPublic.h"


@implementation QX9_GCDocument_MY7

- (BOOL)loadFromContents:(id)contents ofType:(NSString *)typeName error:(NSError * _Nullable __autoreleasing *)outError {
    self.data = contents;
    return YES;
}

@end


@interface QX9_GCFileTool_MY7 () <UIDocumentPickerDelegate>

/** 选择完文件的回调 */
@property (nonatomic, copy) GCPickDocumentCompletion    pickDocumentCompletion;

/** 保存图片/视频到本地的回调 */
@property (nonatomic, copy) void (^saveImageCompletion)(NSError *error);

@end


@implementation QX9_GCFileTool_MY7

/// 返回相对路径，作为SDWebImage存储的Key
+ (NSString *)relativePathForUrl:(NSString *)url {
    NSString *homeDirectory = NSHomeDirectory();
    if ([url containsString:homeDirectory]) return [url componentsSeparatedByString:homeDirectory].lastObject;
    return url;
}

#pragma mark - 创建聊天文件地址
+ (NSString *)createIMPathWithType:(GCFileType)type {
    NSString *suffix = @"";
    NSString *childPath = @"Common";
    switch (type) {
        case GCFileTypeImage:
            suffix = @".jpg";
            childPath = @"Pics";
            break;
            
        case GCFileTypeVideo:
            suffix = @".mp4";
            childPath = @"Videos";
            break;
            
        case GCFileTypeVoice:
            suffix = @".wav";
            childPath = @"Voices";
            break;
            
        case GCFileTypeVideoImage:
            suffix = @".jpg";
            childPath = @"VideoCover";
            break;
        default:
            break;
    }
    
    NSString *path = [NSString stringWithFormat:@"%@/GoChatIMFile/%@/%@", NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject, [NSString stringWithFormat:@"%lld", MWCache.user.userId].md5String,childPath];
    BOOL succeed = YES;
    if (![NSFileManager.defaultManager fileExistsAtPath:path]) {
        succeed = [NSFileManager.defaultManager createDirectoryAtPath:path withIntermediateDirectories:YES attributes:nil error:nil];
    }
    return [path stringByAppendingFormat:@"/%.0f_%d%@", NSDate.date.timeIntervalSince1970 * 1000, (arc4random() % 9999), suffix];
}


#pragma mark - 将PHAsset写入本地文件
+ (void)writePHAsset:(PHAsset *)asset completion:(void (^)(NSString *, UIImage *, NSData *, AVURLAsset *, NSError *))completion {
    
    NSArray *assetResources = [PHAssetResource assetResourcesForAsset:asset];
    NSString *path;
    PHAssetResource *resource;
    PHAssetResourceRequestOptions *resourceOptions = [PHAssetResourceRequestOptions new];
    resourceOptions.networkAccessAllowed = NO; //不支持icloud上传
    
    if (asset.mediaType == PHAssetMediaTypeImage) {
        // 图片类型
        path = [self createIMPathWithType:GCFileTypeImage];
        for (PHAssetResource *assetRes in assetResources) {
           if (assetRes.type == PHAssetResourceTypePhoto) {
               resource = assetRes;
           }
        }
        PHImageRequestOptions *options = [PHImageRequestOptions new];
        options.version = PHImageRequestOptionsVersionCurrent;
        options.deliveryMode = PHImageRequestOptionsDeliveryModeHighQualityFormat;
        options.resizeMode = PHImageRequestOptionsResizeModeNone;
        options.networkAccessAllowed = NO;
        options.synchronous = YES;
        [[PHImageManager defaultManager] requestImageDataForAsset:asset
                                                          options:options
                                                    resultHandler:^(NSData *imageData, NSString *dataUTI, UIImageOrientation orientation, NSDictionary *info) {
            NSError *error;
            UIImage *img = [UIImage imageWithData:imageData];
            NSData *imgData = UIImageJPEGRepresentation(img, 1.0);
            [imgData writeToFile:path options:NSDataWritingAtomic error:&error];
            if (completion) {
                completion(path, img, imgData, nil, error);
            }
            LHLog(@"-------------------------- 写入PHAsset文件 path:%@ error:%@, asset:%@ --------------------------", path, error, asset);
        }];
        
    } else if (asset.mediaType == PHAssetMediaTypeVideo) {
        // 视频类型
        path = [self createIMPathWithType:GCFileTypeVideo];
        for (PHAssetResource *assetRes in assetResources) {
           if (assetRes.type == PHAssetResourceTypePairedVideo || assetRes.type == PHAssetResourceTypeVideo) {
               resource = assetRes;
           }
        }
        PHVideoRequestOptions* options = [[PHVideoRequestOptions alloc] init];
        options.version = PHVideoRequestOptionsVersionOriginal;
        options.deliveryMode = PHVideoRequestOptionsDeliveryModeAutomatic;
        options.networkAccessAllowed = YES;
        [[PHImageManager defaultManager] requestAVAssetForVideo:asset options:options resultHandler:^(AVAsset* avasset, AVAudioMix* audioMix, NSDictionary* info){
            [[PHAssetResourceManager defaultManager] writeDataForAssetResource:resource toFile:[NSURL fileURLWithPath:path] options:resourceOptions completionHandler:^(NSError *_Nullable error) {
                if (!error) {
                    // 获取首帧封面图
                    AVAssetImageGenerator *assetGenerator = [[AVAssetImageGenerator alloc] initWithAsset:avasset];
                    assetGenerator.appliesPreferredTrackTransform = YES;
                    CMTime actualTime;
                    CGImageRef cgImage = [assetGenerator copyCGImageAtTime:CMTimeMakeWithSeconds(0.0, 600) actualTime:&actualTime error:&error];
                    UIImage *image = [[UIImage alloc] initWithCGImage:cgImage];
                    CGImageRelease(cgImage);
                    if (completion) {
                         completion(path, image, UIImageJPEGRepresentation(image, 1.f), (AVURLAsset *)avasset, error);
                    }
                   
                } else {
                    if (completion) {
                        completion(path, nil, nil, (AVURLAsset *)avasset, error);
                    }
                }
                LHLog(@"-------------------------- 写入PHAsset文件 path:%@ error:%@, asset:%@ --------------------------", path, error, asset);
            }];
        }];
    }
}

/// 将系统相册的视频写入本地文件
+ (void)writeVideoAsset:(PHAsset *)asset completion:(void (^)(NSString *videoPath, NSString *imagePath, AVURLAsset *avasset, NSError *error))completion {
    
    [QX9_GCFileTool_MY7 writePHAsset:asset completion:^(NSString *path, UIImage *image, NSData *imageData, AVURLAsset *avasset, NSError *error) {
        if (!error) {
            if (asset.mediaType == PHAssetMediaTypeVideo) {
                NSString *coverImageUrl = [QX9_GCFileTool_MY7 createIMPathWithType:(GCFileTypeImage)];
                NSString *relativePath = [QX9_GCFileTool_MY7 relativePathForUrl:coverImageUrl];
                [imageData writeToFile:coverImageUrl options:NSDataWritingAtomic error:nil];
                [SDImageCache.sharedImageCache storeImage:image forKey:relativePath completion:nil];
                if (completion) completion(path, coverImageUrl, avasset, nil);
            } else {
                NSError *err = [NSError errorWithDomain:@"writeVideoAssetError" code:-999 userInfo:nil];
                if (completion) completion(nil, nil, avasset, err);
            }
        } else {
            if (completion) completion(nil, nil, avasset, error);
        }
    }];
}


#pragma mark - 保存图片到本地
/// 保存图片到本地相册
+ (void)saveImageToAlbum:(id)image completion:(void(^)(NSError *error))completion {
    [QX9_GCPermissionPhotos_MY7 authorizeWithCompletion:^(BOOL granted, BOOL firstTime) {
        if (granted) {
            UIImage *img;
            if ([image isKindOfClass:UIImage.class]) {
                img = image;
            } else if ([image isKindOfClass:NSData.class]) {
                img = [UIImage imageWithData:image];
            } else if ([image isKindOfClass:NSString.class]) {
                img = [SDImageCache.sharedImageCache imageFromCacheForKey:image];
            }
            if (img) {
                [[PHPhotoLibrary sharedPhotoLibrary] performChanges:^{
                    PHAssetChangeRequest *request = [PHAssetChangeRequest creationRequestForAssetFromImage:img];
                    request.creationDate = [NSDate date];
                } completionHandler:^(BOOL success, NSError *error) {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        if (success && completion) {
                            !completion ?: completion(nil);
                        } else {
                            if (error) {
                                LHLog(@"保存照片出错:%@",error.localizedDescription);
                            }
                            if (completion) {
                                completion(error);
                            }
                        }
                    });
                }];
            } else {
                completion([NSError errorWithDomain:@"writeVideoAssetError" code:-999 userInfo:nil]);
            }
        } else {
            if (firstTime) {
                return;
            }
            NSString *msg = [NSString stringWithFormat:@"%@需要访问您的相册。点击“设置”前往系统设置允许%@访问您的相册",@"LeHuan",@"LeHuan"];
            
            [Global_lh_Current_VC.view showmsg:msg];
        }
    }];
}

/// 保存回调
- (void)image:(UIImage *)image didFinishSavingWithError:(NSError *)error contextInfo:(void *)contextInfo {
    if (self.saveImageCompletion) self.saveImageCompletion(error);
}


#pragma mark - 保存视频到本地相册
+ (void)saveVideoToAlbum:(NSString *)videoPath completion:(void (^)(NSError *))completion {
    if (!videoPath) {
        completion([NSError errorWithDomain:@"writeVideoAssetError" code:-999 userInfo:nil]);
        return;
    }
    [QX9_GCPermissionPhotos_MY7 authorizeWithCompletion:^(BOOL granted, BOOL firstTime) {
        if (granted) {
            BOOL compatible = UIVideoAtPathIsCompatibleWithSavedPhotosAlbum(videoPath);
            if (compatible) {
        //        UISaveVideoAtPathToSavedPhotosAlbum(videoPath, tool, @selector(video:didFinishSavingWithError:contextInfo:), nil);
                [[PHPhotoLibrary sharedPhotoLibrary] performChanges:^{
                    PHAssetChangeRequest *request = [PHAssetChangeRequest creationRequestForAssetFromVideoAtFileURL:[NSURL fileURLWithPath:videoPath]];
                    request.creationDate = [NSDate date];
                } completionHandler:^(BOOL success, NSError *error) {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        if (success && completion) {
                            !completion ?: completion(nil);
                        } else {
                            if (error) {
                                LHLog(@"保存视频出错:%@",error.localizedDescription);
                            }
                            if (completion) {
                                completion(error);
                            }
                        }
                    });
                }];
            } else {
                completion([NSError errorWithDomain:@"writeVideoAssetError" code:-999 userInfo:nil]);
            }
        } else {
            if (firstTime) {
                return;
            }
            NSString *msg = [NSString stringWithFormat:@"%@需要访问您的相册。点击“设置”前往系统设置允许%@访问您的相册",@"LeHuan",@"LeHuan"];
            
            [Global_lh_Current_VC.view showmsg:msg];
        }
    }];
}

- (void)video:(NSString *)videoPath didFinishSavingWithError:(NSError *)error contextInfo:(void *)contextInfo {
    if (self.saveImageCompletion) self.saveImageCompletion(error);
}


#pragma mark - 文件
/// 选择文件
- (void)pickDocumentCompletion:(GCPickDocumentCompletion)completion {
    
    self.pickDocumentCompletion = completion;
    NSArray *documentTypes = @[@"public.content", @"public.text", @"public.item" , @"public.plain-text", @"public.data", @"public.source-code", @"public.image", @"public.audiovisual-content", @"com.adobe.pdf",@"com.apple.keynote.key", @"com.microsoft.word.doc", @"com.microsoft.excel.xls",@"com.microsoft.powerpoint.ppt"];
    UIDocumentPickerViewController *documentVc = [[UIDocumentPickerViewController alloc] initWithDocumentTypes:documentTypes inMode:UIDocumentPickerModeOpen];
    documentVc.delegate = self;
    documentVc.modalPresentationStyle = UIModalPresentationFullScreen;
    if (@available(iOS 11.0, *)){
       UIScrollView.appearance.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentAutomatic;
    } else {
        documentVc.automaticallyAdjustsScrollViewInsets = YES;
    }
    UIViewController *vc = Global_LH_Windows.rootViewController;
    while (vc.presentedViewController) {
        vc = vc.presentedViewController;
    }
    [vc presentViewController:documentVc animated:YES completion:nil];
}

/// UIDocumentPickerDelegate - 选择完文件
- (void)documentPicker:(UIDocumentPickerViewController *)controller didPickDocumentAtURL:(NSURL *)url {
    
    NSString *fileName = [url.absoluteString componentsSeparatedByString:@"/"].lastObject.stringByRemovingPercentEncoding;
    NSString *fileType = fileName.pathExtension;
    NSArray *videosType = @[@"MP4",@"MOV"];
    NSArray *imagesType = @[@"PNG",@"JPEG",@"GIF",@"WebP",@"TIFF",@"HEIC",@"HEIF",@"JPG"];
    
    // 判断iCloud是否可用
    if (![NSFileManager.defaultManager URLForUbiquityContainerIdentifier:nil]) {
        if (self.pickDocumentCompletion) {
            self.pickDocumentCompletion(url.absoluteString, fileName, nil, @"iCloud不可用");
        }
        return;
    }
    
    QX9_GCDocument_MY7 *document = [[QX9_GCDocument_MY7 alloc] initWithFileURL:url];
    __weak typeof(document) weakDoc = document;
    // 打开文件
    [document openWithCompletionHandler:^(BOOL success) {
        
        [weakDoc closeWithCompletionHandler:nil];
        NSData *data = weakDoc.data;
        BOOL isSuccess = NO;
        // 判断文件类型
        if ([videosType containsObject:fileType.uppercaseString] || [imagesType containsObject:fileType.uppercaseString]) isSuccess = YES;
        if ([data isKindOfClass:NSFileWrapper.class]) isSuccess = NO;
        if (self.pickDocumentCompletion) self.pickDocumentCompletion(url.absoluteString, fileName, data, isSuccess ? nil : @"文件发送失败!");
    }];
}


#pragma mark - 删除沙盒文件
+ (BOOL)deleteFileWithPath:(NSString *)path {
    if (path.length == 0) {
        return NO;
    }
    NSError *error = nil;
    BOOL ret = [[NSFileManager defaultManager] removeItemAtPath:path error:&error];
    if (!ret) {
        LHLog(@"%@", error);
    }
    return ret;
}


#pragma mark - 原生分享
+ (void)shareObject:(id)object {
    if (!object) return;
    UIActivityViewController *controller = [[UIActivityViewController alloc] initWithActivityItems:@[object] applicationActivities:nil];
    [GoChat.currentVc presentViewController:controller animated:YES completion:nil];
}

#pragma 获取本地Json数据
+ (id)getJsonDataForPath:(NSString *)path{
    
    NSData *jsonData = [[NSData alloc] initWithContentsOfFile:path];
    NSError *error;
    if (!jsonData) {
//        LHLog(NSLocalizedString(@"JSON文件%@ 解码失败 error--", nil),path);
        return nil;
    } else {
        id jsonObj = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&error];
        return jsonObj;
    }
    
}


#pragma mark - 从网络下载图片

+ (void)loadImageWithUrl:(NSString *)url 
              completion:(void (^)(BOOL fromCache, UIImage *resultImg))completion
{
   
    if (!url || url.length<0) {
        !completion ?: completion(NO,nil);
    }
    
    BOOL exists = [SDImageCache.sharedImageCache diskImageDataExistsWithKey:url];
    
    if (exists) {
        UIImage* image =  [SDImageCache.sharedImageCache imageFromCacheForKey:url];
        !completion ?: completion(YES,image);
        
        return;
    }
    
    [SDWebImageDownloader.sharedDownloader downloadImageWithURL:[NSURL URLWithString:url] completed:^(UIImage * _Nullable image, NSData * _Nullable data, NSError * _Nullable error, BOOL finished) {
        if (image) {
            [SDImageCache.sharedImageCache storeImage:image forKey:url completion:nil];
        }
       
        dispatch_async(dispatch_get_main_queue(), ^{
            !completion ?: completion(NO,image);
        });
    }];
    
}


@end
