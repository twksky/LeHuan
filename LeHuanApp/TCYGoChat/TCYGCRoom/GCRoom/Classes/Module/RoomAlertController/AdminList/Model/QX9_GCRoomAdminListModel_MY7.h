//
//  GCRoomAdminListModel.h
//  AFBrowser-AFBrowser
//
//  Created by pst on 2022/6/24.
//
//  管理列表model
#import <Foundation/Foundation.h>
#import <GCPublic/GCPublic.h>
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCRoomAdminListModel_MY7 : NSObject

/* user */
@property(nonatomic,strong)GCUserModel *user;
@end

@interface GCRoomAdminListItemsModel : NSObject

// 列表
@property (nonatomic, strong) NSMutableArray<QX9_GCRoomAdminListModel_MY7 *> *items;

@end

NS_ASSUME_NONNULL_END
