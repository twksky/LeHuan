//
//  GCChatRoomCell.h
//  AFBrowser
//
//  Created by Yufei on 2022/2/9.
//
// 聊天室cell

#import <UIKit/UIKit.h>
#import "QX9_GCChatSquareModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatRoomCell_MY7 : UITableViewCell

/// 去聊天按钮回调
@property (nonatomic, copy) void(^goChatBlk)(GCChatSquareItem * item);

/// 设置数据
/// @param item 数据
- (void)setCellData:(GCChatSquareItem *)item;


@end

NS_ASSUME_NONNULL_END
