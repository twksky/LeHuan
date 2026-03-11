//
//  GCTVMessageContent.h
//  GCPublic
//
//  Created by xqh on 2022/6/28.
//
///电视墙消息模型
///

#import "GCMessageContent.h"

typedef NS_ENUM(NSUInteger, GCTVMessageType) {
    GCTVMessageType_None = 0,
    GCTVMessageType_GiveGift,
    GCTVMessageType_Lottie,
    GCTVMessageType_BoxGift,    ///<盲盒礼物
    GCTVMessageType_Auction,    ///<拍拍
    GCTVMessageType_MatchMaking, ///<相亲
};

#pragma mark - 🌺🌺 GCTVMessageContent
@interface GCTVMessageContent : GCMessageContent

@property (nonatomic, assign)  GCTVMessageType tvType;

@property (nonatomic, assign) int64_t userId;

@property (nonatomic, copy) NSString *userNickname;
///
@property (nonatomic, assign) int userNobleLevel;

///对方id
@property (nonatomic, assign) int64_t targetId;
///对方名称
@property (nonatomic, copy) NSString *targetNickname;
///对方贵族等级
@property (nonatomic, assign) int targetNobleLevel;


///房间id
@property (nonatomic, assign) int64_t roomId;
///房间名
@property (nonatomic, copy) NSString *roomName;
///礼物ID
@property (nonatomic, assign) int64_t giftId;
///礼物名称
@property (nonatomic, copy) NSString *giftName;
///礼物价格
@property (nonatomic, assign) int64_t giftCoin;
///礼物个数
@property (nonatomic, assign) int32_t num;
/// 拍卖物品 心动旅行名
@property (nonatomic, copy) NSString *detail;
/// 天数
@property (nonatomic, assign) int32_t day;

@property (nonatomic, strong) GCGiftModel *gift;
///房间类型
@property (nonatomic, assign) GCRoomMode voiceRoomType;

/*
 {\\\"tvType\\\":1,\\\"userId\\\":6097,\\\"userNickname\\\":\\\"骑手拼乐高\\\",\\\"userNobleLevel\\\":2,\\\"targetId\\\":6097,\\\"targetNickname\\\":\\\"骑手拼乐高\\\",\\\"targetNobleLevel\\\":2,\\\"roomId\\\":18,\\\"roomName\\\":\\\"骑手拼乐高\\\",\\\"giftId\\\":50,\\\"giftName\\\":\\\"星河朝露\\\",\\\"giftCoin\\\":888800,\\\"num\\\":1,\\\"detail\\\":\\\"送礼\\\"}
 */

@end


