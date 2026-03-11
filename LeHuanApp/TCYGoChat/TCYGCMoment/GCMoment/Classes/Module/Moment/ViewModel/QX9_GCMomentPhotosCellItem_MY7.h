//
//  GCMomentPhotosCellItem.h
//  GCMoment
//
//  Created by HuanZheng on 2022/1/19.
//
//动态-图片类型cellItem

#import "TCYGCMomentBaseCellItem.h"
#import "GCMomentCellBrowserProtocol.h"

@class GCPhotoListViewModel;
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentPhotoModel_MY7 : NSObject
//源图片地址
@property (nonatomic, copy) NSString *url;
//压缩图片地址
@property (nonatomic, copy) NSString *thumbUrl;
//宽
@property (nonatomic, assign) CGFloat width;
//高
@property (nonatomic, assign) CGFloat height;
@end

@interface QX9_GCMomentPhotosCellItem_MY7 : GCMomentBaseCellItem<GCMomentCellBrowserProtocol>
//图片列表
@property (nonatomic, copy) NSArray<QX9_GCMomentPhotoModel_MY7 *> *photoList;
//是否为单张模式
@property (nonatomic, assign, readonly) BOOL isSinglePhoto;
//图片列表对应的viewModel
@property (nonatomic, strong) GCPhotoListViewModel *photoListViewModel;
@property (nonatomic, copy) void(^photoClickHandler)(QX9_GCMomentPhotosCellItem_MY7 *cItem, NSUInteger index);


/// 返回图片显示区域大小
- (CGSize)photoContentSize;

@end

NS_ASSUME_NONNULL_END
