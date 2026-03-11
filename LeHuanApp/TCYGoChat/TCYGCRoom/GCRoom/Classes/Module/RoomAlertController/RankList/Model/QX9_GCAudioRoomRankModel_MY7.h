//
//  GCAudioRoomRankModel.h
//  Pods
//
//  Created by HuanZheng on 2022/4/6.
//

#import <Foundation/Foundation.h>
#import "GCDefines_Enum.h"

@class GCUserModel;

/// 语聊房排行榜类型
typedef NS_ENUM(NSUInteger, GCReqAudioRoomRankType) {
    GCReqAudioRoomRankTypeNone,
    GCReqAudioRoomRankTypeSend, //送礼榜
    GCReqAudioRoomRankTypeRecieve,//收礼榜
};


NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCReqAuidoRoomRankModel_MY7 : NSObject
/// 房间id
@property (nonatomic, assign) int64_t roomId;
/// 上次请求位置
@property (nonatomic, assign) int64_t pos;
/// 类型
@property (nonatomic, assign) GCReqAudioRoomRankType type;
@end

@interface QX9_GCAudioRoomRankModel_MY7 : NSObject

/// 用户id
@property (nonatomic, assign) int64_t userId;

/// 昵称
@property (nonatomic, copy) NSString *nickname;

/// 头像
@property (nonatomic, copy) NSString *avatar;

/// 排名
@property (nonatomic, assign) int32_t rank;

/// 金币
@property (nonatomic, assign) int64_t coin;

/// 性别
@property (nonatomic, assign) GCGenderType gender;

/// 年龄
@property (nonatomic, assign) int32_t age;

/// 魅力等级
@property (nonatomic, assign) int32_t charmLevel;

/// 财富等级
@property (nonatomic, assign) int32_t wealthLevel;

/// 贵族id
@property (nonatomic, assign) int32_t nobleId;
@end


@interface GCAudioRoomRankListModel : NSObject

/// 排行列表
@property (nonatomic, copy) NSArray<QX9_GCAudioRoomRankModel_MY7 *> *rankList;

/// 自己的信息
@property (nonatomic, strong) QX9_GCAudioRoomRankModel_MY7 *mine;

/// 自己是否在排名内
@property (nonatomic, assign) BOOL inRank;

/// 下一页位置
@property (nonatomic, assign) int64_t nextPos;

/// 是否还有更多
@property (nonatomic, assign) int64_t hasNext;

@end

@interface GCAudioRoomOnlineListModel : NSObject
/// 用户列表
@property (nonatomic, copy) NSArray<GCUserModel *> *users;
@end

NS_ASSUME_NONNULL_END
