//
//  GCAudioRoomPresenter+Auction.m
//  GCRoom
//
//  Created by alfie on 2022/6/21.
//

#import "GCAudioRoomPresenter+Auction.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import <AudioToolbox/AudioToolbox.h>
#import <IQKeyboardManager/IQKeyboardManager.h>

#import "QX9_GCAuctionSettingViewController_MY7.h"
#import "QX9_GCAuctionSettingModel_MY7.h"

#import "GCAudioRoomPresenter+Mic.h"
#import "GCAudioRoomPresenter+User.h"
#import "GCAudioRoomPresenter+Message.h"

@implementation GCAudioRoomPresenter (Auction)

///MARK: 出价
/// 出价
/// @param auctionView GCAudioRoomPaipaiView
/// @param bidNum 出价数
- (void)auctionView:(QX9_GCAudioRoomPaipaiView_MY7 *)auctionView didSelectBidNum:(NSInteger)bidNum {
    AudioServicesPlaySystemSound(1520);

    if (MWCache.user.isBanned) {
        MWToast.showMsg(GCKey_BannedTip);
        return;
    }

    
    [[[self.api makeFailureHandler:^(MWResponseModel *response) {
        if (response.code == GCResponseCodeFailedLackCoin ||
            response.code == GCResponseCodeFailedLackCoinTotal) {
            [MWAlerter alertBalanceNotEnoughWithFrontPage:@"拍拍房出价" isFake:response.code == GCResponseCodeFailedLackCoinTotal];
        } else {
            MWToast.showMsg(response.msg);
        }
    }] makeSuccessHandler:^(MWResponseModel *response) {
        
    }] auctionBidWithRoomId:self.roomVm.roomId giftId:self.roomVm.auction.reserve.giftId num:(int32_t)bidNum];
}

///MARK: 设置底价
- (void)auctionViewDidSelectSetBasePrice:(QX9_GCAudioRoomPaipaiView_MY7 *)auctionView {
    QX9_GCAuctionSettingViewController_MY7 *ctl = QX9_GCAuctionSettingViewController_MY7.new;
    ctl.roomId = self.roomVm.roomId;
    MWAlerterMaker *maker = [MWAlerterMaker alertChildVc:ctl cornerRadius:18 height:409 toParentVc:self.viewController];
    maker.observeKeyboardEnable = YES;
    maker.keyboardOffset = 300;
    maker.hideWhenTouchOutside = NO;
    maker.alerterId = GCAlerterId_PlayRoomsetBasePrice;
    // 自定义弹窗点击空白处回调
    maker.touchOutsideHandle = ^(MWAlerter *alerter) {
        if (IQKeyboardManager.sharedManager.isKeyboardShowing) {
            [ctl.view endEditing:YES];
        } else {
            [alerter hideAnimate:YES];
        }
    };
    // 控制弹窗手势是否启动
    maker.gestureRecognizerShouldBegin = ^BOOL(MWAlerter *alerter, UIPanGestureRecognizer *gestureRecognizer) {
        if (IQKeyboardManager.sharedManager.isKeyboardShowing) {
            [ctl.view endEditing:YES];
            return NO;
        }
        return YES;
    };
    MWAlerter *alerter = [MWAlerter alertMaker:maker];
    WeakSelf(alerter)
    ctl.closeHandler = ^{
        [weakalerter hideAnimate:YES];
    };
    ctl.settingSuccessHandler = ^(QX9_GCAuctionSettingModel_MY7 * _Nonnull model) {
        //设置成功的参数回调
        [weakalerter hideAnimate:YES];
    };
}

///MARK: 下个环节
- (void)auctionViewDidSelectNextStatus:(QX9_GCAudioRoomPaipaiView_MY7 *)auctionView {
    if (!self.roomVm.auction.bidders.count) {
        MWToast.showMsg(@"无人竞拍，暂不可进入下一环节哦~");
        return;
    }
    [self.api auctionStatusChange:self.roomVm.roomId status:self.roomVm.room.auctionStatus +1];
}

