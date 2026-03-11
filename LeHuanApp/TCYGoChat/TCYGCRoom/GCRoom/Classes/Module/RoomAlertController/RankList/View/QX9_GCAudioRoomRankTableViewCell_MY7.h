//
//  GCAudioRoomRankTableViewCell.h
//  Pods
//
//  Created by HuanZheng on 2022/4/6.
//
// 语音室排行榜cell

#import <UIKit/UIKit.h>
#import "QX9_GCAudioRoomRankTableViewCellItem_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAudioRoomRankTableViewCell_MY7 : UITableViewCell
@property (nonatomic, strong) QX9_GCAudioRoomRankTableViewCellItem_MY7 *item;
/// 刷新
- (void)reloadCellWithItem:(QX9_GCAudioRoomRankTableViewCellItem_MY7 *)item;
@end

NS_ASSUME_NONNULL_END
