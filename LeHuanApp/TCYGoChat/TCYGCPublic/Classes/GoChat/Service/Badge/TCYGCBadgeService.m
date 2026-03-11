//
//  GCBadgeService.m
//  GCPublic
//
//  Created by alfie on 2022/3/9.
//

#import "TCYGCBadgeService.h"
#import "GCConversation.h"
#import "GCDatabase.h"
#import "GCUnreadService.h"
#import "MWCache+AppGroup.h"
#import <GCPublic/GCDataSource.h>

@implementation TCYGCBadgeService

#pragma mark - 将一个会话的角标清空
+ (void)clearBadgeForConversation:(GCConversation *)conversation completion:(MWResponseBlock)completion {
    int64_t badge = conversation.unreadMessagesCount;
    GCLog(@"---badge min  : %lld  --- clearBadgeForConversation",badge);
    [GCDatabase setHeartBeatMessageIsBrowserForConversation:conversation];
    if (badge <= 0) return;
    [GCDatabase clearBadgeForConversation:conversation completion:^(MWResponseModel *response) {
        if (response.isSuccess) {
            GCLog(@"---badge min : %lld",badge);
            [GCBadgeService minusBadge:badge];
        }
        if (completion) completion(response);
    }];
}


#pragma mark - 角标添加
+ (void)addBadge:(int64_t)badge {
    if (badge <= 0) return;
    MWSafePerformOnMainThead(^{
        int64_t appBadge = MWCache.appBadge;
        appBadge += badge;
        [GCBadgeService updateBadge:appBadge];
    });
}


#pragma mark - 角标减少
+ (void)minusBadge:(int64_t)badge {
    if (badge <= 0) return;
    MWSafePerformOnMainThead(^{
        int64_t appBadge = MWCache.appBadge;
        appBadge -= badge;
        if (appBadge < 0) appBadge = 0;
        [GCBadgeService updateBadge:appBadge];
    });

}


#pragma mark - 更新角标
+ (void)updateBadge:(int64_t)badge {
    MWCache.appBadge = badge;
    GCLog(@"update app badge = %lld  thread:%@",badge,[NSThread currentThread]);
    MWSafePerformOnMainThead(^{
        [UIApplication.sharedApplication setApplicationIconBadgeNumber:badge];
        [GCUnreadService.shareInstance updateWithBusinessType:GCUnreadBusinessTypeIMChat badgeType:GCBadgeTypeNumber num:badge];
        [GCUnreadService.shareInstance updateWithBusinessType:GCUnreadBusinessTypeIMSquare badgeType:GCBadgeTypeNone num:0];
    });
}

/// 从本地更新角标
+ (void)updateBadgeFromLocal {
    [GCDatabase getAllConversations:^(MWResponseModel *response) {
        if (response.isSuccess) {
            int64_t appBadge = [GCDatabase getUnReadMessageCountForAllConversations];
            GCFamilyModel *family = MWCache.user.family;
            if (family.notDisturb) {
                // 如果家族开启免打扰，计算不活跃的角标数
                GCConversation *conversation = [GCDatabase getConversationWithId:family.familyId type:(GCConversationTypeGroupChat) createIfNotExit:NO];
                int64_t inactiveBadge = conversation.unreadMessagesCount;
                appBadge -= inactiveBadge;
            }
            [self updateBadge:appBadge];
        }
    }];
}


@end
