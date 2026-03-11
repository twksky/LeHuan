//
//  QX9_GCUploadVideoShowCell_MY7.h
//  AFBrowser
//
//  Created by Apple on 2023/5/29.
//

#import <UIKit/UIKit.h>
#import "QX9_GCReqPublishVideoModelModel_MY7.h"
@class PHAsset;

NS_ASSUME_NONNULL_BEGIN


typedef NS_ENUM(NSUInteger, GCUploadVideoShowCellType) {
    GCUploadVideoShowCellType_Video,///<上传视频
    GCUploadVideoShowCellType_Image,///< 上传图片
};


@interface QX9_GCUploadVideoShowCell_MY7 : UITableViewCell

@property (nonatomic, copy) void(^didPickVideoHandler)(UIImage *cover, PHAsset *videoAsset);

@property (nonatomic, copy) void(^didPickPhotoHandler)(UIImage *image);

- (void)reloadCell:(GCUploadVideoShowCellType)type withModel:(QX9_GCReqPublishVideoModelModel_MY7*)model;


+ (CGFloat)height;
@end

NS_ASSUME_NONNULL_END
