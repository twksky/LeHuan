//
//  GCAirDropDetailTableHeaderView.h
//  AFBrowser
//
//  Created by pst on 2022/3/23.
//
//  空头详情页表头
#import <UIKit/UIKit.h>
#import <GCPublic/GCPublic.h>
#import "QX9_GCAirdropDetailModel_MY7.h"
NS_ASSUME_NONNULL_BEGIN


@interface QX9_GCAirDropDetailTableHeaderView_MY7 : UIView
//点击跳转用户详情
@property (nonatomic, copy) void(^clickUserDetailActionHandler)(GCUserModel *userModel);

/* data */
@property(nonatomic,strong)QX9_GCAirdropDetailModel_MY7 *model;
@end

NS_ASSUME_NONNULL_END
