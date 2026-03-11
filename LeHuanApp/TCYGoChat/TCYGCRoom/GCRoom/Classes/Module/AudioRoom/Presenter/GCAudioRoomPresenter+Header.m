//
//  GCAudioRoomPresenter+Header.m
//  GCRoom
//
//  Created by alfie on 2022/3/31.
//

#import "GCAudioRoomPresenter+Header.h"
#import "QX9_GCAudioRoomRankListViewController_MY7.h"
#import <MWUIKit/MWTransitionAnimator.h>
#import "GCAudioRoomPresenter+Setting.h"
#import <YYCategories/YYCategoriesMacro.h>
#import "GCAudioRoomPresenter+Float.h"
#import "GCAudioRoomPresenter+Room.h"
#import <YYCategories/YYCategoriesMacro.h>
#import "TCYGCApi+Room.h"
#import "TCYGCGiftModel.h"
#import "GCAudioRoomPresenter+User.h"

@implementation GCAudioRoomPresenter (Header)

/// 获取榜单前三数据
- (void)getTopThreeRank {
    @weakify(self);
    [[[[self.api makeDataClass:GCRoomTopThreeRankModel.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        GCRoomTopThreeRankModel *rankModel = (GCRoomTopThreeRankModel *)response.data;
        self.roomVm.room.rankInfos = rankModel;
        [self.headerView attachData:self.roomVm];
    }] makeFailureHandler:^(MWResponseModel *response) {
        
    }] getTopThree:self.roomVm.roomId mode:self.roomVm.mode];
}

/// 自己赠送礼物后，校验是否触发前三送礼榜单变化
- (void)checkTopThreeChange:(NSNotification *)noti {
    NSDictionary *userInfo = noti.userInfo;
    NSNumber *conversationType = userInfo[@"conversationType"];
    NSNumber *roomId = userInfo[@"roomId"];
    if (conversationType.integerValue != GCConversationTypeAudioRoom &&
        conversationType.integerValue != GCConversationTypePlayAudioRoom) {
        return;
    }
    if (roomId.longLongValue != self.roomVm.roomId) {
        return;
    }
    NSNumber *sendCount = userInfo[@"giftCount"];
    GCGiftModel *model = noti.object;
    int64_t sendCoin = model.coin * sendCount.integerValue;
    self.roomVm.room.rankInfos.myCoin += sendCoin;
    BOOL changed = NO;
    __block GCAudioRoomRankItem *myRankItem = nil;
    __block GCAudioRoomRankItem *previousRankItem = nil;
    [self.roomVm.room.rankInfos.topThree enumerateObjectsUsingBlock:^(GCAudioRoomRankItem * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.userId == MWCache.user.userId) {
            myRankItem = obj;
            *stop = YES;
        } else {
            previousRankItem = obj;
        }
    }];
    GCLog(@"myCoin = %lld, compareCoin = %lld, srcCoin = %lld", self.roomVm.room.rankInfos.myCoin, previousRankItem.coin, myRankItem.coin);
    if (myRankItem) {
        if (myRankItem.rank != 1 && self.roomVm.room.rankInfos.myCoin > previousRankItem.coin) {
            changed = YES;
        }
    } else {
        if (self.roomVm.room.rankInfos.topThree.count < 3) {
            changed = YES;
        } else {
            GCAudioRoomRankItem *last = self.roomVm.room.rankInfos.topThree.lastObject;
            if (last.coin < self.roomVm.room.rankInfos.myCoin) {
                changed = YES;
            }
        }
    }
    if (!changed) {
        return;
    }
    [self.api updateTopThree:self.roomVm.roomId mode:self.roomVm.mode];
}


#pragma mark - GCAudioRoomHeaderViewDelegate
/// 点击公告
- (void)announcementActionOnHeaderView:(QX9_GCAudioRoomHeaderView_MY7 *)headerView {
    QX9_GCAudioRoomAnnouncementView_MY7 *view = [[QX9_GCAudioRoomAnnouncementView_MY7 alloc] showRoomAnnouncementViewWithRoomVM:self.roomVm];
}

/// 点击收起按钮
- (void)backActionOnHeaderView:(QX9_GCAudioRoomHeaderView_MY7 *)headerView {
    [self.viewController.navigationController popViewControllerAnimated:YES];
}

/// 点击在线人数
- (void)onlineNumActionOnHeaderView:(QX9_GCAudioRoomHeaderView_MY7 *)headerView {
    QX9_GCAudioRoomRankListViewController_MY7 *rankVc = QX9_GCAudioRoomRankListViewController_MY7.new;
    rankVc.selectedIndex = GCAudioRoomRankTypeOnline;
    rankVc.roomId = self.roomVm.roomId;
    rankVc.roomMode = self.roomVm.room.mode;
    __weak typeof(self) weakSelf = self;
    rankVc.didSelectHandler = ^(int64_t userId) {
        [weakSelf showUserInfoView:userId];
    };
    MWAlerterMaker *maker = [MWAlerterMaker alertChildVc:rankVc cornerRadius:24 height:Screen_W * 386 / 375.0 toParentVc:self.viewController];
    maker.alerterCategory = GCAlerterCategoryAudioRoom;
    [MWAlerter alertMaker:maker];
}

/// 点击榜单
- (void)rankListActionOnHeaderView:(QX9_GCAudioRoomHeaderView_MY7 *)headerView {
    QX9_GCAudioRoomRankListViewController_MY7 *rankVc = QX9_GCAudioRoomRankListViewController_MY7.new;
    rankVc.selectedIndex = GCAudioRoomRankTypeSend;
    rankVc.roomId = self.roomVm.roomId;
    rankVc.roomMode = self.roomVm.mode;
    __weak typeof(self) weakSelf = self;
    rankVc.didSelectHandler = ^(int64_t userId) {
        [weakSelf showUserInfoView:userId];
    };
    MWAlerterMaker *maker = [MWAlerterMaker alertChildVc:rankVc cornerRadius:24 height:Screen_W * 386 / 375.0 toParentVc:self.viewController];
    maker.alerterCategory = GCAlerterCategoryAudioRoom;
    [MWAlerter alertMaker:maker];
}


@end
