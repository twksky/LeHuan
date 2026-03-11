//
//  GCAudioRoomPresenter+MatchMaking.m
//  GCRoom
//
//  Created by alfie on 2022/6/21.
//

#import "GCAudioRoomPresenter+MatchMaking.h"
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import "GCAudioRoomPresenter+Mic.h"
#import "GCAudioRoomPresenter+User.h"
#import "GCAudioRoomPresenter+Message.h"
#import "GCAudioRoomPresenter+RoomInfo.h"

@implementation GCAudioRoomPresenter (MatchMaking)

#pragma mark - 🌺🌺GCAudioRoomMatchMakingDelegate
/// 点击问号按钮
- (void)questionActionOnMatchMakingMicView:(QX9_GCRoomMatchMakingMicView_MY7 *)matchMakingMicView {
    MWToast.showMsg(@"H5跳转地址还未给");
    return;
#warning 一定要改
    NSString *url = [QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:1];
    UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:url];
    [self.viewController.navigationController pushViewController:vc animated:YES];
}

/// 点击操作按钮
- (void)operationActionOnMatchMakingMicView:(QX9_GCRoomMatchMakingMicView_MY7 *)matchMakingMicView {
    switch (self.roomVm.room.matchMakingStatus) {
            
            // 自我介绍
        case GCRoomMatchMakingStatusIntroduction: {
            if (self.roomVm.localMember.isHost) {
                // 主持人，下一环节 -> 心动选择
                [self updateMatchMakingStatus:(GCRoomMatchMakingStatusMatching)];
            } else if (!self.roomVm.localMember.isOnMicRequest) {
                [self trackJoinGame];
                // 参与游戏
                [self onMicOrRequestOnMic:nil];
            }
        }
            break;
            // 心动选择
        case GCRoomMatchMakingStatusMatching: {
            if (self.roomVm.localMember.isHost) {
                // 主持人，下一环节 -> 心动约会
                [self updateMatchMakingStatus:(GCRoomMatchMakingStatusDating)];
            } else if (!self.roomVm.localMember.isOnMicRequest) {
                [self trackJoinGame];
                // 参与游戏
                [self onMicOrRequestOnMic:nil];
            }
        }
            break;
            
            // 心动公布、心动约会，没有操作按钮
        case GCRoomMatchMakingStatusMatched:
        case GCRoomMatchMakingStatusDating:
            break;
            
            // 准备中
        default: {
            if (self.roomVm.localMember.isHost) {
                // 主持人，开始游戏
                [self updateMatchMakingStatus:(GCRoomMatchMakingStatusIntroduction)];
            }  else if (!self.roomVm.localMember.isOnMicRequest) {
                [self trackJoinGame];
                // 参与游戏
                [self onMicOrRequestOnMic:nil];
            }
        }
            break;
    }
}

/// 点击结束游戏按钮
- (void)endActionOnMatchMakingMicView:(QX9_GCRoomMatchMakingMicView_MY7 *)matchMakingMicView {
    MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"提示" msg:@"若现在结束本次相亲游戏，则用户的热度值和心动值将清零，确定结束吗？" leftTitle:@"取消" leftAction:nil rightTitle:@"确认" rightAction:^(MWAlerter *alerter) {
        [self updateMatchMakingStatus:(GCRoomMatchMakingStatusPrepare)];
    } hideWhenTouchOutside:YES];
    maker.style.backgroundColor = nil;
    maker.alerterCategory = GCAlerterCategoryAudioRoom;
    [MWAlerter alertMaker:maker];
}

