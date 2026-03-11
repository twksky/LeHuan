//
//  GCAudioRoomMicLeaveView.h
//  GCRoom
//
//  Created by alfie on 2022/6/23.
//
//  麦上离开遮罩

#import <UIKit/UIKit.h>
#import "QX9_GCRoomMember_MY7.h"
@interface QX9_GCAudioRoomMicLeaveView_MY7 : UIView

/** 离开icon */
@property (nonatomic, strong) UIImageView  *leaveImgView;

/** 离开时长 */
@property (nonatomic, strong) UILabel      *timeLb;

/// 更新离开时间
- (void)updateLeaveTime:(NSString *)time;

/// 展示暂离状态，没有离开时间
- (void)attachLeaveStatus;

@end



