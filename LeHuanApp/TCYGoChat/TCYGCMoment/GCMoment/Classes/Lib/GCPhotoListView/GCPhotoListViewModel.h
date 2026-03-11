//
//  GCPhotoListViewModel.h
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/21.
//
// 动态-图片列表viewModel

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface TCYGCPhotoListCellItem : NSObject
//网络图片地址
@property (nonatomic, copy) NSString *imageUrl;
//本地图片
@property (nonatomic, strong) UIImage *localImage;
//相册对应asset
@property (nonatomic, strong) id asset;
//是否处于编辑状态
@property (nonatomic, assign) BOOL isEditing;
//是否为添加入口
@property (nonatomic, assign) BOOL isAddType;
//每张图片圆角
@property (nonatomic, assign) CGFloat cornerRadius;
//删除点击回调
@property (nonatomic, copy) void(^deleteClickHandler)(GCPhotoListCellItem *item);
//点击回调
@property (nonatomic, copy) void(^didClickHandler)(GCPhotoListCellItem *item);


@end

@interface GCPhotoListLayoutConfiguration : NSObject
//每张图片显示大小
@property (nonatomic, assign) CGSize itemSize;
//图片横向间距
@property (nonatomic, assign) CGFloat hSpacing;
//图片纵向间距
@property (nonatomic, assign) CGFloat vSpacing;

/// 动态图片类别布局默认配置
+ (instancetype)momentConfiguration;

/// 动态发布图片类别布局默认配置
+ (instancetype)momentPublishConfiguration;

@end

@interface GCPhotoListViewModel : NSObject
//图片item列表
@property (nonatomic, strong) NSMutableArray<GCPhotoListCellItem *> *items;
//是否开启编辑状态
@property (nonatomic, assign) BOOL enableEdit;
//点击回调
@property (nonatomic, copy) void(^didSelectHandler)(GCPhotoListCellItem *item, NSUInteger index);


/// 添加新增图片入口（请确保已经items已经赋值完成后再调用）
- (GCPhotoListCellItem *)addNewImageEntranceItem;

@end

NS_ASSUME_NONNULL_END
