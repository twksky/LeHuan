//
//  QX9_GCUserIncomeStatics_MY7.h
//  GCPublic
//
//  Created by Apple on 2024/2/20.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCUserIncomeStatics_MY7 : NSObject

// 总收益
@property (nonatomic, assign)float total;

// 文字收益
@property (nonatomic, assign)float text;

//语音收益
@property (nonatomic, assign)float audio;

//视频收益收益
@property (nonatomic, assign)float video;

// 礼物收益
@property (nonatomic, assign)float gift;

// 其他收益
@property (nonatomic, assign)float other;

// 真实礼物未兑换积分
@property (nonatomic, assign)float realGiftPoint;

// 昨日收益
@property (nonatomic, assign)float yesterday;

// 今日推广分润(总)
@property (nonatomic, assign)float todayFissionPoint;

//// 今日聊天分润
@property (nonatomic, assign)float todayChatFissionPoint;

// // 今日充值分润
@property (nonatomic, assign)float rechargeFissionPoint;

// 昨日推广分润(总)
@property (nonatomic, assign)float yesterdayFissionPoint;

@end

NS_ASSUME_NONNULL_END
