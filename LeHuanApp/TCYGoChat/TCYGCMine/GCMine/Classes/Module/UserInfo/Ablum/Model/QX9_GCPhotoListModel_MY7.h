//
//  GCPhotoListModel.h
//  GCMine
//
//  Created by Yufei on 2022/2/15.
//
// 图片列表模型

#import <Foundation/Foundation.h>
#import "QX9_GCAlbumPhotoModel_MY7.h"
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCPhotoListModel_MY7 : NSObject

//是否还有数据
@property (nonatomic, assign) BOOL hasNext;
//下个请求pos
@property (nonatomic, assign) int64_t nextPos;
/// 总个数
@property (nonatomic, assign) int32_t num;
//照片列表
@property (nonatomic, copy) NSArray<QX9_GCAlbumPhotoModel_MY7 *> *list;

@end

NS_ASSUME_NONNULL_END
