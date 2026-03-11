//
//  GCRoomMicModel.h
//  GCRoom
//
//  Created by alfie on 2022/4/20.
//
//  房间麦位模型

#import <Foundation/Foundation.h>
#import "QX9_GCRoomMember_MY7.h"

@class QX9_GCMatchMakingMicModel_MY7;

/// 麦位状态
typedef NS_ENUM(NSUInteger, GCMicStatus) {
    GCMicStatusOff, ///< 下麦
    GCMicStatusUnmute, ///< 开麦，未静音
    GCMicStatusMute, ///< 闭麦，静音
};

@interface GCRoomMicModel : NSObject

/** 麦位Id  -1:主持人。-2:嘉宾*/
@property (nonatomic, assign) int64_t         micId;

/** 房间Id */
@property (nonatomic, assign) int64_t         roomId;

/** 是否上锁 */
@property (nonatomic, assign) BOOL            isLock;

/** 是否静音 */
@property (nonatomic, assign) BOOL            isMute;

/** 是否正在说话 (存在多线程读写，使用atomic) */
@property (atomic, assign) BOOL               isSpeaking;

/** 麦位状态 */
@property (nonatomic, assign) GCMicStatus     status;

/** 麦上成员Id */
@property (nonatomic, assign) int64_t         memberId;

/** 麦上成员角色 */
@property (nonatomic, assign) GCFamilyRoomRole memberRole;

/** 麦上对应的成员信息 */
@property (nonatomic, strong) QX9_GCRoomMember_MY7    *member;

/** 相亲房中该麦位心动选择的麦位 */
@property (nonatomic, weak) GCRoomMicModel    *matchMic;

/** 相亲房-心动约会中该麦位所属的配对麦位模型 */
@property (nonatomic, weak) QX9_GCMatchMakingMicModel_MY7 *datingMicModel;

/** 记录相亲房-心动约会环节中的心动值排名 */
@property (nonatomic, assign) int             heartRank;

/** 相亲房心动选择环节中，点击选择按钮后，用于KVO刷新 */
@property (nonatomic, assign) BOOL     updateMatchMakingMicSelectedBtn;


/// 构造默认麦位数据
+ (instancetype)modelWithMicId:(int64_t)micId;

/// 设置是否在说话状态（这里修改的是成员变量，不触发KVO）
- (void)setSpeaking:(BOOL)speaking;

///// 更新麦位数据
//- (void)updateFromMic:(GCRoomMicModel *)mic;

/// 用户下麦，重置麦位数据
- (void)resetOffMic;

@end



