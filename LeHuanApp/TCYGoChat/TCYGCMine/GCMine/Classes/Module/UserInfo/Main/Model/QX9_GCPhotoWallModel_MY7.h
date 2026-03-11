//
//  GCPhotoWallModel.h
//  GCMine
//
//  Created by Yufei on 2022/2/17.
//
// 照片墙 真人照片数据

#import <Foundation/Foundation.h>
#import "QX9_GCAlbumPhotoModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCPhotoWallModel_MY7 : NSObject

@property (nonatomic, strong) NSArray <QX9_GCAlbumPhotoModel_MY7 *> * list;

@end

NS_ASSUME_NONNULL_END
