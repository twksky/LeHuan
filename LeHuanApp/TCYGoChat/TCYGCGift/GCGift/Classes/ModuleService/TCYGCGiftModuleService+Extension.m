//
//  GCGiftModuleService+Extension.m
//  GCGift
//
//  Created by alfie on 2022/1/12.
//

#import "GCGiftModuleService+Extension.h"
#import <GCGift/QX9_GCGiftIMView_MY7.h>
#import <GCPublic/GCPublic.h>
#import "QX9_GCGiftWallViewController_MY7.h"
#import "QX9_GCGiftStoreViewController_MY7.h"
#import "QX9_GCChatGiftView_MY7.h"
#import "QX9_GCGiftComboAnimationListView_MY7.h"
#import "QX9_GCGiftComboView_MY7.h"

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

@implementation TCYGCGiftModuleService (Extension)

/// 获取礼物墙viewcontroller
/// @param userId 用户id
/// @param avatarUrl 用户头像
/// @param nickName 用户昵称
+ (UIViewController *)getGiftWallViewControllerWithUserId:(int64_t)userId avatarUrl:(NSString *)avatarUrl nickName:(NSString *)nickName {
    QX9_GCGiftWallViewController_MY7 *ctl = [[QX9_GCGiftWallViewController_MY7 alloc] init];
    ctl.userId = userId;
    ctl.avatarUrl = avatarUrl;
    ctl.nickName = nickName;
    return ctl;
}

/// 获取礼物商店 (点击发送礼物后，内部不处理，向外回调)
+ (UIViewController *)getGiftStoreViewControllerWithParam:(NSDictionary *)param sendGift:(void(^)(GCGiftModel *model, NSUInteger count))sendGiftBlock {
    QX9_GCGiftStoreViewController_MY7 *ctl = [[QX9_GCGiftStoreViewController_MY7 alloc] init];
    ctl.didSelectSendGiftHandler = ^(GCGiftModel * _Nonnull model, NSUInteger count) {
        if (sendGiftBlock) {
            sendGiftBlock(model, count);
        }
    };
    return ctl;
}
/// 获取礼物商店（点击发送礼物后，内部完成逻辑）
+ (UIViewController *)getGiftStoreViewControllerWithUserId:(int64_t)userId sendCompletion:(void(^)(GCGiftModel *model, NSUInteger count))sendCompletion {
    QX9_GCGiftStoreViewController_MY7 *ctl = [[QX9_GCGiftStoreViewController_MY7 alloc] init];
    ctl.enableSendGift = YES;
    ctl.didSendGiftHandler = sendCompletion;
    ctl.userId = userId;
    return ctl;
}

+ (UIView *)getChatGiftViewWithFrame:(CGRect)frame scrollIndex:(void(^)(NSInteger index))block selectGift:(void(^)(GCGiftModel *model))selectBlock {
    QX9_GCGiftIMView_MY7 *view = [[QX9_GCGiftIMView_MY7 alloc] initWithFrame:frame];
    view.didSrollIndexIMGiftHandler = ^(NSInteger index) {
        if (block) {
            block(index);
        }
    };
    view.didSelectIMGiftHandler = ^(GCGiftModel * _Nonnull model) {
        if(selectBlock) {
            selectBlock(model);
        }
    };
    return view;
}

+ (void)setChatGiftView:(UIView *)view ithData:(NSArray *)data bagType:(GCGiftBagType)bagType {
    QX9_GCGiftIMView_MY7 *v = (QX9_GCGiftIMView_MY7 *)view;
    [v setDataSource:data andBageType:bagType];
}



/// 发礼物、红包
+ (void)showWithReciverId:(int64_t)reciverId conversationId:(int64_t)conversationId conversationType:(GCConversationType)type roomId:(int64_t)roomId familyMembers:(NSArray *_Nullable)members inView:(UIView *)view {
    [QX9_GCChatGiftView_MY7 showWithReciverId:reciverId conversationId:conversationId conversationType:type roomId:roomId familyMembers:members inView:view];
}

///语聊房发礼物
+ (void)showAudioRoomWithModel:(GCRoomMode)roomModel roomId:(int64_t)roomId reciverId:(int64_t)reciverId conversationId:(int64_t)conversationId conversationType:(GCConversationType)type  micUsers:(NSArray *_Nullable)members inView:(UIView *)view {
    [QX9_GCChatGiftView_MY7 showAudioRoomWithModel:roomModel roomId:roomId reciverId:reciverId conversationId:conversationId conversationType:type micUsers:members inView:view];
}

+ (void)hideSendGiftView {
    [NSNotificationCenter.defaultCenter postNotificationName:@"GCNotification_hideSendGiftView" object:nil];
}

///连击横幅动画
+ (UIView *)getComboAnimationViewWithPositionY:(float)y itemMaxCount:(int)count conversationId:(int64_t)conversationId conversationType:(GCConversationType)type {
    return [[QX9_GCGiftComboAnimationListView_MY7 alloc] initWithPositionY:y itemMaxCount:count conversationId:conversationId conversationType:type];

}

///连击倒计时
+ (UIView *)showGiftComboViewWithReqModel:(GCGiftSendReqModel *)reqModel frame:(CGRect)frame inView:(UIView *)view complete:(void (^)(BOOL))complete {
    return [QX9_GCGiftComboView_MY7 showGiftComboViewWithReqModel:reqModel type:GCGiftComboViewType_Chat frame:frame inView:view complete:complete];
}


@end

#pragma clang diagnostic pop
