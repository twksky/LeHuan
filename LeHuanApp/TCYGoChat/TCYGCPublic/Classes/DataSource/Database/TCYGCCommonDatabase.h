//
//  GCCommonDatabase.h
//  GCPublic
//
//  Created by alfie on 2022/1/24.
//
//  通用数据库管理类

#import <Foundation/Foundation.h>
#import "GCGiftModel.h"

@interface TCYGCCommonDatabase : NSObject

#pragma mark - 礼物

/// 插入或者替换表中存在的数据
/// @param giftList 礼物表
+ (void)insertOrReplaceGiftList:(NSArray<GCGiftModel *> *)giftList;

/// 获取所有的礼物
+ (NSArray<GCGiftModel *> *)getAllGiftList;

/// 批量获取礼物数据，并更加金币数逆向排序
/// @param gIds 礼物id集合
+ (NSArray<GCGiftModel *> *)getGiftListOderByCoinWithGIds:(NSArray<NSNumber *> *)gIds;

/// 批量获取礼物数据
/// @param gIds 礼物id集合
+ (NSArray<GCGiftModel *> *)getGiftListWithGIds:(NSArray<NSNumber *> *)gIds;


/// 通过礼物id获取礼物
/// @param gid 礼物id
+ (GCGiftModel *)getGiftWithGid:(int64_t)gid;

/// 根据分组type得到对应分组礼物表
/// @param groupType 分组类型
//+ (NSArray<GCGiftModel *> *)getGiftListWithGroupType:(int32_t)groupType;

/// 根据分组type得到对应分组已经上架礼物表
/// @param groupType 分组类型
+ (NSArray<GCGiftModel *> *)getOnlineGiftListWithGroupType:(int32_t)groupType;

/// 根据背包类型得到对应分组礼物表
/// @param bagType 背包类型
+ (NSArray<GCGiftModel *> *)getGiftListWithBagType:(GCGiftBagType)bagType;

/// 清除所有礼物数据（用于debug时，清除缓存）
+ (void)clearAllGift;

@end



