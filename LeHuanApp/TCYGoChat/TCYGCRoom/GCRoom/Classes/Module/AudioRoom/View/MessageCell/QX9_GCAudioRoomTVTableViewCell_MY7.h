//
//  GCAudioRoomTVTableViewCell.h
//  GCRoom
//
//  Created by xqh on 2022/6/27.
//

#import <UIKit/UIKit.h>

@class GCMessage,QX9_GCAudioRoomTVTableViewCell_MY7;


@protocol QX9_GCAudioRoomTVTableViewCellDelegate_MY7 <NSObject>

///去围观
- (void)messageCellDidSelectOnLook:(QX9_GCAudioRoomTVTableViewCell_MY7 *)cell;

@end


@interface QX9_GCAudioRoomTVTableViewCell_MY7 : UITableViewCell

@property (nonatomic, weak) id<QX9_GCAudioRoomTVTableViewCellDelegate_MY7> delegate;

/** 消息数据源 */
@property (nonatomic, strong) GCMessage            *data;

/// 绑定数据
- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath;

@end



