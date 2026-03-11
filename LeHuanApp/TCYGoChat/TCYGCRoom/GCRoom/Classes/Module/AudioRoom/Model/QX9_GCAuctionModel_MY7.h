//
//  GCAuctionModel.h
//  GCRoom
//
//  Created by alfie on 2022/6/23.
//
//  拍卖信息模型

#import <Foundation/Foundation.h>
#import <GCPublic/GCGiftModel.h>

@class GCAuctionBidderModel, GCAuctionReserveModel;

#pragma mark - 🌺🌺 拍拍数据模型
@interface QX9_GCAuctionModel_MY7 : NSObject

/** 竞拍底价 */
@property (nonatomic, strong) GCAuctionReserveModel            *reserve;

/** 参与竞拍用户 */
@property (nonatomic, strong) NSArray <GCAuctionBidderModel *>   *bidders;

@property (nonatomic, strong) GCGiftModel *gift;

///自己的竞拍
@property (nonatomic, strong) GCAuctionBidderModel *mine;


+ (QX9_GCAuctionModel_MY7 *)modelWithReserve:(GCAuctionReserveModel *)reserve;

@end


#pragma mark - 🌺🌺 拍拍底价模型
@interface GCAuctionReserveModel : NSObject

/** 底价礼物Id */
@property (nonatomic, assign) int64_t            giftId;

/** 竞拍天数 */
@property (nonatomic, assign) int64_t            day;

/** 竞拍关系 */
@property (nonatomic, copy) NSString             *relation;

@end


#pragma mark - 🌺🌺 竞拍用户模型
@interface GCAuctionBidderModel : NSObject

/** 用户Id */
@property (nonatomic, assign) int64_t            userId;

/** 昵称 */
@property (nonatomic, copy) NSString             *nickname;

/** 头像 */
@property (nonatomic, copy) NSString             *icon;

/** 出价 */
@property (nonatomic, assign) int64_t            num;

/** 出价时间 */
@property (nonatomic, assign) int64_t            time;

@end



