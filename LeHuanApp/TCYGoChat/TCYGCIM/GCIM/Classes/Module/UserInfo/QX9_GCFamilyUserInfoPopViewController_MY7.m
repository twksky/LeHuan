//
//  GCFamilyUserInfoPopViewController.m
//  GCIM
//
//  Created by xqh on 2022/5/27.
//

#import "QX9_GCFamilyUserInfoPopViewController_MY7.h"

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCUserInfoPopView.h>
#import <GCPublic/GCFamilyDetailModel.h>


@interface QX9_GCFamilyUserInfoPopViewController_MY7 ()<QX9_GCUserInfoPopViewDelegate_MY7>

@property (nonatomic, strong) GCUserInfoPopView *containView;

@end

@implementation QX9_GCFamilyUserInfoPopViewController_MY7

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
    if (self.user.userId == MWCache.user.userId) {
        [self.containView attachData:self.user functionTypeArray:@[@(GCUserInfoFuncType_SendGift)]];
        return;
    }
    
    NSMutableArray *array = @[@(GCUserInfoFuncType_At)].mutableCopy;
//    if (self.user.liked) {
        [array addObject:@(GCUserInfoFuncType_Chat)];
//    } else {
//        [array addObject:@(GCUserInfoFuncType_Accost)];
//    }
//    if (!self.user.isAttention) {
//        [array addObject:@(GCUserInfoFuncType_Attention)];
//    }
    [array addObject:@(GCUserInfoFuncType_SendGift)];
    if (self.family.role > GCFamilyMemberRoleTypeNormal && self.family.role > self.member.role) {
        [array addObject:self.member.muteStatus == GCFamilyMemberMuteTypeMute ? @(GCUserInfoFuncType_unMute): @(GCUserInfoFuncType_Mute)];
    }
    
    if (self.family.role == GCFamilyMemberRoleTypeLeader || (self.family.role == GCFamilyMemberRoleTypeDeputyLeader && self.member.role != GCFamilyMemberRoleTypeLeader)) {
        [array addObject:@(GCUserInfoFuncType_KickoutFamily)];
    }


    [self.containView attachData:self.user functionTypeArray:array];
}


#pragma mark - GCUserInfoPopViewDelegate

- (void)userInfoPopView:(GCUserInfoPopView *)popView didClickFamily:(int64_t)familyId {
    if ([self.delegate respondsToSelector:@selector(chatUserInfo:didClickFamily:)]) {
        [self.delegate chatUserInfo:self didClickFamily:familyId];
    }
}

- (void)userInfoPopView:(GCUserInfoPopView *)popView didClickGoUserDetail:(int64_t)userId {
    if ([self.delegate respondsToSelector:@selector(chatUserInfo:didClickGoUserDetail:)]) {
        [self.delegate chatUserInfo:self didClickGoUserDetail:userId];
    }
}

- (void)userInfoPopView:(GCUserInfoPopView *)popView didClickFunctionType:(GCUserInfoFuncType)funcType {
    if ([self.delegate respondsToSelector:@selector(chatUserInfo:didClickFunctionType:)]) {
        [self.delegate chatUserInfo:self didClickFunctionType:funcType];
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
