//
//  GCInviteIncomeModel.h
//  GCPublic
//
//  Created by alfie on 2022/9/7.
//
//  我的邀请收益明细模型

#import <Foundation/Foundation.h>

@interface GCInviteIncomeModel : NSObject

/** 受邀人 */
@property (nonatomic, copy) NSString            *nickname;

/** 入账时间 */
@property (nonatomic, assign) int64_t           incomeTime;

/** 获得积分 */
@property (nonatomic, copy) NSString            *pointNum;

// 收益人账号
@property (nonatomic, assign) int64_t  account;


@end



