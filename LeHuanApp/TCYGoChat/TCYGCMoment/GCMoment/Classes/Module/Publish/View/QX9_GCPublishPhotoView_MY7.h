//
//  GCPublishPhotoView.h
//  GCMoment
//
//  Created by Yufei on 2022/2/16.
//
// 发布相册选择view

#import <UIKit/UIKit.h>
#import "TCYGCPhotoListViewModel.h"

@class PHAsset;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCPublishPhotoView_MY7 : UIView


@property (nonatomic,strong) NSMutableArray <GCPhotoListCellItem *> * selectedPhotos;
@property (nonatomic,assign) BOOL  canMove; // 是否可以移动 Default Can

@property (nonatomic,assign) int numOfItemInRow; ///每行显示个数 未设置默认为4
@property (nonatomic,assign) CGFloat  margin;  //CollectionView margin
@property (nonatomic,assign) CGFloat  itemMargin; //item margin
@property (nonatomic, assign) int maxPicNum; ///<最多传几张图片

@property (nonatomic, weak) UIViewController * showView; ///<顶部选择弹出界面


@property (nonatomic, strong, readonly) UICollectionView * collectionV;


/// 是否显示删除按钮 default NO
@property (nonatomic, assign) BOOL needShowDeleteBtn;
/// 最大图片数，隐藏添加 default YES
@property (nonatomic, assign) BOOL maxPicHiddenAddBtn;
/// 视频选择回调
@property (nonatomic, copy) void(^didPickVideoHandler)(UIImage *cover, PHAsset *videoAsset);
/// 选中图片改变回调
@property (nonatomic, copy) void(^selectPhotosChangeHandler)(NSInteger count);



- (id)initWithFrame:(CGRect)frame numOfItemInRow:(int)numOfItemInRow margin:(CGFloat)margin maxPicNum:(int)maxPicNum;
- (void)frameChange:(void(^)(CGRect frame))changeBlock;

/// 点击查看
@property (nonatomic, copy) void(^itemClickBlk)(GCPhotoListCellItem * item, NSInteger currIndex ,NSMutableArray <GCPhotoListCellItem *> * selectedPhotos);

/// 加载数据
/// @param selectedPhotos 数据
- (void)reloadWithDataArr:(NSMutableArray <GCPhotoListCellItem *> *)selectedPhotos;

/// 重新刷新
- (void)reloadData;

/// 获取图片显示的view
- (UIView *)getImageViewWithIndex:(NSInteger)index;


@end
NS_ASSUME_NONNULL_END
