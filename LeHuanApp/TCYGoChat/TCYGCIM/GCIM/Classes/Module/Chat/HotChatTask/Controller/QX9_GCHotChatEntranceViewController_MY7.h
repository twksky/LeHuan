//
//  GCHotChatEntranceViewController.h
//  Pods
//
//  Created by pst on 2022/4/13.
//
// 热聊使用能量进行守护、音视频聊天控制器

#import "GCBaseViewController.h"
#import "TCYGCConversation.h"
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHotChatEntranceViewController_MY7 : GCBaseViewController
/** 会话*/
@property (nonatomic, strong) GCConversation *conversation;

//点击音视频回调（关闭弹窗）
@property (nonatomic, copy) void(^clickCallAndVideoClosePageActionHandler)(void);
@end

NS_ASSUME_NONNULL_END
