//
//  GCCoinRecordModel.h
//  GCMine
//
//  Created by Yufei on 2022/2/8.
//
// 金币记录  收支记录

#import <Foundation/Foundation.h>
#import <GCPublic/GCPublic.h>
@class GCCoinRecordItem;
@class GCRecordUserInfoModel;

///金币变动类型
typedef NS_ENUM(NSInteger,GCCoinChangeType)
{
    GCCoinChangeType_none=0,
    GCCoinChangeType_recharge=1,  // 充值 增加
    GCCoinChangeType_nobleGive=3,  // 购买贵族赠送 增加
    
    GCCoinChangeType_task=4,  // 完成任务 增加
    
    GCCoinChangeType_getRedEnvelope=5,  // 领取红包 增加
    
    GCCoinChangeType_redEnvelopeRefund=6,  // 红包退款 增加
    
    GCCoinChangeType_airdropRefund=7,  // 空头退款 增加
    
    GCCoinChangeType_msgRefund=18,  // 回复消息退款 增加
    
    GCCoinChangeType_sysGive=19,  // 系统赠送
    
    GCCoinChangeType_like = 20, //搭讪 减少
    
    GCCoinChangeType_giveSingleGift=8,  // 单聊送礼 减少
    
    GCCoinChangeType_giveGroupGift=9,  // 群聊发礼物  减少
    
    GCCoinChangeType_sendMsg=10,  // 发消息 减少
    
    GCCoinChangeType_voice=11,  // 语音 减少
    
    GCCoinChangeType_video=12,  // 视频 减少
    
    GCCoinChangeType_groupTopMsg=13,  // 群聊发置顶消息 减少
    
    GCCoinChangeType_groupRedEnvelope=14,  // 群聊发红包 减少
    
    GCCoinChangeType_groupAirdrop=15,  // 群聊发空投 减少
    
    GCCoinChangeType_guard=16,  // 一键购买守护 减少
    
    GCCoinChangeType_singleRedEnvelope=17,  // 私聊红包 减少
    
    GCCoinChangeType_point2Coin = 21, //积分兑换成金币 增加
    
    GCCoinChangeType_activity = 22, //参与活动 减少
    
    GCCoinChangeType_energyGift = 23, // 添加合成能量礼物 减少
    
    GCCoinChangeType_receiveJoinFamilyRedPack = 24, //领取加入家族红包
    
    GCCoinChangeType_fullJoinFamilyRedPack = 25,   //投入加入家族红包
    GCCoinChangeType_audioRoomSendGift = 26,   //语聊房送礼
    GCCoinChangeType_playRoomAuction = 27,     //拍拍送礼

    GCCoinChangeType_wct_giveWishGift = 28,// 送出心愿礼物扣金币
    GCCoinChangeType_wct_refundWishGift = 29, // 退回心愿礼物增加金币
    GCCoinChangeType_wct_giveRealGift = 30, // 送出真实礼物扣金币
    //没有31
    GCCoinChangeType_wct_manualReduce = 32,// 人工扣除,文案只展示 extName,  是绿色 扣除类型
    GCCoinChangeType_wct_manualInsert = 33,// 人工发放,文案只展示 extName,  是红色 增加类型
};



NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCCoinRecordModel_MY7 : NSObject

@property (nonatomic, assign) BOOL hasNext;
@property (nonatomic, assign) int64_t nextPos;


@property (nonatomic, strong) NSMutableArray <GCCoinRecordItem *> * records;


@end

/// 收支记录项
@interface GCCoinRecordItem : NSObject

/// 变动类型
@property (nonatomic, assign) GCCoinChangeType ct;

/// 变动时间
@property (nonatomic, assign) int64_t time;

/// 变动金币
@property (nonatomic, assign) int64_t coin;

/// 金币
@property (nonatomic, assign) int64_t coin2;

/// 金币余额
@property (nonatomic, assign) int64_t coinBl;

/// 非氪金币
@property (nonatomic, assign) int64_t fakeCoin;

/// 非氪金币余额
@property (nonatomic, assign) int64_t fakeCoinBl;


/// 变动余额
@property (nonatomic, assign) int64_t balance;

/// 对方昵称
@property (nonatomic, strong) GCRecordUserInfoModel * receiver;

/// 对应id(订单或礼物id)
@property (nonatomic, copy) NSString * recordId;

/// 音视频通话时长（分钟）
@property (nonatomic, assign) int32_t num;

/// 扩展名称(任务名/空投名)
@property (nonatomic, copy) NSString * extName;

//自定义字段时间
@property (nonatomic, copy) NSString * dateString;

@end


/// 记录用户
@interface GCRecordUserInfoModel : NSObject

@property (nonatomic, assign) int64_t userId;
@property (nonatomic, copy) NSString * nickname; //用户名称
@property (nonatomic, copy) NSString * account; //账号

@end

NS_ASSUME_NONNULL_END
