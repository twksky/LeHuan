//
//  GCRoomAuctionedRecordModel.h
//  GCRoom
//
//  Created by pst on 2022/6/23.
//

#import <Foundation/Foundation.h>
#import <GCPublic/GCDataSource.h>
NS_ASSUME_NONNULL_BEGIN


@interface QX9_GCRoomAuctionedRecordListModel_MY7 : NSObject
/** 用户信息 */
@property (nonatomic, strong) GCUserModel *user;
/* 拍下关系 */
@property(nonatomic,strong)NSString *relation;
/** 关系剩余天数 */
@property (nonatomic, assign) int32_t day;
/** 礼物id*/
@property (nonatomic, assign) int64_t giftId;
/** 成交数量 */
@property (nonatomic, assign) int32_t num;

@end

@interface QX9_GCRoomAuctionedRecordModel_MY7 : NSObject

// 列表
@property (nonatomic, strong) NSMutableArray<QX9_GCRoomAuctionedRecordListModel_MY7 *> *record;
/** 下一页 */
@property (nonatomic, assign) BOOL hasNext;
/** 偏移量*/
@property (nonatomic, assign) int64_t nextPos;

@end

NS_ASSUME_NONNULL_END
