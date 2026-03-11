//
//  GCFamilyItemCell.h
//  AFBrowser
//
//  Created by Yufei on 2022/2/11.
//
// 家族cell

#import <UIKit/UIKit.h>
#import "QX9_GCChatSquareModel_MY7.h"
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCFamilyItemCell_MY7 : UITableViewCell

/// 去加入按钮回调
@property (nonatomic, copy) void(^goJoinBlk)(GCChatSquareItem * item);

/// 加入家族成功回调
@property (nonatomic, copy) void(^joinFamilySuccess)(void);

/// 设置数据
/// @param item 数据
- (void)setCellData:(GCChatSquareItem *)item;


/// 申请状态更新
/// @param status 申请状态
- (void)setCellApplyStatus:(GCFamilyApplyStatus)status;

@end

NS_ASSUME_NONNULL_END
