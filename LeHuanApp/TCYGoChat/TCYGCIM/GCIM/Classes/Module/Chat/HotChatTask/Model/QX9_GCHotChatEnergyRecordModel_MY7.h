//
//  GCHotChatEnergyRecordModel.h
//  GCIM
//
//  Created by pst on 2022/4/15.
//
//  能量记录model
#import <Foundation/Foundation.h>
#import <GCPublic/GCPublic.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHotChatEnergyRecordModel_MY7 : NSObject

/** 能量变动类型 */
@property (nonatomic, assign) GCEnergyChangeType energyChangeType;
/** 对方id */
@property (nonatomic, assign) int64_t targetId;
/** 账号id */
@property (nonatomic, copy) NSString *targetAccount;

/** 对方昵称 */
@property(nonatomic, copy) NSString *targetNickname;
/** 能量数值 */
@property (nonatomic, assign) int64_t energy;
/** 使用时间 */
@property (nonatomic, assign) int64_t creatTime;
/** 语音视频时长 */
@property (nonatomic, assign) int64_t duration;


@end

@interface GCHotChatEnergyRecordListModel : NSObject

// 列表
@property (nonatomic, strong) NSMutableArray<QX9_GCHotChatEnergyRecordModel_MY7 *> *energyRecord;
/** 是否有下一页*/
@property (nonatomic, assign) BOOL hasNext;
/** 下一个偏移量 */
@property (nonatomic, assign) int64_t nextPos;
@end

NS_ASSUME_NONNULL_END
