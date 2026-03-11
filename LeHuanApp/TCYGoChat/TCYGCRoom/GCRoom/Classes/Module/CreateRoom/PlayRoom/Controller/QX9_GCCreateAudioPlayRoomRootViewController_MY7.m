//
//  GCCreateAudioPlayRoomRootViewController.m
//  GCRoom
//
//  Created by pst on 2022/6/22.
//

#import "QX9_GCCreateAudioPlayRoomRootViewController_MY7.h"
#import "QX9_GCAudioPlayRoomInfoModel_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCCreateAudioPlayRoomReviewingViewController_MY7.h"
#import "QX9_GCCreateAudioPlayRoomViewController_MY7.h"
@interface QX9_GCCreateAudioPlayRoomRootViewController_MY7 ()

@end

@implementation QX9_GCCreateAudioPlayRoomRootViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.hidesNavigationBar = YES;
    [self requestRoomInfo];
}
// 请求房间信息接口
-(void)requestRoomInfo{
    WeakSelf(self);
    [[[[self.api makeHudOption:MWProgressHudOptionAll]makeDataClass:GCAudioPlayRoomDataInfoModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        QX9_GCAudioPlayRoomInfoModel_MY7 *model;
        if (response.isSuccess) {
            // 缓存房间信息
            GCAudioPlayRoomDataInfoModel *infoModel = response.data;
            model = infoModel.info;
            MWCache.myAudioRoomInfo = model;
        }
        // 刷新UI
        [self reloadUIWithModel:model];
    }]getAudioPlayRoomInfoWithOwnerId:MWCache.user.userId];
}

// 刷新UI
-(void)reloadUIWithModel:(QX9_GCAudioPlayRoomInfoModel_MY7 *)model{
    // 审核中
    if (model.status == GCRoomStatusInReview) {
        QX9_GCCreateAudioPlayRoomReviewingViewController_MY7 *vc = [[QX9_GCCreateAudioPlayRoomReviewingViewController_MY7 alloc] init];
        [self addChildViewController:vc];
        [self.view addSubview:vc.view];
        [vc didMoveToParentViewController:self];
        return;
    }
    // 无网络，无数据，默认创建页面
    QX9_GCCreateAudioPlayRoomViewController_MY7 *vc = [[QX9_GCCreateAudioPlayRoomViewController_MY7 alloc] init];
    [self addChildViewController:vc];
    [self.view addSubview:vc.view];
    [vc didMoveToParentViewController:self];
}
@end
