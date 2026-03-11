//
//  GCOfflineService.h
//  GCPublic
//
//  Created by alfie on 2022/2/8.
//
//  拉取离线服务

#import <Foundation/Foundation.h>
#import "GCConversation.h"

@interface GCOfflineService : NSObject

/*!
 * @brief 拉取离线会话
 *
 * @discussion
 * 每次Socket认证成功后开始拉取
 * 拉取完成后使用通知获取会话列表结果：GCNotification_FinishedFetchOfflineConversations
 * 拉取完成后会自动开始拉取每个离线会话的离线消息
 */
- (void)fetchOfflineConversations;

/*!
 * @brief 拉取指定会话的离线消息
 *
 * @param conversation 会话实例
 * @discussion
 * Service已经有自动拉取的功能
 * 但在进入聊天页面时，仍需主动调用一次来【优先拉取】当前会话的离线消息
 * 使用通知获取拉取结果：GCNotification_FinishedFetchOfflineConversationMsgs
 */
- (void)fetchConversationOfflineMsgs:(GCConversation *)conversation;



#pragma mark - 从服务端获取通话时间

- (void)fetchRtcCalltime;

@end



