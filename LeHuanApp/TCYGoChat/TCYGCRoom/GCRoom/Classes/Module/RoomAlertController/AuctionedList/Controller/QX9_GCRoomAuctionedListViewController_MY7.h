//
//  GCRoomAuctionedListViewController.h
//  GCRoom
//
//  Created by 麦迪逊 on 2022/6/21.
//
//  拍拍成绩/拍下的关系 列表控制器

#import "GCBaseTableViewController.h"

@interface QX9_GCRoomAuctionedListViewController_MY7 : GCBaseTableViewController

/* 用户id */
@property(nonatomic,assign)int64_t userId;

/*
GCRoomAuctionedListViewController *vc = GCRoomAuctionedListViewController.new;
MWAlerterMaker *maker = [MWAlerterMaker alertChildVc:vc cornerRadius:24 height:392 - 34 + SafeArea_H toParentVc:self.viewController];
maker.alerterId = GCAlerterId_AuctionedRelationListVC;
[MWAlerter alertMaker:maker];
 */
@end



