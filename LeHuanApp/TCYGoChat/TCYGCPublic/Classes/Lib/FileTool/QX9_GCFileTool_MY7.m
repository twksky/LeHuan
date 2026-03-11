//
//  GCFileTool.m
//  GCPublic
//
//  Created by alfie on 2022/1/26.
//

#import "QX9_GCFileTool_MY7.h"
#import <YYCategories/NSString+YYAdd.h>
#import <MWToast/MWToast.h>
#import <GCPublic/GCDataSource.h>
#import <SDWebImage/SDImageCache.h>
#import "QX9_GCPermissionPhotos_MY7.h"
#import <xlsxwriter/xlsxwriter.h>
#import <GCPublic/GCInviteIncomeModel.h>
#import <GCPublic/GCPublic.h>
#import "QX9_GCPlistInfo_MY7.h"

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
            NSLog(@"-------------------------- 写入PHAsset文件 path:%@ error:%@, asset:%@ --------------------------", path, error, asset);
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
                NSLog(@"-------------------------- 写入PHAsset文件 path:%@ error:%@, asset:%@ --------------------------", path, error, asset);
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
                NSError *err = [NSError errorWithDomain:@"writeVideoAssetError" code:GCResponseCodeInvalidPHAsset userInfo:nil];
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
                                NSLog(@"保存照片出错:%@",error.localizedDescription);
                            }
                            if (completion) {
                                completion(error);
                            }
                        }
                    });
                }];
            } else {
                completion([NSError errorWithDomain:@"com.mostone.gochat" code:GCResponseCodeInvalidAttachment userInfo:nil]);
            }
        } else {
            if (firstTime) {
                return;
            }
            NSString *msg = [NSString stringWithFormat:@"%@需要访问您的相册。点击“设置”前往系统设置允许%@访问您的相册",kAppName,kAppName];
            [MWAlerter alertTitle:nil msg:msg leftTitle:@"取消" leftAction:nil rightTitle:@"去设置" rightAction:^(MWAlerter *alerter) {
                [GCModuleService openAppSetting];
            } hideWhenTouchOutside:YES];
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
        completion([NSError errorWithDomain:@"com.mostone.gochat" code:GCResponseCodeInvalidAttachment userInfo:nil]);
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
                                NSLog(@"保存视频出错:%@",error.localizedDescription);
                            }
                            if (completion) {
                                completion(error);
                            }
                        }
                    });
                }];
            } else {
                completion([NSError errorWithDomain:@"com.mostone.gochat" code:GCResponseCodeInvalidAttachment userInfo:nil]);
            }
        } else {
            if (firstTime) {
                return;
            }
            NSString *msg = [NSString stringWithFormat:@"%@需要访问您的相册。点击“设置”前往系统设置允许%@访问您的相册",kAppName,kAppName];
            
            [MWAlerter alertTitle:nil msg:msg leftTitle:@"取消" leftAction:nil rightTitle:@"去设置" rightAction:^(MWAlerter *alerter) {
                [GCModuleService openAppSetting];
            } hideWhenTouchOutside:YES];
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
    UIViewController *vc = UIApplication.sharedApplication.delegate.window.rootViewController;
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
        GCLog(@"%@", error);
    }
    return ret;
}


#pragma mark - 原生分享
+ (void)shareObject:(id)object {
    if (!object) return;
    UIActivityViewController *controller = [[UIActivityViewController alloc] initWithActivityItems:@[object] applicationActivities:nil];
    [GoChat.currentVc presentViewController:controller animated:YES completion:nil];
}


