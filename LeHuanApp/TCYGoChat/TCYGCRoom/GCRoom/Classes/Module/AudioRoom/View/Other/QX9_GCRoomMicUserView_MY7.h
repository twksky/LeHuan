//
//  GCRoomMicUserView.h
//  GCRoom
//
//  Created by alfie on 2022/6/27.
//

#import <UIKit/UIKit.h>
#import <UIKit/UIKit.h>
#import <GCPublic/GCUserAvatarView.h>
#import "GCAudioRoomViewModel.h"
#import "QX9_GCAudioRoomMicLeaveView_MY7.h"

@class QX9_GCAudioRoomMicLeaveView_MY7, QX9_GCRoomMicUserView_MY7;

@protocol QX9_GCRoomMicUserViewDelegate_MY7 <NSObject>

/// 点击麦位
- (void)micUserView:(QX9_GCRoomMicUserView_MY7 *)micUserView didSelectedMic:(GCRoomMicModel *)mic;

/// 点击选择按钮
- (void)micUserView:(QX9_GCRoomMicUserView_MY7 *)micUserView didSelectedMatchBtnToMic:(GCRoomMicModel *)mic;

@end
    
@interface QX9_GCRoomMicUserView_MY7 : UIView

/** 代理 */
@property (nonatomic, weak) id <QX9_GCRoomMicUserViewDelegate_MY7> delegate;

/** 麦位背景 */
@property (nonatomic, strong) UIImageView        *backgroundImgView;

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

/** 心动选择按钮 */
@property (nonatomic, strong) UIButton           *selectBtn;

/** 离开遮罩 */
@property (nonatomic, strong) QX9_GCAudioRoomMicLeaveView_MY7  *leaveView;

/** index */
@property (nonatomic, assign) int64_t              index;

/// 绑定数据
- (void)attachVm:(GCAudioRoomViewModel *)vm micData:(GCRoomMicModel *)micData atIndex:(int64_t)index;

@end



