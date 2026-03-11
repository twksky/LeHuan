//
//  GCAudioPlayRoomInfoSwitchTableViewCell.h
//  GCRoom
//
//  Created by pst on 2022/6/22.
//
//  娱乐房信息 - 有switch的布局
#import <UIKit/UIKit.h>
#import "QX9_GCAudioPlayRoomInfoCellModel_MY7.h"
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAudioPlayRoomInfoSwitchTableViewCell_MY7 : UITableViewCell
// 点击回调
@property (nonatomic, copy) void(^switchChangeHandler)(BOOL isOpen,QX9_GCAudioPlayRoomInfoCellModel_MY7 *cellModel);

/* date */
@property(nonatomic,strong)QX9_GCAudioPlayRoomInfoCellModel_MY7 *model;
@end



NS_ASSUME_NONNULL_END