#pragma mark - Excel
/// 导出收益明细
+ (void)exportIncomeData:(NSArray <GCInviteIncomeModel *> *)data num:(int32_t)dayNum {
    if (![data isKindOfClass:NSArray.class] || !data.count) {
       // MWToast.showMsg(@"暂无近一个月内数据");
        MWToast.showMsg(@"暂无数据");
        return;
    }
    int lines = 4;
    // 文件路径
    NSString *filePath = [NSHomeDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"Documents/GoChat/Web"]];
    if (![NSFileManager.defaultManager fileExistsAtPath:filePath]) {
        [NSFileManager.defaultManager createDirectoryAtPath:filePath withIntermediateDirectories:YES attributes:nil error:nil];
    }
    int64_t timestamp = ServerTimestamp;
    
    NSString *title = (dayNum == 1) ? @"昨日收益明细":[NSString stringWithFormat:@"近%@日收益明细",@(dayNum)];
    /*
    NSString *title = [NSString stringWithFormat:@"推广收益明细%@至%@", [NSDate stringFromTimeInterval:(timestamp-3600L*1000*24*dayNum) formatString:@"MM月dd日"], [NSDate stringFromTimeInterval:timestamp formatString:@"MM月dd日"]];*/
    // 拼接 cache路径 + 名为xlsxName的文件   注意：该路径下的文件名一定要和后续导出的文件名保持一致，否则后续执行导出操作时，读取不到该文件
    NSString *filename = [NSString stringWithFormat:@"%@/%@.xlsx", filePath, title];
    // 创建新xlsx文件，路径需要转成c字符串
    lxw_workbook  *workbook  = workbook_new([filename UTF8String]);
    // 创建sheet
    lxw_worksheet *worksheet = workbook_add_worksheet(workbook, NULL);

    // 格式1
    lxw_format *titleformat = workbook_add_format(workbook);
    // 加粗
    format_set_bold(titleformat);
    // 字体尺寸
    format_set_font_size(titleformat, 20);
    // 内容垂直居中
    format_set_align(titleformat, LXW_ALIGN_VERTICAL_CENTER);
    // 内容水平居中
    format_set_align(titleformat, LXW_ALIGN_CENTER);
    // 合并单元格。0行0列到0行4列合并为一行，并设定内容为"（山东）文旅惠民消费券《核销结算表》"
    worksheet_merge_range(worksheet, 0, 0, 0, lines-1, [title cStringUsingEncoding:NSUTF8StringEncoding], titleformat);
    // 格式2
    lxw_format *columnTitleformat = workbook_add_format(workbook);
    // 内容垂直居中
    format_set_align(columnTitleformat, LXW_ALIGN_VERTICAL_CENTER);
    // 内容水平居中
    format_set_align(columnTitleformat, LXW_ALIGN_CENTER);
    // 第1行的高度为20，并将格式2应用到该行上。注意 行的高度和列表的宽度的值单位不一样，此50非彼50
    worksheet_set_row(worksheet, 1, 0, columnTitleformat);

    // 宽度为30。注意 此30非彼30
    worksheet_set_column(worksheet, 0, lines, 30.0, NULL);
    // 第2行的高度为30，并将格式2应用到该行上。注意 行的高度和列表的宽度的值单位不一样，此30非彼30
    worksheet_set_row(worksheet, 2, 30, columnTitleformat);

    // 将"序号"写入到2行0列
    
    NSArray *coloums = @[@"序号",@"受邀人",@"受邀人账号",@"贡献收益（积分）",@"时间"];
    [coloums enumerateObjectsUsingBlock:^(NSString*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        worksheet_write_string(worksheet, 2, idx, [obj UTF8String], columnTitleformat);
    }];
    
