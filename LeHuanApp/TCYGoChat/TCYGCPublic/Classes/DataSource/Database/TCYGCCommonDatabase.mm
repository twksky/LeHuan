//
//  GCCommonDatabase.m
//  GCPublic
//
//  Created by alfie on 2022/1/24.
//

#import "TCYGCCommonDatabase.h"
#import <WCDB/WCDB.h>
#import "Model+WCDB.h"
#import "MWCache+Disk.h"
#import <GCPublic/GCDefines_Macro.h>

/// 礼物表
#define GiftTable [GCCommonDatabase createTable:@"GiftTable" class:GCGiftModel.class]


@implementation TCYGCCommonDatabase

static WCTDatabase *_database;
static dispatch_once_t onceToken;

#pragma mark - 数据库操作

/// 创建数据库
+ (WCTDatabase *)database {
    dispatch_once(&onceToken, ^{
#ifdef DEBUG
        NSString *path;
        if (MWCache.isDebug) {
            path = [NSHomeDirectory() stringByAppendingPathComponent:@"Documents/GoChat/Database/Common.db"];
        } else {
            path = [NSHomeDirectory() stringByAppendingPathComponent:@"Documents/GoChat/Database/CommonDb.db"];
        }
#else
        NSString *path = [NSHomeDirectory() stringByAppendingPathComponent:@"Documents/GoChat/Database/CommonDb.db"];
#endif
        GCLog(@"-------------------------- DBPath: %@ --------------------------", path);
        _database = [[WCTDatabase alloc] initWithPath:path];
        [_database setCipherKey:[@"GoChatDB_Common" dataUsingEncoding:NSASCIIStringEncoding] andCipherPageSize:4096];
        if (!_database.canOpen) {
            GCLog(@"-------------------------- 无法打开数据库: %@ --------------------------", path);
        }
    });
    return _database;
}

/// 建表
+ (WCTTable *)createTable:(NSString *)tableName class:(Class)aClass {
    
    BOOL result = [self.database createTableAndIndexesOfName:tableName withClass:aClass];
    if (!result) {
        GCLog(@"建表失败:%@", tableName);
        return nil;
    }
    WCTTable *table = [self.database getTableOfName:tableName withClass:aClass];
    return table;
}

#pragma mark - 礼物

/// 插入或者替换表中存在的数据
/// @param giftList 礼物表
+ (void)insertOrReplaceGiftList:(NSArray<GCGiftModel *> *)giftList {
    if (giftList.count == 0) {
        return;
    }
//    [GiftTable insertOrReplaceObjects:giftList];
//    [GiftTable deleteAllObjects];
    [GiftTable insertOrReplaceObjects:giftList];
}

/// 获取所有的礼物
+ (NSArray<GCGiftModel *> *)getAllGiftList {
    NSArray<GCGiftModel *> *giftList = [GiftTable getAllObjects];
    return giftList;
}

/// 批量获取礼物数据，并更加金币数逆向排序
/// @param gIds 礼物id集合
+ (NSArray<GCGiftModel *> *)getGiftListOderByCoinWithGIds:(NSArray<NSNumber *> *)gIds {
    NSArray<GCGiftModel *> *giftList = [GiftTable getObjectsWhere:(GCGiftModel.gId.in(gIds)) orderBy:GCGiftModel.coin.order(WCTOrderedDescending)];
    return giftList;
}

/// 批量获取礼物数据
/// @param gIds 礼物id集合
+ (NSArray<GCGiftModel *> *)getGiftListWithGIds:(NSArray<NSNumber *> *)gIds {
    NSArray<GCGiftModel *> *giftList = [GiftTable getObjectsWhere:(GCGiftModel.gId.in(gIds))];
    return giftList;
}


/// 通过礼物id获取礼物
/// @param gid 礼物id
+ (GCGiftModel *)getGiftWithGid:(int64_t)gid {
    GCGiftModel *gift = [GiftTable getOneObjectWhere:(GCGiftModel.gId == gid)];
    return gift;
}

///// 根据分组type得到对应分组礼物表,已经上架礼物表
///// @param groupType 分组类型
//+ (NSArray<GCGiftModel *> *)getGiftListWithGroupType:(int32_t)groupType {
//    NSArray<GCGiftModel *> *giftList = [GiftTable getObjectsWhere:(GCGiftModel.category == groupType && GCGiftModel.status == GCGiftStatusNormal) orderBy:{GCGiftModel.rank.order(WCTOrderedAscending),GCGiftModel.updateTime.order(WCTOrderedDescending)}];
//    return giftList;
//}

/// 根据分组type得到对应分组已经上架礼物表
/// @param groupType 分组类型
+ (NSArray<GCGiftModel *> *)getOnlineGiftListWithGroupType:(int32_t)groupType {
//    NSArray<GCGiftModel *> *giftList = [GiftTable getObjectsWhere:(GCGiftModel.category == groupType && GCGiftModel.status != GCGiftStatusOff) orderBy:{GCGiftModel.rank.order(WCTOrderedAscending),GCGiftModel.updateTime.order(WCTOrderedDescending)}];
    NSArray<GCGiftModel *> *giftList = [GiftTable getObjectsWhere:(GCGiftModel.category == groupType && GCGiftModel.status == GCGiftStatusNormal) orderBy:{GCGiftModel.rank.order(WCTOrderedAscending),GCGiftModel.updateTime.order(WCTOrderedDescending)}];
    return giftList;
}

/// 根据背包类型得到对应分组礼物表
/// @param bagType 背包类型
+ (NSArray<GCGiftModel *> *)getGiftListWithBagType:(GCGiftBagType)bagType {
    NSArray<GCGiftModel *> *giftList = [GiftTable getObjectsWhere:(GCGiftModel.bagType == bagType)];
    return giftList;
}

/// 清除所有礼物数据（用于debug时，清除缓存）
+ (void)clearAllGift {
    [GiftTable deleteAllObjects];
}

@end