///MARK: 拍拍结束后送礼
- (void)auctionView:(QX9_GCAudioRoomPaipaiView_MY7 *)auctionView sendGiftWithReceiveUserId:(int64_t)userId {
    NSMutableArray *users = NSMutableArray.new;
    for (GCRoomMicModel *micMem in self.roomVm.onMemberMics) {
        if (micMem.member.user.userId > 0) {
            micMem.member.user.micId = micMem.micId;
            [users addObject:micMem.member.user];
        }
    }
    [GCGiftModuleService showAudioRoomWithModel:self.roomVm.room.mode roomId:self.roomVm.roomId reciverId:userId conversationId:self.roomVm.room.roomId conversationType:GCConversationTypePlayAudioRoom micUsers:users inView:self.viewController.view];
//    [GCGiftModuleService showWithReciverId:userId conversationId:self.roomVm.room.familyId conversationType:GCConversationTypePlayAudioRoom roomId:self.roomVm.room.roomId familyMembers:users inView:self.viewController.view];

}

///MARK: 结束拍拍
- (void)auctionViewDidSelectEnd:(QX9_GCAudioRoomPaipaiView_MY7 *)auctionView {
    WeakSelf(self);
    [MWAlerter alertTitle:@"结束游戏" msg:@"结束本场游戏将回到准备阶段，若已出价但未成功拍中则退回金币，是否确认结束？" leftTitle:@"取消" leftAction:nil rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
        [weakself.api auctionStatusChange:weakself.roomVm.roomId status:GCRoomAuctionStatusPrepare];
    } hideWhenTouchOutside:NO];
}

///MARK: 拍拍房 问号
- (void)auctionViewDidSelectHelp:(QX9_GCAudioRoomPaipaiView_MY7 *)auctionView {
    MWToast.showMsg(@"H5跳转地址还未给");
    return;
#warning 一定要改
    NSString *url = [QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:1];
    UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:url];
    [self.viewController.navigationController pushViewController:vc animated:YES];
}

//MARK:  点击麦位
//- (void)auctionView:(GCAudioRoomPaipaiView *)auctionView didSelectedMicUserItemAtIndex:(NSInteger)index {
//    
//}
- (void)auctionView:(QX9_GCAudioRoomPaipaiView_MY7 *)auctionView didSelectedItemOnMic:(GCRoomMicModel *)mic {
    [self didSelectedMic:mic];
}


///MARK: 点击嘉宾位置 (guest 可能为空)
- (void)auctionView:(QX9_GCAudioRoomPaipaiView_MY7 *)auctionView didSelectedGuest:(GCUserModel *)guest {

    if (guest) {
        if (self.roomVm.guest.isLeave) {
            ///产品说暂离不让点击
            return;
        }
        [self showUserInfoView:guest.userId];
    } else {
        [self trackOnMic:self.roomVm.guestMic];
        if (self.roomVm.host.user.userId == MWCache.user.userId) return;
        if (!(self.roomVm.localMember.role == GCRoomRoleOwner || self.roomVm.localMember.role == GCRoomRoleAdmin)) return;
        [self onMic:self.roomVm.guestMic];
    }

    
    /*
     
     交互——

     1、该麦位为空：

     ①若登录用户为主持人，触击后无交互；

     ②若登录用户为非主持人的管理员或房主，触击后则判断用户封禁状态及麦克风权限，若无问题则上麦；

     ③若登录用户非主持人非管理房主，触击后则无交互。

     2、该麦位有人时：

     ①若登录用户为主持人、房主、管理员时，触击后则弹出用户详情弹层；弹层内展示@、关注、搭讪、送礼、邀请下嘉宾位、闭麦。踢出房间；

     ②若登录用户为非主持人、房主、管理员时，触击后则弹出用户详情弹层；弹层内展示@、关注、搭讪、送礼
     */
}

