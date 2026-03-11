//
//  GCBaseMessageTableViewCell.h
//  GCIM
//
//  Created by alfie on 2022/1/18.
//
//  非系统消息（用户发送消息）的Cell的基类

#import "GCMessageTableViewCell.h"
#import <GCPublic/GCUserAvatarView.h>

@interface QX9_GCBaseMessageTableViewCell_MY7 : GCMessageTableViewCell

/** 用户头像 */
@property (nonatomic, strong) GCUserAvatarView     *avaterView;

@property (nonatomic, strong) UILabel *nickNameLab;


/** 消息内容容器（聊天气泡） */
@property (strong, nonatomic) UIImageView          *boxView;

/** 聊天气泡四个角的装扮小图片 */
@property (nonatomic, strong) UIImageView          *bubbleIconView;

@property (nonatomic, strong) UITapGestureRecognizer *boxTap;

//显示呼吸效果
- (void)showBreathe;

@end



