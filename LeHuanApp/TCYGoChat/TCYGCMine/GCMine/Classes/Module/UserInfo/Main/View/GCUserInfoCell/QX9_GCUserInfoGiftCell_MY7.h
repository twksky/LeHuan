//
//  GCUserInfoGiftCell.h
//  GCMine
//
//  Created by Yufei on 2022/1/18.
//
// 用户详情 礼物cell

#import "QX9_GCUserInfoBaseCell_MY7.h"
#import "QX9_GCUserGiftCellItem_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCUserInfoGiftCell_MY7 : QX9_GCUserInfoBaseCell_MY7


/// 礼物点击回调
@property (nonatomic, copy) void(^itemClickBlk)(QX9_GCUserGiftCellItem_MY7 * item);
/// 设置数据
/// @param giftArr 数据
- (void)setCellData:(NSArray <QX9_GCUserGiftCellItem_MY7 *> *)giftArr title:(NSString *)title;

@end

NS_ASSUME_NONNULL_END
