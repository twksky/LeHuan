//
//  GCAirdropModel.h
//  AFBrowser-AFBrowser
//
//  Created by Yufei on 2022/3/25.
//
// 空投列表数据model

#import <Foundation/Foundation.h>
@class GCAirdropItem, GCAirdropGiftItem, GCAirDropQueueModel;

//空投状态 AirdropStatus
typedef NS_ENUM(NSInteger,GCAirdropStatus)
{
    GCAirdropStatusNone,
    GCAirdropStatusNormal, // 上架状态
    GCAirdropStatusOff, // 下架
};


#pragma mark - 🌺🌺 空投列表模型
@interface GCAirdropModel : NSObject

/// 空投数据列表
@property (nonatomic, strong) NSArray <GCAirdropItem *> * items;

/// 最后一次拉取的时间
@property (nonatomic, assign) int64_t LastSyncTime;

@end


#pragma mark - 🌺🌺 空投Item模型
@interface GCAirdropItem : NSObject

@property (nonatomic, assign) int64_t airdropId;
@property (nonatomic, copy) NSString * name; //名称
@property (nonatomic, copy) NSString * pic; //图片
@property (nonatomic, assign) int32_t rank; //排序
@property (nonatomic, assign) int64_t coin; //金币数

@property (nonatomic, assign) GCAirdropStatus status; //状态
@property (nonatomic, assign) int64_t createTime; //创建时间
@property (nonatomic, assign) int64_t updateTime; //更新时间

@property (nonatomic, strong) NSArray <GCAirdropGiftItem *> * items; //礼物内容

@end


#pragma mark - 🌺🌺 空投礼物模型
@interface GCAirdropGiftItem : NSObject

@property (nonatomic, assign) int64_t giftId;
@property (nonatomic, assign) int32_t num; //数量

@end


#pragma mark - 🌺🌺 空投队列模型
@interface GCAirDropQueueModel : NSObject

/** 空投事件Id */
@property (nonatomic, assign) int64_t eventId;

/** 空投Id */
@property (nonatomic, assign) int64_t airDropId;

/** 空投开始时间 */
@property (nonatomic, assign) int64_t startTime;

/** 空投过期时间 */
@property (nonatomic, assign) int64_t expireTime;

@end



