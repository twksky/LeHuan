//
//  GCAudioRoomRankBottomView.h
//  GCRoom
//
//  Created by HuanZheng on 2022/4/6.
//
// 语音房排行榜底部个人信息view

#import <UIKit/UIKit.h>
#import "QX9_GCAudioRoomRankTableViewCellItem_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAudioRoomRankBottomView_MY7 : UIView
//viewModel
@property (nonatomic, strong) QX9_GCAudioRoomRankTableViewCellItem_MY7 *viewModel;

/// 刷新cell
- (void)refreshWtihViewModel:(QX9_GCAudioRoomRankTableViewCellItem_MY7 *)viewModel;

/// 刷新cell
- (void)refreshWithRank:(int32_t)rank coin:(int64_t)coin;
@end

NS_ASSUME_NONNULL_END
