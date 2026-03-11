//
//  GCChatRoomDetaillViewController.h
//  AFBrowser
//
//  Created by Yufei on 2022/2/10.
//
// 聊天室/家族 详情

#import "GCBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatRoomDetaillViewController_MY7 : GCBaseViewController

- (id)init __attribute__((unavailable("init not available, call initWithRoomInfo instead")));
- (id)new __attribute__((unavailable("new not available, call initWithRoomInfo instead")));

/// 初始化
/// @param roomId 聊天室id
- (instancetype)initWithChatRoomId:(int64_t)roomId;

@end

NS_ASSUME_NONNULL_END
