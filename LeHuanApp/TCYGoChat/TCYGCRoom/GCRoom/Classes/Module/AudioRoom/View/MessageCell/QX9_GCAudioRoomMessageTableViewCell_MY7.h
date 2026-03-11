//
//  GCAudioRoomMessageTableViewCell.h
//  GCRoom
//
//  Created by alfie on 2022/3/29.
//
//  房间消息Cell基类

#import <UIKit/UIKit.h>
#import <GCPublic/GCMessage.h>

@class QX9_GCAudioRoomMessageTableViewCell_MY7;

@protocol QX9_GCAudioRoomMessageTableViewCellDelegate_MY7 <NSObject>

/// cell 点击消息气泡
- (void)didSelectedBubbleViewOnMessageCell:(QX9_GCAudioRoomMessageTableViewCell_MY7 *)cell;

/// cell 点击富文本
- (void)messageCell:(QX9_GCAudioRoomMessageTableViewCell_MY7 *)cell attributeActionWithType:(GCRoomMessageAttributeType)type;

- (void)messageCell:(QX9_GCAudioRoomMessageTableViewCell_MY7 *)cell showUserInfo:(int64_t)userId;

@end


@interface QX9_GCAudioRoomMessageTableViewCell_MY7 : UITableViewCell

/** 代理 */
@property (nonatomic, weak) id <QX9_GCAudioRoomMessageTableViewCellDelegate_MY7> delegate;

/** 消息数据源 */
@property (nonatomic, strong) GCMessage            *data;

/// 绑定数据
- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath;

@end



