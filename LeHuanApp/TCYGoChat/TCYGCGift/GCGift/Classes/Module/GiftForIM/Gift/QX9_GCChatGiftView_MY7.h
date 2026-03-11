//
//  GCChatGiftView.h
//  GCIM
//
//  Created by xqh on 2022/1/28.
//
// 礼物面板 。 聊天界面、 礼物、发红包页面


#import <UIKit/UIKit.h>
#import <GCPublic/GCDefines_Enum.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatGiftView_MY7 : UIView

/// 发礼物、红包
/// @param reciverId 接收者ID，单聊跟会话ID一致、群聊可以为某个用户ID
/// @param conversationId 会话ID
/// @param type 会话类型
/// @param roomId 语聊房id
/// @param members 群成员（如果是群聊）
/// @param view 父视图
+ (void)showWithReciverId:(int64_t)reciverId conversationId:(int64_t)conversationId conversationType:(GCConversationType)type roomId:(int64_t)roomId familyMembers:(NSArray *_Nullable)members inView:(UIView *)view;

+ (void)showAudioRoomWithModel:(GCRoomMode)roomModel roomId:(int64_t)roomId reciverId:(int64_t)reciverId conversationId:(int64_t)conversationId conversationType:(GCConversationType)type  micUsers:(NSArray *_Nullable)members inView:(UIView *)view;




@end


NS_ASSUME_NONNULL_END
