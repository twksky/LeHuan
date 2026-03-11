//
//  GCUserGiftCellItem.h
//  GCMine
//
//  Created by Yufei on 2022/1/25.
//
//  用户详情 礼物展示模型

#import <Foundation/Foundation.h>
#import <GCPublic/GCGiftModel.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCUserGiftCellItem_MY7 : NSObject
//礼物信息
@property (nonatomic, assign) int64_t giftId;
@property (nonatomic, strong) NSString * name; //名称
@property (nonatomic, strong) NSString * iconUrl; //图标
@property (nonatomic, assign) int64_t num; //数量


/// 礼物转换
/// @param wallGiftArr 礼物列表
+ (NSArray <QX9_GCUserGiftCellItem_MY7 *> *)getGiftCellItemFrom:(NSArray <GCGiftWallGiftModel *> *)wallGiftArr;

@end

NS_ASSUME_NONNULL_END
