//
//  GCPointRecordModel.h
//  GCMine
//
//  Created by Yufei on 2022/2/23.
//
// 积分收益model

#import <Foundation/Foundation.h>
@class QX9_GCPointRecordItem_MY7;
@class QX9_GCPointRecordUserInfoModel_MY7;
NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger,GCPointChangeType)
{
    GCPointChangeType_none=0,
    GCPointChangeType_singleMsg=1, // 单聊消息

    GCPointChangeType_singleVoiceCall=2, // 语音通话

    GCPointChangeType_singleVideoCall=3, // 视频通话

    GCPointChangeType_singleGift=4, // 单聊礼物

    GCPointChangeType_groupGift=5, // 群礼物

    GCPointChangeType_groupAirdrop=6, // 空投

    GCPointChangeType_guard=7, // 守护收益

    GCPointChangeType_cupid=8, // 爱神连线的系统礼物

    GCPointChangeType_femaleTask=9, //女性任务

    GCPointChangeType_withdrawalsFail=10, // 提现 失败退回

    GCPointChangeType_withdrawals=11, // 提现 减少
    
    GCPointChangeType_point2Coin =12, //积分兑换金币 减少

    GCPointChangeType_audioRoomRecGift = 13, //语聊房礼物获得收益
    GCPointChangeType_memberConsume = 14,   //团队成员消费
    GCPointChangeType_playRoomAuction = 15,  //拍拍收礼积分 增加
    
    GCPointChangeType_locationRoam = 17,  //位置漫游
    
    GCPointChangeType_SystemSend = 18, // 系统赠送
    
    GCPointChangeType_ViolationPoint = 19, ///违规积分扣除
    GCPointChangeType_pct_activity = 20, // 活动奖励
    ///
    GCPointChangeType_pct_wishGiftPoint = 21, // 心愿礼物积分
    GCPointChangeType_pct_realGiftPoint = 22, // 真实礼物积分

};

/// 提现积分记录状态
typedef NS_ENUM(NSUInteger, GCWithdrawStatus) {
    GCWithdrawStatusNone,
    GCWithdrawStatusUnderApproval = 1, //等待处理(刚发起)
    GCWithdrawStatusPendingPayment = 2, //待打款
    GCWithdrawStatusFailPayment = 10,   //打款失败
    GCWithdrawStatusRefusePayment = 11, //拒绝打款
    GCWithdrawStatusSuccessPayment = 21, //打款成功
};

/// 提现方式
typedef NS_ENUM(NSUInteger, GCWithdrawType) {
    GCWithdrawTypeAliPay = 0,   //支付宝Wa
    GCWithdrawTypeWX = 1,       //微信
    GCWithdrawTypeBankCard = 2, //银行卡
};



@interface QX9_GCPointRecordModel_MY7 : NSObject

@property (nonatomic, assign) BOOL hasNext;
@property (nonatomic, assign) int64_t nextPos;


@property (nonatomic, strong) NSMutableArray <QX9_GCPointRecordItem_MY7 *> * records;


@end

/// 收支记录项
@interface QX9_GCPointRecordItem_MY7 : NSObject

/// 变动类型
@property (nonatomic, assign) GCPointChangeType pt;

/// 变动时间
@property (nonatomic, assign) int64_t time;

///// 变动积分
//@property (nonatomic, assign) int64_t point;
//
///// 当前余额
//@property (nonatomic, assign) int64_t balance;

/// 变动积分
@property (nonatomic, copy) NSString * showPoint;

/// 当前余额
@property (nonatomic, copy) NSString * showBalance;

/// 对方昵称
@property (nonatomic, strong) QX9_GCPointRecordUserInfoModel_MY7 * receiver;

/// 对应id(订单或礼物id)
@property (nonatomic, copy) NSString * recordId;

/// 提现状态
@property (nonatomic, assign) GCWithdrawStatus recordStatus;

@property (nonatomic, assign) int32_t num;

/// 扩展名称(任务名/空投名)
@property (nonatomic, copy) NSString * extName;

//自定义字段时间
@property (nonatomic, copy) NSString * dateString;

@property (nonatomic, copy) NSString * servName;

@end


/// 记录用户
@interface QX9_GCPointRecordUserInfoModel_MY7 : NSObject

@property (nonatomic, assign) int64_t userId;
@property (nonatomic, copy) NSString * nickname; //用户名称
@property (nonatomic, copy) NSString * account; //账号

@end

@interface QX9_GCWithdrawalDetailModel_MY7 : NSObject
//提现状态
@property (nonatomic, assign) GCWithdrawStatus status;
//订单号
@property (nonatomic, copy) NSString *orderNo;
//金额
@property (nonatomic, copy) NSString *price;
//完成时间
@property (nonatomic, assign) int64_t finished;

@end

@interface QX9_GCWithdrawalModel_MY7 : NSObject
//提现方式
@property (nonatomic, assign) GCWithdrawType way;
//提现账号
@property (nonatomic, copy) NSString *account;
//提现详情
@property (nonatomic, strong) QX9_GCWithdrawalDetailModel_MY7 *detail;
@end


NS_ASSUME_NONNULL_END
