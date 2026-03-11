//
//  GCAudioRoomUserInfoViewController.m
//  GCRoom-GCRoom
//
//  Created by 轻风 on 2022/4/12.
//

#import "QX9_GCAudioRoomUserInfoViewController_MY7.h"
#import "GCAudioRoomViewModel.h"
#import "GCRoomMicModel.h"

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCUserInfoPopView.h>

@interface QX9_GCAudioRoomUserInfoViewController_MY7 ()<QX9_GCUserInfoPopViewDelegate_MY7>

@property (nonatomic, strong) GCUserInfoPopView *containView;

@end

@implementation QX9_GCAudioRoomUserInfoViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.view.makePageState(MWPageStateNetworkUnreachable).btnTitle(nil);
    self.view.backgroundColor = UIColor.clearColor;
    [self loadData];
}

- (void)setUser:(GCUserModel *)user {
    _user = user;
    _userId = user.userId;
    if (!user && !GCModuleService.isSocketConnected) {
        self.view.pageState = MWPageStateNetworkUnreachable;
    }
}

- (void)loadData {
    if (!self.user) {
        return;
    }
    QX9_GCUserInfoPopViewModel_MY7 *vm = [[QX9_GCUserInfoPopViewModel_MY7 alloc] initWithRoomMode:self.roomVm.room.mode roomId:self.roomVm.room.roomId];
    vm.hasAdminAuth = self.roomVm.localMember.isOwner && self.roomVm.mode != GCRoomModeFamily;
    vm.user = self.user;
    if (self.user.userId == MWCache.user.userId) {
        vm.hasAdminAuth = NO;
        [self.containView attachViewModel:vm functionTypeArray:@[@(GCUserInfoFuncType_SendGift)]];
        return;
    }
    /*
     ①若登录用户为主持人、房主、管理员时，触击嘉宾位置后则弹出用户详情弹层；弹层内展示@、关注、搭讪、送礼、邀请下嘉宾位、闭麦。踢出房间；

     ②若登录用户为非主持人、房主、管理员时，触击嘉宾位置后则弹出用户详情弹层；弹层内展示@、关注、搭讪、送礼

     */
    NSMutableArray *array = @[@(GCUserInfoFuncType_At)].mutableCopy;
    if (self.user.liked) {
        [array addObject:@(GCUserInfoFuncType_Chat)];
    } else {
        [array addObject:@(GCUserInfoFuncType_Accost)];
    }
    if (!self.user.isAttention) {
        [array addObject:@(GCUserInfoFuncType_Attention)];
    }
    [array addObject:@(GCUserInfoFuncType_SendGift)];

    //拍拍房
    if (self.roomVm.mode == GCRoomModeAuction) {
        //主持人位
        if (self.userId == self.roomVm.host.user.userId) {
            
        }
        //嘉宾位且查看者拥有管理权限
        else if (self.userId == self.roomVm.guest.user.userId &&
            [self.roomVm.localMember isOwnerOrAdmin]) {
            if (self.roomVm.guest.isLeave) {
                //暂离状态
                if (self.roomVm.localMember.isHost) {
                    [array addObjectsFromArray:@[@(GCUserInfoFuncType_InviteSpecialGuest),@(GCUserInfoFuncType_KickoutAudioRoom)]];
                } else {
                    [array addObjectsFromArray:@[@(GCUserInfoFuncType_KickoutAudioRoom)]];
                }
            } else {
                [array addObjectsFromArray:@[@(GCUserInfoFuncType_DnSpecialGuest),@(GCUserInfoFuncType_CloseMic),@(GCUserInfoFuncType_KickoutAudioRoom)]];
            }
        } else {
            GCRoomMicModel *tarMicModel = [self.roomVm getMicWithUserId:self.user.userId];
            if (tarMicModel) {
                //麦上用户
                if ([self.roomVm.localMember isHost]) {
                    [array addObjectsFromArray:@[@(GCUserInfoFuncType_InviteSpecialGuest),@(GCUserInfoFuncType_CloseMic),@(GCUserInfoFuncType_KickoutAudioRoom)]];
                } else if ([self.roomVm.localMember isOwnerOrAdmin]) {
                    [array addObjectsFromArray:@[@(GCUserInfoFuncType_DnMic),@(GCUserInfoFuncType_CloseMic),@(GCUserInfoFuncType_KickoutAudioRoom)]];
                }
            } else {
                //麦下用户
                if ([self.roomVm.localMember isHost]) {
                    [array addObjectsFromArray:@[@(GCUserInfoFuncType_InviteSpecialGuest),@(GCUserInfoFuncType_KickoutAudioRoom)]];
                } else if ([self.roomVm.localMember isOwnerOrAdmin]) {
                    [array addObjectsFromArray:@[@(GCUserInfoFuncType_InviteUpMic),@(GCUserInfoFuncType_KickoutAudioRoom)]];
                }
            }
        }
    } else if (self.roomVm.mode == GCRoomModeMatchMaking) {
        //主持人位
        if (self.userId == self.roomVm.host.user.userId) {
            
        } else {
            if (self.roomVm.localMember.isOwnerOrAdmin) {
                GCRoomMicModel *tarMicModel = [self.roomVm getMicWithUserId:self.user.userId];
                if (tarMicModel) {
                    if (tarMicModel.member.isLeave) {
                        [array addObjectsFromArray:@[@(GCUserInfoFuncType_InviteUpMic),@(GCUserInfoFuncType_KickoutAudioRoom)]];
                    } else {
                        [array addObjectsFromArray:@[@(GCUserInfoFuncType_DnMic),@(GCUserInfoFuncType_CloseMic),@(GCUserInfoFuncType_KickoutAudioRoom)]];
                    }
                } else {
                    [array addObjectsFromArray:@[@(GCUserInfoFuncType_InviteUpMic),@(GCUserInfoFuncType_KickoutAudioRoom)]];
                }
            }
        }
    } else {
        if (self.roomVm.localMember.isOwner) {
            GCRoomMicModel *tarMicModel = [self.roomVm getMicWithUserId:self.user.userId];
            if (tarMicModel) {
                [array addObjectsFromArray:@[@(GCUserInfoFuncType_DnMic),@(GCUserInfoFuncType_CloseMic),@(GCUserInfoFuncType_KickoutAudioRoom)]];
            } else {
                [array addObjectsFromArray:@[@(GCUserInfoFuncType_InviteUpMic),@(GCUserInfoFuncType_KickoutAudioRoom)]];
            }
        }
    }

   
    [self.containView attachViewModel:vm functionTypeArray:array];
}


