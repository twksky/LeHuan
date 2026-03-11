//
//  GCRoomMatchMakingMicCollectionViewCell.h
//  GCRoom
//
//  Created by alfie on 2022/6/23.
//
//  相亲房 - 麦上Cell，一个Cell由两个用户组成

#import <UIKit/UIKit.h>
#import "QX9_GCRoomMicUserView_MY7.h"

@class GCRoomMicModel, QX9_GCRoomMatchMakingMicCollectionViewCell_MY7;

@protocol QX9_GCRoomMatchMakingMicCollectionViewCellDelegate_MY7 <NSObject>

/// 点击麦位用户
- (void)cell:(QX9_GCRoomMatchMakingMicCollectionViewCell_MY7 *)cell didSelectedItemOnMic:(GCRoomMicModel *)mic;

/// 点击选择按钮
- (void)cell:(QX9_GCRoomMatchMakingMicCollectionViewCell_MY7 *)cell didSelectedMatchBtnToMic:(GCRoomMicModel *)mic;

@end


@interface QX9_GCRoomMatchMakingMicCollectionViewCell_MY7 : UICollectionViewCell

/** 代理 */
@property (nonatomic, weak) id <QX9_GCRoomMatchMakingMicCollectionViewCellDelegate_MY7> delegate;

/** 左麦位用户 */
@property (nonatomic, strong) QX9_GCRoomMicUserView_MY7   *leftMicView;

/** 右麦位用户 */
@property (nonatomic, strong) QX9_GCRoomMicUserView_MY7   *rightMicView;

/// 绑定数据
- (void)attachVm:(GCAudioRoomViewModel *)vm leftMicData:(GCRoomMicModel *)leftMic rightMicData:(GCRoomMicModel *)rightMic atIndexPath:(NSIndexPath *)indexPath;

/// 绑定心动约会环节数据
- (void)attachVm:(GCAudioRoomViewModel *)vm micData:(QX9_GCMatchMakingMicModel_MY7 *)micData atIndexPath:(NSIndexPath *)indexPath;

@end