/// 点击主持人位 （host 可能为空）
- (void)matchMakingMicView:(QX9_GCRoomMatchMakingMicView_MY7 *)matchMakingMicView didSelectedHost:(GCUserModel *)host {
    // 主持位为空
    if (!host) {
        // 已经在麦上，则点击无响应
        if (self.roomVm.localMember.mic) return;
        // 非房主或管理员，点击无响应
        if (!self.roomVm.localMember.isOwnerOrAdmin) return;
        // 上麦
        [self onMic:self.roomVm.hostMic];
        return;
    }
    // 主持位不为空
    if (self.roomVm.localMember.isHost) {
        // 自己是主持人
        WeakSelf(self);
        [MWAlerter alertSheetTitle:@"操作" items:@[@"下主持位", @"个人资料"] itemAction:^(MWAlerter *alerter, NSInteger index) {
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
        // 自己不是主持人，弹用户弹窗
        [self showUserInfoView:host.userId];
    }
}

/// 点击麦位
- (void)matchMakingMicView:(QX9_GCRoomMatchMakingMicView_MY7 *)matchMakingMicView didSelectedItemOnMic:(GCRoomMicModel *)mic {
    [self didSelectedMic:mic];
}

/// 点击选择按钮
- (void)matchMakingMicView:(QX9_GCRoomMatchMakingMicView_MY7 *)matchMakingMicView didSelectedMatchBtnToMic:(GCRoomMicModel *)mic {
    __weak typeof(self) weakSelf = self;
    [[[self.api makeHudOption:(MWProgressHudOptionAll)] makeSuccessHandler:^(MWResponseModel *response) {
        weakSelf.roomVm.localMember.mic.matchMic = mic;
    }] matchMakingSelectedUser:mic.memberId forRoom:self.roomVm.roomId];
}


#pragma mark - 🌺🌺相亲房流程
/// 变更流程
- (void)updateMatchMakingStatus:(GCRoomMatchMakingStatus)status {
    __weak typeof(self) weakSelf = self;
    [[[self.api makeHudOption:(MWProgressHudOptionAll)] makeSuccessHandler:^(MWResponseModel *response) {
        // 更新房间流程
        if (status == GCRoomMatchMakingStatusDating) {
            [weakSelf didUpdateMatchMakingStatus:GCRoomMatchMakingStatusMatched];
        } else {
            [weakSelf didUpdateMatchMakingStatus:status];
        }
    }] updateMatchMakingStatus:(status) forRoom:self.roomVm.roomId];
}

/// 相亲房流程已变更处理
- (void)didUpdateMatchMakingStatus:(GCRoomMatchMakingStatus)status {
    if (self.roomVm.room.matchMakingStatus == status) return;
    switch (status) {
        case GCRoomMatchMakingStatusIntroduction:
            [self insertSystemTipMessage:@"主持人已开始游戏，请嘉宾开始自我介绍"];
            break;
        case GCRoomMatchMakingStatusMatching:
            [self insertSystemTipMessage:@"游戏已进入心动选择环节，请嘉宾选择心仪的对象"];
            break;
            // 心动公布
        case GCRoomMatchMakingStatusMatched: {
            [self insertSystemTipMessage:@"游戏已进入浪漫旅行环节"];
            // 更新配对模型
            [self.roomVm updateMatchMakingDatingMics];
            self.roomVm.room.matchMakingStatus = status;
            // 播放特效
            [self playMatchedAnimation];
            return;
        }
            break;
        case GCRoomMatchMakingStatusPrepare: {
            // 插入消息
            if (self.roomVm.matchMakingMics.count) {
                NSString *result = @"";
                for (QX9_GCMatchMakingMicModel_MY7 *model in self.roomVm.matchMakingMics) {
                    NSString *str = model.displayEndMsg;
                    if (str.length) {
                        // 有达到心动旅行，则拼接
                        result = [NSString stringWithFormat:@"%@，%@", result, str];
                    }
                }
                if (result.length) {
                    result = [NSString stringWithFormat:@"游戏结束%@！", result];
                    [self insertSystemTipMessage:result];
                } else {
                    [self insertSystemTipMessage:@"游戏结束，本次没有人完成浪漫旅行"];
                }
            } else {
                [self insertSystemTipMessage:@"游戏结束，本次没有人完成浪漫旅行"];
            }
            // 停止动画
            [self stopMatchMakingAnimation];
            [self clearMemberHot];
            // 重置数据
            [self.roomVm resetMatchMaking];
        }
            break;
        default:
            break;
    }
    self.roomVm.room.matchMakingStatus = status;
    // 更新ChatBar
    [self reloadChatBar];
}

/// 心动选择
- (void)member:(int64_t)fromMemberId didSelectedMatchMakingMember:(int64_t)toMemberId {
    GCRoomMicModel *fromMic = [self.roomVm getMicWithUserId:fromMemberId];
    GCRoomMicModel *toMic = [self.roomVm getMicWithUserId:toMemberId];
    if (!fromMic || !toMic) return;
    fromMic.matchMic = toMic;
}


#pragma mark - 🌺🌺动画特效
#pragma mark - 播放心动公布特效
/// 播放一组匹配成功的特效
- (void)playMatchedAnimation {
    if (self.roomVm.bannedReason.length) return;
    // 当前时间超过了动效过期时间，则不播放
    if (self.roomVm.matchedAnimationExpireTime > 0 && ServerTimestamp > self.roomVm.matchedAnimationExpireTime) return;
    if (self.roomVm.didPlayMatchedAnimation) return;
    if (!self.roomVm.matchMakingMics.count) return;
    // 停止配对失败的动画
    [self stopMatchMakingAnimation];
    // 根据最低位麦位Id进行排序后展示动画
    NSMutableArray *remainingMics = [self.roomVm.matchMakingMics sortedArrayUsingComparator:^NSComparisonResult(QX9_GCMatchMakingMicModel_MY7 *obj1, QX9_GCMatchMakingMicModel_MY7 *obj2) {
        return obj1.leftMic.micId > obj2.leftMic.micId ? NSOrderedDescending : NSOrderedAscending;
    }].mutableCopy;
    self.roomVm.didPlayMatchedAnimation = YES;
    [self playMatchedAnimationForMic:remainingMics.firstObject remainingMics:remainingMics];
}

/// 播放一对匹配成功的特效
- (void)playMatchedAnimationForMic:(QX9_GCMatchMakingMicModel_MY7 *)model remainingMics:(NSMutableArray <QX9_GCMatchMakingMicModel_MY7 *> *)remainingMics {
    
    if (!model) return;
    if (self.roomVm.mode != GCRoomModeMatchMaking) return;
    if (self.roomVm.room.matchMakingStatus < GCRoomMatchMakingStatusMatched) return;
    
    if ([remainingMics containsObject:model]) {
        [remainingMics removeObject:model];
    }
    MWAnimationView *animationView = MWAnimationView.new;
    animationView.viewLevel = GCRoomViewLevel_StatusAnimation;
    self.animationView = animationView;
    animationView.userInteractionEnabled = NO;
    animationView.loopAnimationCount = 1;
    animationView.contentMode = UIViewContentModeScaleAspectFit;
    animationView.backgroundBehavior = MWLottieBackgroundBehaviorPauseAndRestore;
    [animationView attachFileName:@"matched" bundle:GCRoomModuleService.assetsBundle];
    UIImage *leftImage = [SDImageCache.sharedImageCache imageFromCacheForKey:model.leftMic.member.user.avatar];
    UIImage *rightImage = [SDImageCache.sharedImageCache imageFromCacheForKey:model.rightMic.member.user.avatar];
    MWLottieLayout *layout = MWLottieLayout.new;
    [layout setLayoutItem:[MWLottieLayoutItem itemWithImage:leftImage] forLayer:@"1.头像2"];
    [layout setLayoutItem:[MWLottieLayoutItem itemWithImage:rightImage] forLayer:@"1.头像1"];
    NSString *leftUser = model.leftMic.member.user.nickname;
    if (leftUser.length > 7) leftUser = [leftUser substringToIndex:7];
    NSString *rightUser = model.rightMic.member.user.nickname;
    if (rightUser.length > 7) rightUser = [rightUser substringToIndex:7];
    [layout setLayoutItem:[MWLottieLayoutItem itemWithText:[NSString stringWithFormat:@"恭喜%@与%@牵手成功！", leftUser, rightUser]] forLayer:@"1.文字.恭喜昵称昵称昵称1与昵称昵称昵称2牵手成功！"];
    animationView.layout = layout;
    [self.viewController.view addSubview:animationView];
    [animationView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.offset(0);
    }];
    __weak typeof(animationView) weakAnimationView = animationView;
    __weak typeof(self) weakSelf = self;
    [animationView playWithCompletion:^(BOOL success) {
        [weakAnimationView removeFromSuperview];
        if (remainingMics.count) {
            [weakSelf playMatchedAnimationForMic:remainingMics.firstObject remainingMics:remainingMics];
        } else {
            // 播放结束，更新状态到心动约会
            if (weakSelf.roomVm.room.matchMakingStatus == GCRoomMatchMakingStatusMatched) {
                weakSelf.roomVm.room.matchMakingStatus = GCRoomMatchMakingStatusDating;
            }
        }
    }];
}


#pragma mark - 播放牵手失败特效
- (void)playUnmatchedAnimation {
    if (self.roomVm.bannedReason.length) return;
    if (self.roomVm.isPlayingUnmatchedAnimation) return;
    self.roomVm.isPlayingUnmatchedAnimation = YES;
    MWAnimationView *animationView = MWAnimationView.new;
    animationView.viewLevel = GCRoomViewLevel_StatusAnimation;
    self.animationView = animationView;
    animationView.userInteractionEnabled = NO;
    animationView.loopAnimationCount = 1;
    animationView.contentMode = UIViewContentModeScaleAspectFit;
    animationView.backgroundBehavior = MWLottieBackgroundBehaviorPauseAndRestore;
    [animationView attachFileName:@"unmatched" bundle:GCRoomModuleService.assetsBundle];
    [self.viewController.view addSubview:animationView];
    [animationView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.offset(0);
    }];
    __weak typeof(self) weakSelf = self;
    __weak typeof(animationView) weakAnimationView = animationView;
    [animationView playWithCompletion:^(BOOL success) {
        weakSelf.roomVm.isPlayingUnmatchedAnimation = NO;
        [weakAnimationView removeFromSuperview];
    }];
}


#pragma mark - 播放心动值等级特效
/// 收到礼物，心动值更新
- (void)didUpdateMatchMakingHeart:(GCRoomMicModel *)mic {
    if (self.roomVm.bannedReason.length) return;
    [self.roomVm updateMicHeartRank:mic];
    // 心动值等级未发生变化，则不需要播放
    GCMatchMakingLevelInfoModel *model = mic.datingMicModel.levelInfo;
    if (mic.datingMicModel.lastLevel == model.value) return;
    [self playHeartLevelAnimation:model];
    mic.datingMicModel.lastLevel = model.value;
}

/// 播放心动值等级特效
- (void)playHeartLevelAnimation:(GCMatchMakingLevelInfoModel *)model {
    if (MWCache.audioRoomEffectEnable) {
        [self.vapView addMatchMarkingAnimation:model.url];
    }
}


#pragma mark - 停止动画
- (void)stopMatchMakingAnimation {
    if (self.animationView) {
        [self.animationView stop];
        [self.animationView removeFromSuperview];
        self.roomVm.isPlayingUnmatchedAnimation = NO;
    }
}

#pragma mark - 埋点

- (void)trackJoinGame {
}

@end
