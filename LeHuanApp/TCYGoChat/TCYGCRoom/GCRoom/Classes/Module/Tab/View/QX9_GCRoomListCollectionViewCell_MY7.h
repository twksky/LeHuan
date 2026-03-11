//
//  GCRoomListCollectionViewCell.h
//  GCRoom
//
//  Created by HuanZheng on 2022/6/20.
//
// 语音娱乐房列表cell

#import <UIKit/UIKit.h>
#import "QX9_GCRoomListCollectionViewCellItem_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCRoomListCollectionViewCell_MY7 : UICollectionViewCell
//cell item
@property (nonatomic, strong) QX9_GCRoomListCollectionViewCellItem_MY7 *item;

/// 刷新cell数据
- (void)reloadCellWithItem:(QX9_GCRoomListCollectionViewCellItem_MY7 *)item;

@end

NS_ASSUME_NONNULL_END
