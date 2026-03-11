//
//  GCRoomBannedViewController.m
//  GCRoom
//
//  Created by alfie on 2022/7/5.
//

#import "QX9_GCRoomBannedViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCRoomBannedView_MY7.h"

@interface QX9_GCRoomBannedViewController_MY7 ()

/** 封禁页面 */
@property (nonatomic, strong) QX9_GCRoomBannedView_MY7            *bannedView;

@end

@implementation QX9_GCRoomBannedViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    self.statusBarStyle = MWStatusBarStyleDarkContent;
    QX9_GCRoomBannedView_MY7 *bannedView = QX9_GCRoomBannedView_MY7.new;
    [bannedView.backBtn addTarget:self action:@selector(popAction) forControlEvents:UIControlEventTouchUpInside];
    [bannedView attachBannedReason:self.reason];
    self.bannedView = bannedView;
    [self.view addSubview:self.bannedView];
    [bannedView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.offset(0);
    }];
}

/// 返回
- (void)popAction {
    [self.navigationController popViewControllerAnimated:YES];
}


@end