//    int  rowA = 3 + (int)data.count;
//    // 合并单元格。rowA行0列 到 rowA行5列合并为一行，并设定内容为 "合计："
//    worksheet_merge_range(worksheet, rowA,  0 ,rowA, 5, [@"合计：" cStringUsingEncoding:NSUTF8StringEncoding], columnTitleformat);
//    // 第rowA行的高度为50。注意 行的高度和列表的宽度的值单位不一样，此50非彼50
//    worksheet_set_row(worksheet, rowA, 50, columnTitleformat);
//    float discountPrice = 0.00;
//    float realPrice = 0.00;
//    // 统计 优惠（券）所在列的总价 和 实付金额 所在列的总价
////    for (int i = 0; i < data.count; i++) {
////        ZB_AccountModel *model = self.accountDataArray[i];
////        discountPrice = discountPrice + [model.discountMoney floatValue];
////        realPrice = realPrice + [model.payment floatValue];
////    }
//    // 将优惠（券）所在列的总价写入到rowA行7列
//    worksheet_write_string(worksheet, rowA, 7, [[NSString stringWithFormat:@"%.2lf",discountPrice] UTF8String], columnTitleformat);
//    // 将实付金额 所在列的总价写入到rowA行8列
//    worksheet_write_string(worksheet, rowA, 8, [[NSString stringWithFormat:@"%.2lf",realPrice] UTF8String], columnTitleformat);

    // 遍历数据源，将表格数据写入到某行某列中
    for (int i = 0; i < data.count; i++) {
        GCInviteIncomeModel *model = data[i];
        if(timestamp - model.incomeTime >3600L*1000*24*(dayNum+0.99)){
            continue;
        }
        worksheet_set_row(worksheet, 3+i, 30, columnTitleformat);
        
        NSString *sortId = [NSString stringWithFormat:@"%d",i+1];
        NSString *nickName = model.nickname;
        NSString *account = @(model.account).stringValue;
        NSString *pointNum = model.pointNum;
        NSString *incomeTime = [NSDate stringFromTimeInterval:model.incomeTime formatString:@"yyyy-MM-dd HH:mm"];
        NSArray *values = @[sortId,nickName,account,pointNum,incomeTime];
        
        [values enumerateObjectsUsingBlock:^(NSString*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            
            worksheet_write_string(worksheet, 3+i, idx, [obj UTF8String], columnTitleformat);
        }];
        
    }
    //保存
    workbook_close(workbook);
    
//    filePath = [NSString stringWithFormat:@"%@/ExportIncome.xlsx", filePath];
    [QX9_GCFileTool_MY7 shareObject:[NSURL fileURLWithPath:filename]];
}

/// 导出我的邀请收益明细
+ (void)exportInviteData:(NSArray *)data nickname:(NSString *)nickname {
    if (![data isKindOfClass:NSArray.class] || !data.count) {
        //MWToast.showMsg(@"暂无近一个月内数据");
        MWToast.showMsg(@"暂无数据");
        return;
    }
    
    int dayNum = 7;
    
    int lines = 3;
    int64_t timestamp = ServerTimestamp;
    NSString *title = [NSString stringWithFormat:@"%@贡献积分统计%@至%@", nickname, [NSDate stringFromTimeInterval:(timestamp-3600L*1000*24*dayNum) formatString:@"MM月dd日"], [NSDate stringFromTimeInterval:timestamp formatString:@"MM月dd日"]];
    // 文件路径
    NSString *filePath = [NSHomeDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"Documents/GoChat/Web"]];
    if (![NSFileManager.defaultManager fileExistsAtPath:filePath]) {
        [NSFileManager.defaultManager createDirectoryAtPath:filePath withIntermediateDirectories:YES attributes:nil error:nil];
    }
    // 拼接 cache路径 + 名为xlsxName的文件   注意：该路径下的文件名一定要和后续导出的文件名保持一致，否则后续执行导出操作时，读取不到该文件
    NSString *filename = [NSString stringWithFormat:@"%@/%@.xlsx", filePath, title];
    // 创建新xlsx文件，路径需要转成c字符串
    lxw_workbook  *workbook  = workbook_new([filename UTF8String]);
    // 创建sheet
    lxw_worksheet *worksheet = workbook_add_worksheet(workbook, NULL);

    // 格式1
    lxw_format *titleformat = workbook_add_format(workbook);
    // 加粗
    format_set_bold(titleformat);
    // 字体尺寸
    format_set_font_size(titleformat, 20);
    // 内容垂直居中
    format_set_align(titleformat, LXW_ALIGN_VERTICAL_CENTER);
    // 内容水平居中
    format_set_align(titleformat, LXW_ALIGN_CENTER);
    worksheet_merge_range(worksheet, 0, 0, 0, lines, [[NSString stringWithFormat:@"下级收益明细(%@)", nickname] cStringUsingEncoding:NSUTF8StringEncoding], titleformat);
    // 格式2
    lxw_format *columnTitleformat = workbook_add_format(workbook);
    // 内容垂直居中
    format_set_align(columnTitleformat, LXW_ALIGN_VERTICAL_CENTER);
    // 内容水平居中
    format_set_align(columnTitleformat, LXW_ALIGN_CENTER);
    // 第1行的高度为20，并将格式2应用到该行上。注意 行的高度和列表的宽度的值单位不一样，此50非彼50
    worksheet_set_row(worksheet, 1, 0, columnTitleformat);

    // 宽度为30。注意
    worksheet_set_column(worksheet, 0, lines-1, 30.0, NULL);
    // 第2行的高度为30，并将格式2应用到该行上。注意 行的高度和列表的宽度的值单位不一样，此30非彼30
    worksheet_set_row(worksheet, 2, 30, columnTitleformat);
    
    

    // 将"序号"写入到2行0列
    worksheet_write_string(worksheet, 2, 0, [@"序号" UTF8String], columnTitleformat);
    // 将"企业名称"写入到2行1列
    worksheet_write_string(worksheet, 2, 1, [@"日期" UTF8String], columnTitleformat);
    // 将"商家账号"写入到2行2列
    worksheet_write_string(worksheet, 2, 2, [@"贡献积分" UTF8String], columnTitleformat);

