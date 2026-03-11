//
//  GCAirdropDetailModel.h
//  AFBrowser-AFBrowser
//
//  Created by pst on 2022/3/25.
//

#import <Foundation/Foundation.h>
#import <GCPublic/GCPublic.h>
@class GCAirdropItem;
NS_ASSUME_NONNULL_BEGIN

// 领取记录
@interface QX9_GCAirdropDetailRecordModel_MY7 : NSObject

@property (nonatomic, assign) int64_t recordId;
@property (nonatomic, assign) int64_t airdropId;
@property (nonatomic, assign) int64_t userId;//发空投人id
@property (nonatomic, assign) int64_t targetId;//
@property (nonatomic, assign) int64_t totalCoinNum;// 总金币数
@property (nonatomic, assign) int64_t leftCoinNum;// 剩余金币数

@property (nonatomic, assign) int32_t totalNum; //总红包数
@property (nonatomic, assign) int32_t leftNum; //剩余红包数
// AirdropRecordStatus
@property (nonatomic, assign) GCAirdropRecordStatus status; //状态

@property (nonatomic, assign) int64_t startTime;//空投开始时间
@property (nonatomic, assign) int64_t expireTime;//过期时间
@property (nonatomic, assign) int64_t createTime;//
@property (nonatomic, assign) int64_t updateTime;//

@property(nonatomic,strong)GCUserModel *sender;// 用户信息

@end

// 领取人
@interface QX9_GCAirdropDetailReceiversModel_MY7 : NSObject

@property(nonatomic,strong)GCUserModel *user;//
@property (nonatomic, assign) int64_t giftId;// 礼物id
@property (nonatomic, assign) int64_t timestamp;// 领取时间戳

@end

@interface QX9_GCAirdropDetailModel_MY7 : NSObject
/* 空投项 */
@property(nonatomic,strong)GCAirdropItem *info;
/* 领取记录 */
@property(nonatomic,strong)QX9_GCAirdropDetailRecordModel_MY7 *record;

@property (nonatomic, strong) NSArray <QX9_GCAirdropDetailReceiversModel_MY7 *> * receivers; //领取人


@end

NS_ASSUME_NONNULL_END
