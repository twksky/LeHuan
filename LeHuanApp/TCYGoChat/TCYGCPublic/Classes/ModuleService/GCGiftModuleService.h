//
//  GCGiftModuleService.h
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//
//  礼物模块组件服务

#import <Foundation/Foundation.h>
#import <MWAssets/MWAssets.h>

#if __has_include(<GCPublic/GCPublic.h>)
#import <GCPublic/GCPublic.h>
#else
#import "GCPublic.h"
#endif

@class GCGiftModel,GCGiftSendReqModel;
@interface GCGiftModuleService : NSObject <MWAssetsProtocol>

/// 获取礼物墙viewcontroller
/// @param userId 用户id
/// @param avatarUrl 用户头像
/// @param nickName 用户昵称
+ (UIViewController *)getGiftWallViewControllerWithUserId:(int64_t)userId avatarUrl:(NSString *)avatarUrl nickName:(NSString *)nickName;

/// 获取礼物商店 (点击发送礼物后，内部不处理，向外回调)
+ (UIViewController *)getGiftStoreViewControllerWithParam:(NSDictionary *)param sendGift:(void(^)(GCGiftModel *model, NSUInteger count))sendGiftBlock;

/// 获取礼物商店（点击发送礼物后，内部完成逻辑）
+ (UIViewController *)getGiftStoreViewControllerWithUserId:(int64_t)userId sendCompletion:(void(^)(GCGiftModel *model, NSUInteger count))sendCompletion;

/// 获取IM礼物视图
/// @param frame frame
/// @param block 当前分页
/// @param selectBlock 选中的礼物
+ (UIView *)getChatGiftViewWithFrame:(CGRect)frame scrollIndex:(void(^)(NSInteger index))block selectGift:(void(^)(GCGiftModel *model))selectBlock;

/// 设置IM礼物视图数据
/// @param view 礼物view
/// @param data data
+ (void)setChatGiftView:(UIView *)view ithData:(NSArray *)data bagType:(GCGiftBagType)bagType;

/// 发礼物、红包
/// @param reciverId 接收者ID，单聊跟会话ID一致、群聊可以为某个用户ID
/// @param conversationId 会话ID
/// @param type 会话类型
/// @param members 群成员（如果是群聊）
/// @param view 父视图
+ (void)showWithReciverId:(int64_t)reciverId conversationId:(int64_t)conversationId conversationType:(GCConversationType)type roomId:(int64_t)roomId familyMembers:(NSArray *_Nullable)members inView:(UIView *)view;
///语聊房送礼弹窗
+ (void)showAudioRoomWithModel:(GCRoomMode)roomModel roomId:(int64_t)roomId reciverId:(int64_t)reciverId conversationId:(int64_t)conversationId conversationType:(GCConversationType)type  micUsers:(NSArray *_Nullable)members inView:(UIView *)view;


+ (void)hideSendGiftView;

+ (UIView *)getComboAnimationViewWithPositionY:(float)y itemMaxCount:(int)count conversationId:(int64_t)conversationId conversationType:(GCConversationType)type;

///连击倒计时
+ (UIView *)showGiftComboViewWithReqModel:(GCGiftSendReqModel *_Nullable)reqModel frame:(CGRect)frame inView:(UIView *_Nullable)view complete:(void (^ _Nullable)(BOOL isSuccess))complete;

@end


