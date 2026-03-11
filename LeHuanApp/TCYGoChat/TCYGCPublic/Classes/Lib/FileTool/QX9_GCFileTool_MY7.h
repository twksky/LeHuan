//
//  GCFileTool.h
//  GCPublic
//
//  Created by alfie on 2022/1/26.
//
//  文件工具

#import <Foundation/Foundation.h>
#import <Photos/Photos.h>
#import "GCDefines_Enum.h"

@class AVURLAsset;
@class GCInviteIncomeModel;

typedef void (^GCPickDocumentCompletion)(NSString *url, NSString *fileName, NSData *data, NSString *errorMsg);

@interface QX9_GCFileTool_MY7 : NSObject

/// 创建聊天文件地址
+ (NSString *)createIMPathWithType:(GCFileType)type;

/// 返回相对路径，作为SDWebImage存储的Key
+ (NSString *)relativePathForUrl:(NSString *)url;

/// 将PHAsset写入本地文件
+ (void)writePHAsset:(PHAsset *)asset completion:(void (^)(NSString *path, UIImage *image, NSData *imageData, AVURLAsset *avasset, NSError *error))completion;

/// 将系统相册的视频写入本地文件，会同时写入封面
+ (void)writeVideoAsset:(PHAsset *)asset completion:(void (^)(NSString *videoPath, NSString *imagePath, AVURLAsset *avasset, NSError *error))completion;

/// 保存图片到本地相册
+ (void)saveImageToAlbum:(id)image completion:(void(^)(NSError *error))completion;

/// 保存视频到本地相册
+ (void)saveVideoToAlbum:(NSString *)videoPath completion:(void(^)(NSError *error))completion;

/// 选择文件
- (void)pickDocumentCompletion:(GCPickDocumentCompletion)completion;

/// 删除沙盒文件
+ (BOOL)deleteFileWithPath:(NSString *)path;

/// 原生分享：NSString、NSURL、UIImage
+ (void)shareObject:(id)object;

/// 导出收益明细
//+ (void)exportIncomeData:(NSArray *)data;

+ (void)exportIncomeData:(NSArray <GCInviteIncomeModel *> *)data num:(int32_t)dayNum;

/// 导出我的邀请收益明细
+ (void)exportInviteData:(NSArray *)data nickname:(NSString *)nickname;


#pragma 获取本地Json数据
+ (id)getJsonDataForPath:(NSString *)path;

@end



@interface QX9_GCDocument_MY7 : UIDocument

@property (nonatomic, strong) NSData *data;

@end