///MARK: 点击主持人位 （host 可能为空）
- (void)auctionView:(QX9_GCAudioRoomPaipaiView_MY7 *)auctionView didSelectedHost:(GCUserModel *)host {
    if (!host) {
        if (self.roomVm.guest.memberId == MWCache.user.userId) {
            return;
        }
        if (!(self.roomVm.localMember.role == GCRoomRoleOwner || self.roomVm.localMember.role == GCRoomRoleAdmin)) {
            //该位为空时 - 登录用户非房主非管理员，触击后无交互
            return;
        } else {
            //上麦
            [self onMic:self.roomVm.hostMic];
        }
    } else {
        if (host.userId == MWCache.user.userId) {
            WeakSelf(self);
            [MWAlerter alertSheetTitle:@"操作" items:@[@"下主持位",@"个人资料"] itemAction:^(MWAlerter *alerter, NSInteger index) {
                switch (index) {
                    case 0:
                        [weakself offMic:self.roomVm.hostMic];
                        break;
                    case 1:
                        [weakself showUserInfoView:host.userId];
                        break;
                    default:
                        break;
                }
            }];
        } else {
            [self showUserInfoView:host.userId];
        }
    }
}

///MARK: 查看用户详情
- (void)auctionView:(QX9_GCAudioRoomPaipaiView_MY7 *)auctionView didShowUserInfoView:(int64_t)userId {
    [self showUserInfoView:userId];
}



#pragma mark - 收到出价消息
- (void)didReceivedRoomAuctionBid:(GCMessage *)msg {
    GCRoomMessageContent *content = msg.content;
    NSArray *newBidders = [NSArray yy_modelArrayWithClass:GCAuctionBidderModel.class json:content.bidders];
    GCAuctionBidderModel *bid_user = [GCAuctionBidderModel yy_modelWithJSON:content.bid_user];
    if (bid_user.userId == MWCache.user.userId) {
        self.roomVm.auction.mine = bid_user;
    }
    self.roomVm.auction.bidders = newBidders;
}


#pragma mark - 拍拍房流程
/// 拍拍房流程发生变更
- (void)didUpdateAuctionStatus:(GCMessage *)msg {
    GCRoomMessageContent *content = msg.content;
    GCRoomAuctionStatus auctionStatus = content.progress;
    if (self.roomVm.room.auctionStatus == auctionStatus) return;
    switch (auctionStatus) {
        case GCRoomAuctionStatusPrepare: {
            [self.roomVm resetAuction];
            [self insertSystemTipMessage:@"管理员结束了本场竞拍"];
        }
            break;
        case GCRoomAuctionStatusStart: {
            if (content.basePriceGift) {
                GCAuctionReserveModel *reserve = [GCAuctionReserveModel yy_modelWithJSON:content.basePriceGift];
                QX9_GCAuctionModel_MY7 *model = [QX9_GCAuctionModel_MY7 modelWithReserve:reserve];
                self.roomVm.auction = model;
            }
        }
            break;
        case GCRoomAuctionStatusDone: {
            //恭喜{昵称昵称}成功拍得{昵称昵称}的“{拍卖物}”{天数}天。成交价：{n}个{礼物名}
            GCAuctionBidderModel *bider = self.roomVm.auction.bidders.count > 0 ? self.roomVm.auction.bidders[0] : nil;
            NSString *guestName = self.roomVm.guest.user.disPlayName;
            QX9_GCAuctionModel_MY7 *auctionModel = self.roomVm.auction;
            if (!bider.userId || !auctionModel) {
                return;
            }
            [self insertSystemTipMessage:[NSString stringWithFormat:@"恭喜%@成功拍得%@的“%@”%lld天。成交价：%lld个%@",bider.nickname,guestName,auctionModel.reserve.relation,auctionModel.reserve.day,bider.num,auctionModel.gift.name]];
        }
            break;
        default:
            break;
    }
    self.roomVm.room.auctionStatus = auctionStatus;
}


@end
