//
//  QX9_GCWithdrawRecordModel_MY7.h
//  GCMine
//
//  Created by Apple on 2023/6/8.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN




@interface QX9_GCWithdrawRecordModel_MY7 : NSObject

@property (nonatomic, assign)int64_t orderId; // 订单编号

@property (nonatomic, strong)NSString* price; // 金钱

@property (nonatomic, strong)NSString* point; // 积分

@property (nonatomic, assign)int32_t status; // 订单状态

@property (nonatomic, strong)NSString * message; // 失败消息

@property (nonatomic, strong)NSString* createTime; // 创建时间

@property (nonatomic, strong)NSString* finishTime;// 完成时间

@property (nonatomic, strong)NSString* costWay; //支付方式

@property (nonatomic, strong)NSString* account; //提现账户

@property (nonatomic, strong)NSString* servName; //提现账户
- (NSString *)recordStatus;


- (int64_t)timestamp;

- (int64_t)finishTimeStamp;

@end

NS_ASSUME_NONNULL_END
