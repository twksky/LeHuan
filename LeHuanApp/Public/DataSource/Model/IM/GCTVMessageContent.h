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

@end


