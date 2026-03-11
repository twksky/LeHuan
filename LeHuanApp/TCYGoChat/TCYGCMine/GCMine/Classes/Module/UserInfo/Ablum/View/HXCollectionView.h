//
//  HXCollectionView.h
//  CutName
//
//  Created by Guohx on 16/6/30.
//  Copyright © 2016年 howsur. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "QX9_GCAlbumPhotoModel_MY7.h"

static int64_t const HXCollectionViewImageTag = 100000;
/**
 *  自定义带属性的CollectionV
 */
@interface HXCollectionView : UIView


@property (nonatomic,strong) NSMutableArray <QX9_GCAlbumPhotoModel_MY7 *> * selectedPhotos;
@property (nonatomic,assign) BOOL  canMove; // 是否可以移动 Default Can

@property (nonatomic,assign) int numOfItemInRow; ///每行显示个数 未设置默认为4
@property (nonatomic,assign) CGFloat  margin;  //CollectionView margin
@property (nonatomic,assign) CGFloat  itemMargin; //item margin
@property (nonatomic, assign) int maxPicNum; ///<最多传几张图片

@property (nonatomic, weak) UIViewController * showView; ///<顶部选择弹出界面


@property (nonatomic, strong, readonly) UICollectionView * collectionV;


/// 是否显示删除按钮 default NO
@property (nonatomic, assign) BOOL needShowDeleteBtn;
/// 添加按钮显示第一个 default NO
@property (nonatomic, assign) BOOL addBtnShowFirst;
/// 最大图片数，隐藏添加 default YES
@property (nonatomic, assign) BOOL maxPicHiddenAddBtn;

- (id)initWithFrame:(CGRect)frame numOfItemInRow:(int)numOfItemInRow margin:(CGFloat)margin maxPicNum:(int)maxPicNum;
- (void)frameChange:(void(^)(CGRect frame))changeBlock;

/// 打开相册调用
@property (nonatomic, copy) void(^callAlbumBlk)(void);



/// cell交换 当前数据 目标索引 刷新回调
@property (nonatomic, copy) void(^exchangeCellBlk)(QX9_GCAlbumPhotoModel_MY7 * sourceItem, NSIndexPath *desinnationIndexPath, void(^updateUIBlk)(void));

/// 点击查看
@property (nonatomic, copy) void(^itemClickBlk)(QX9_GCAlbumPhotoModel_MY7 * item, NSInteger currIndex ,NSMutableArray <QX9_GCAlbumPhotoModel_MY7 *> * selectedPhotos);



@property (nonatomic, copy) void(^newItemClickBlk)(UIView *indexView,QX9_GCAlbumPhotoModel_MY7 * item, NSInteger currIndex ,NSMutableArray <QX9_GCAlbumPhotoModel_MY7 *> * selectedPhotos);
/// 选择图片
/// @param handle 回调
- (void)pushImagePickerControllerWithHandle:(void(^)(UIImage * img))handle;


/// 添加图片
/// @param photo 图片模型
- (void)addImgItem:(QX9_GCAlbumPhotoModel_MY7 *)photo;


@end
