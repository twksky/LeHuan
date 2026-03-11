//
//  GCHotChatCompondModel.h
//  Pods
//
//  Created by HuanZheng on 2022/4/13.
//
// 热聊任务合成能量数据model

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHotChatCompondModel_MY7 : NSObject
//系列id
@property (nonatomic, assign) int32_t seriesId;
//礼物id
@property (nonatomic, copy) NSArray<NSNumber *> *giftIds;
//合成能获得的能量
@property (nonatomic, assign) int64_t energy;
//名称
@property (nonatomic, copy) NSString *seriesName;
//背景图片
@property (nonatomic, copy) NSString *backgroundImage;

@end

@interface GCHotChatCompondConfigModel : NSObject

//规则长图
@property (nonatomic, copy) NSString *energyRule;
//合成配置
@property (nonatomic, copy) NSArray<QX9_GCHotChatCompondModel_MY7 *> *energyGiftConfig;
//用户余额
@property (nonatomic, assign) int64_t coin;

@end

@interface GCHotChatAddGiftModel : NSObject
//系列id
@property (nonatomic, assign) int32_t seriesId;
//序号1~6
@property (nonatomic, assign) int32_t rank;
//礼物id
@property (nonatomic, assign) int64_t giftId;
@end

@interface GCHotChatAddedGiftsModel : NSObject
//礼物id
@property (nonatomic, copy) NSArray<GCHotChatAddGiftModel *> *gift;
@end

@interface GCHotChatCompondSuccessModel : NSObject
//剩余金币
@property (nonatomic, assign) int64_t coin;
//是否来自背包
@property (nonatomic, assign) BOOL fromBag;
@end

NS_ASSUME_NONNULL_END