#pragma mark - GCUserInfoPopViewDelegate

- (void)userInfoPopView:(GCUserInfoPopView *)popView didClickFamily:(int64_t)familyId {
    if ([self.delegate respondsToSelector:@selector(audioRoomUserInfo:didClickFamily:)]) {
        [self.delegate audioRoomUserInfo:self didClickFamily:familyId];
    }
}

- (void)userInfoPopView:(GCUserInfoPopView *)popView didClickGoUserDetail:(int64_t)userId {
    if ([self.delegate respondsToSelector:@selector(audioRoomUserInfo:didClickGoUserDetail:)]) {
        [self.delegate audioRoomUserInfo:self didClickGoUserDetail:userId];
    }
}

- (void)userInfoPopView:(GCUserInfoPopView *)popView didClickFunctionType:(GCUserInfoFuncType)funcType {
    if ([self.delegate respondsToSelector:@selector(audioRoomUserInfo:didClickFunctionType:)]) {
        [self.delegate audioRoomUserInfo:self didClickFunctionType:funcType];
    }
}

- (void)userInfoPopView:(GCUserInfoPopView *)popView didClickAuctionHistory:(int64_t)userId {
    if (self.delegate && [self.delegate respondsToSelector:@selector(audioRoomUserInfo:didClickAuctionHistory:)]) {
        [self.delegate audioRoomUserInfo:self didClickAuctionHistory:userId];
    }
}

#pragma mark - lazy

- (GCUserInfoPopView *)containView {
    if (!_containView) {
        _containView = [[GCUserInfoPopView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, self.popViewH > 0 ? self.popViewH :320+36+SafeArea_H)];
        _containView.delegate = self;
        [self.view addSubview:_containView];
    }
    return _containView;
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
