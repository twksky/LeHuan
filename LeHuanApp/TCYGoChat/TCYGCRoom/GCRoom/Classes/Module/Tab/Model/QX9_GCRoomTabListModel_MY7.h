//
//  GCRoomTabListModel.h
//  Pods
//
//  Created by HuanZheng on 2022/6/21.
//

#import <Foundation/Foundation.h>
#import <GCPublic/GCPublic.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCRoomTabListItemModel_MY7 : NSObject

/// 房间id
@property (nonatomic, assign) int64_t roomId;

/// 房间类型
@property (nonatomic, assign) GCRoomMode type;

/// 房间名
@property (nonatomic, copy) NSString *name;

/// 房间图片
@property (nonatomic, copy) NSString *icon;

/// 拍卖流程
@property (nonatomic, assign) GCRoomAuctionStatus auctionStatus;

/// 相亲流程
@property (nonatomic, assign) GCRoomMatchMakingStatus blindDateStatus;

/// 背景
@property (nonatomic, assign) int32_t bgPos;

/// 房间用户头像
@property (nonatomic, copy) NSArray<NSString *> *userIcon;

/// 房间在线人数
@property (nonatomic, assign) int32_t num;


@end

@interface QX9_GCRoomTabListModel_MY7 : NSObject

/// 房间列表
@property (nonatomic, copy) NSArray<QX9_GCRoomTabListItemModel_MY7 *> *roomList;

/// 下一页位置
@property (nonatomic, assign) int64_t nextPos;

/// 是否存在更多
@property (nonatomic, assign) BOOL hasNext;

/// 总共有多少房间
@property (nonatomic, assign) int64_t total;

@end

NS_ASSUME_NONNULL_END
