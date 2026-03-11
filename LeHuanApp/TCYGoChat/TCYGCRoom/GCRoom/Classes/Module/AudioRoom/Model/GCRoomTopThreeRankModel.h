//
//  GCRoomTopThreeRankModel.h
//  GCRoom
//
//  Created by HuanZheng on 2022/4/29.
//

#import <Foundation/Foundation.h>
#import "GCRoomMessageContent.h"

NS_ASSUME_NONNULL_BEGIN

@interface GCRoomTopThreeRankModel : NSObject
//送礼前三名
@property (nonatomic, copy) NSArray<GCAudioRoomRankItem *> *topThree;
//自己送出金币数
@property (nonatomic, assign) int64_t myCoin;
//当前在线用户数
@property (nonatomic, assign) int32_t roomUserNum;
@end

NS_ASSUME_NONNULL_END
