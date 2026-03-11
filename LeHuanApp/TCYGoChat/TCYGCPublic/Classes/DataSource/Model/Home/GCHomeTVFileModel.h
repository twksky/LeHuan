//
//  GCHomeTVFileModel.h
//  GCPublic
//
//  Created by pst on 2022/6/27.
//
//  电视墙资源文件model
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface GCHomeTVFileModel : NSObject

/* 文件id */
@property(nonatomic,copy)NSString *fileId;
/* 网络文件url (下载服务，已经有通过url：关联下载的文件，可以通过url找本地文件) */
@property(nonatomic,copy)NSString *fileUrl;

@end

@interface GCHomeTVFileItemsModel : NSObject
// 列表
@property (nonatomic, strong) NSMutableArray<GCHomeTVFileModel *> *items;
@end

NS_ASSUME_NONNULL_END
