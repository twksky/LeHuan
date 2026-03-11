//
//  GCWallet.h
//  GCPublic
//
//  Created by xqh on 2022/2/23.
//
// 钱包

#import <Foundation/Foundation.h>
#import <GCPublic/GCDefines_Enum.h>

@interface GCWallet : NSObject

///钱包状态
@property (nonatomic, assign) GCWalletStatus status;

///金币(总)
@property (nonatomic, assign) int64_t coin;

///金币 （充值金币）
@property (nonatomic, assign) int64_t coin2;

///金币（非氪金币）
@property (nonatomic, assign) int64_t fakeCoin;

///账号
@property (nonatomic, copy) NSString *alp;

///邀请收益，已废弃
//@property (nonatomic, copy) NSString * inviteReward;
///邀请收益
@property (nonatomic, copy) NSString *inviteRewardPoint;

/// 待到账
@property (nonatomic, copy) NSString *pending;
///可提现金额
@property (nonatomic, copy) NSString * showWithdrawAmount;
///积分
@property (nonatomic, copy) NSString * showPoint;

@end

@interface GCWallethefu : NSObject

//Hefu
//point = "68.380000";
//           pointStatus = 1;
//           server = 101;
//           share = 0;
//           shareStatus = 1;
//           sumPoint = "68.38";
@property (nonatomic, copy) NSString * point;
@property (nonatomic, copy) NSString * sumPoint;
@property (nonatomic, assign) int64_t pointStatus;
@property (nonatomic, assign) int64_t server;
@property (nonatomic, copy) NSString *share;
@property (nonatomic, assign) int64_t shareStatus;
//@property (nonatomic, copy) NSString * name;
@property (nonatomic, copy) NSString * servName;

@end

