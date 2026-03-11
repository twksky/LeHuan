//
//  GCApi+Gift.h
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//
//  礼物模块接口

#import "TCYGCApi.h"
@class GCGiftSendReqModel;
@interface TCYGCApi (Gift)

/// 同步礼物数据
- (void)syncGiftConfig;

/// 获取用户礼物墙信息
/// @param userId 用户id
/// @param pos 位置
/// @param size 数量
- (void)getGiftWallWithUseId:(int64_t)userId pos:(int64_t)pos size:(int64_t)size;

/// 发送礼物
/// @param reqModel GCGiftSendReqModel
- (void)sendGiftWithReqModel:(GCGiftSendReqModel *)reqModel;


/// 获取背包礼物列表
/// @param bagType bagType
- (void)getGiftListWithType:(GCGiftBagType)bagType;
@end