//    int  rowA = 3 + (int)data.count;
//    // 合并单元格。rowA行0列 到 rowA行5列合并为一行，并设定内容为 "合计："
//    worksheet_merge_range(worksheet, rowA,  0 ,rowA, 5, [@"合计：" cStringUsingEncoding:NSUTF8StringEncoding], columnTitleformat);
//    // 第rowA行的高度为50。注意 行的高度和列表的宽度的值单位不一样，此50非彼50
//    worksheet_set_row(worksheet, rowA, 50, columnTitleformat);
//    float discountPrice = 0.00;
//    float realPrice = 0.00;
//    // 统计 优惠（券）所在列的总价 和 实付金额 所在列的总价
////    for (int i = 0; i < data.count; i++) {
////        ZB_AccountModel *model = self.accountDataArray[i];
////        discountPrice = discountPrice + [model.discountMoney floatValue];
////        realPrice = realPrice + [model.payment floatValue];
////    }
//    // 将优惠（券）所在列的总价写入到rowA行7列
//    worksheet_write_string(worksheet, rowA, 7, [[NSString stringWithFormat:@"%.2lf",discountPrice] UTF8String], columnTitleformat);
//    // 将实付金额 所在列的总价写入到rowA行8列
//    worksheet_write_string(worksheet, rowA, 8, [[NSString stringWithFormat:@"%.2lf",realPrice] UTF8String], columnTitleformat);

    // 遍历数据源，将表格数据写入到某行某列中
    for (int i = 0; i < data.count; i++) {
        GCInviteIncomeModel *model = data[i];
        if(timestamp - model.incomeTime >3600L*1000*24*(dayNum+0.99)){
            continue;
        }
        
        worksheet_set_row(worksheet, 3+i, 30, columnTitleformat);
        worksheet_write_string(worksheet, 3+i, 0, [[NSString stringWithFormat:@"%d",i+1] UTF8String], columnTitleformat);
        worksheet_write_string(worksheet, 3+i, 1, [[NSDate stringFromTimeInterval:model.incomeTime formatString:@"yyyy-MM-dd"] UTF8String], columnTitleformat);
        worksheet_write_string(worksheet, 3+i, 2, [model.pointNum UTF8String], columnTitleformat);
    }
    //保存
    workbook_close(workbook);
    
//    filePath = [NSString stringWithFormat:@"%@/ExportIncome.xlsx", filePath];
    [QX9_GCFileTool_MY7 shareObject:[NSURL fileURLWithPath:filename]];
}



#pragma 获取本地Json数据
+ (id)getJsonDataForPath:(NSString *)path{
    
    NSData *jsonData = [[NSData alloc] initWithContentsOfFile:path];
    NSError *error;
    if (!jsonData) {
        NSLog(NSLocalizedString(@"JSON文件%@ 解码失败 error--", nil),path);
        return nil;
    } else {
        id jsonObj = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&error];
        return jsonObj;
    }
    
}


@end
