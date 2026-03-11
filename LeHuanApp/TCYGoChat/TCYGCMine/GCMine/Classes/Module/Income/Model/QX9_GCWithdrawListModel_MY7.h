//
//  GCWithdrawListModel.h
//  GCMine
//
//  Created by Yufei on 2022/2/23.
//
// 提现商品列表

#import <Foundation/Foundation.h>
#import <GCPublic/GCWallet.h>
@class QX9_GCWithdrawItemModel_MY7;
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCWithdrawListModel_MY7 : NSObject

/// 商品数组
@property (nonatomic, strong) NSArray <QX9_GCWithdrawItemModel_MY7 *> * items;
//@property (nonatomic, assign) int32_t balance; // 积分余额


@end


/// 提现商品
@interface QX9_GCWithdrawItemModel_MY7 : NSObject

@property (nonatomic, strong) GCWallethefu *model;

@property (nonatomic, assign) int32_t productId; //商品id
@property (nonatomic, copy) NSString * tip; //提示标签
@property (nonatomic, copy) NSString * icon; //商品图标
@property (nonatomic, assign) int32_t limitNum; //限制次数
@property (nonatomic, assign) int32_t price; //人民币(单位:分)
@property (nonatomic, assign) int32_t point; //所需积分
//
@property (nonatomic, assign) int32_t tixiantype; //

@end

NS_ASSUME_NONNULL_END
