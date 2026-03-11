//
//  GCAudioRoomPaipaiMicCell.h
//  GCRoom
//
//  Created by xqh on 2022/6/20.
//
// 拍拍房-麦位Cell

#import <UIKit/UIKit.h>
#import <GCPublic/GCUserAvatarView.h>

#import "GCAudioRoomViewModel.h"


@interface QX9_GCAudioRoomPaipaiMicCell_MY7 : UICollectionViewCell

/** 麦位编号 */
@property (nonatomic, strong) UILabel            *numLb;

/** 头像 */
@property (nonatomic, strong) GCUserAvatarView *avatarView;

/** 静音icon */
@property (nonatomic, strong) UIImageView        *muteImgView;

/// 绑定数据
- (void)attachData:(GCRoomMicModel *)data atIndexPath:(NSIndexPath *)indexPath;

@end

