//
//  GCAuctionSettingModel.h
//  Pods
//
//  Created by HuanZheng on 2022/6/22.
//
// 娱乐房-拍拍底价设置model

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAuctionSettingModel_MY7 : NSObject
//房间id
@property (nonatomic, assign) int64_t roomId;
//关系名称
@property (nonatomic, copy) NSString *relation;
//关系天数
@property (nonatomic, assign) int32_t day;
//底价礼物id
@property (nonatomic, assign) int64_t giftId;

@end

NS_ASSUME_NONNULL_END
