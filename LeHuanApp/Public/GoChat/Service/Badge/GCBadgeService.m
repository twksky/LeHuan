//
//  GCBadgeService.m
//  GCPublic
//
//  Created by apple on 2022/3/9.
//

#import "GCBadgeService.h"
#import "GCConversation.h"
#import "GCDatabase.h"
#import "GCUnreadService.h"
#import "MWCache+AppGroup.h"
#import "GCDataSource.h"

@implementation GCBadgeService

#pragma mark - 将一个会话的角标清空
+ (void)clearBadgeForConversation:(GCConversation *)conversation completion:(MWResponseBlock)completion {
    int64_t badge = conversation.unreadMessagesCount;
    LHLog(@"---badge min  : %lld  --- clearBadgeForConversation",badge);
    [GCDatabase setHeartBeatMessageIsBrowserForConversation:conversation];
    if (badge <= 0) return;
    [GCDatabase clearBadgeForConversation:conversation completion:^(MWResponseModel *response) {
        if (response.isSuccess) {
            LHLog(@"---badge min : %lld",badge);
            [GCBadgeService minusBadge:badge];
        }
        if (completion) completion(response);
    }];
}


#pragma mark - 角标添加
+ (void)addBadge:(int64_t)badge {
    if (badge <= 0) return;
    dispatch_main_async_safe(^{
        int64_t appBadge = MWCache.appBadge;
        appBadge += badge;
        [GCBadgeService updateBadge:appBadge];
    });
}


#pragma mark - 角标减少
+ (void)minusBadge:(int64_t)badge {
    if (badge <= 0) return;
    dispatch_main_async_safe(^{
        int64_t appBadge = MWCache.appBadge;
        appBadge -= badge;
        if (appBadge < 0) appBadge = 0;
        [GCBadgeService updateBadge:appBadge];
    });

}


#pragma mark - 更新角标
+ (void)updateBadge:(int64_t)badge {
    MWCache.appBadge = badge;
    LHLog(@"update app badge = %lld  thread:%@",badge,[NSThread currentThread]);
    dispatch_main_async_safe(^{
        [UIApplication.sharedApplication setApplicationIconBadgeNumber:0];
        [GCUnreadService.shareInstance updateWithBusinessType:GCUnreadBusinessTypeIMChat badgeType:GCBadgeTypeNumber num:badge];
    });
}

/// 从本地更新角标
+ (void)updateBadgeFromLocal {
    [GCDatabase getAllConversations:^(MWResponseModel *response) {
        if (response.isSuccess) {
            int64_t appBadge = [GCDatabase getUnReadMessageCountForAllConversations];

            [self updateBadge:appBadge];
        }
    }];
}


@end
