//
//  GCAudioRoomMicCollectionViewCell.h
//  GCRoom
//
//  Created by alfie on 2022/4/1.
//
//  语音房-麦位Cell

#import <UIKit/UIKit.h>
#import <GCPublic/GCUserAvatarView.h>
#import "GCAudioRoomViewModel.h"
#import "QX9_GCAudioRoomMicLeaveView_MY7.h"


@class QX9_GCAudioRoomMicLeaveView_MY7;

@interface QX9_GCAudioRoomMicCollectionViewCell_MY7 : UICollectionViewCell

/** 麦位背景、锁Icon */
@property (nonatomic, strong) UIImageView        *lockImgView;

/** 麦位编号 */
@property (nonatomic, strong) UILabel            *numLb;

/** 头像 */
@property (nonatomic, strong) GCUserAvatarView   *avatarView;

/** 静音icon */
@property (nonatomic, strong) UIImageView        *muteImgView;

/** 昵称 */
@property (nonatomic, strong) UILabel            *nicknameLb;

/** 热度 */
@property (nonatomic, strong) UILabel            *hotLb;

/** 离开遮罩 */
@property (nonatomic, strong) QX9_GCAudioRoomMicLeaveView_MY7  *leaveView;

/// 绑定数据
- (void)attachData:(GCRoomMicModel *)data atIndexPath:(NSIndexPath *)indexPath;

@end
