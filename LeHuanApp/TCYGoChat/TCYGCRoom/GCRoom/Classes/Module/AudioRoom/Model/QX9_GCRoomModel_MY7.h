//
//  GCRoomModel.h
//  GCRoom
//
//  Created by alfie on 2022/4/20.
//
//  房间模型

#import <Foundation/Foundation.h>
#import <GCPublic/GCDefines_Enum.h>
#import <GCPublic/GCUserModel.h>
#import "QX9_GCRoomMember_MY7.h"
#import "GCRoomTopThreeRankModel.h"

@class QX9_GCRoomModel_MY7, GCRoomChannelModel;

#pragma mark - 🌺🌺房间列表模型
@interface QX9_GCRoomListModel_MY7 : NSObject

/** 房间列表 */
@property (nonatomic, strong) NSMutableArray <QX9_GCRoomModel_MY7 *> *roomList;

/** 下一页Pos */
@property (nonatomic, assign) NSInteger       nextPos;

/** 是否有下一页 */
@property (nonatomic, assign) BOOL            hasNext;

///全部数量
@property (nonatomic, assign) int32_t total;

@end



#pragma mark - 🌺🌺房间模型
@interface QX9_GCRoomModel_MY7 : NSObject

/** 房间模式 */
@property (nonatomic, assign) GCRoomMode mode;

/** 房间Id */
@property (nonatomic, assign) int64_t    roomId;

/** 房间对应的家族Id */
@property (nonatomic, assign) int64_t    familyId;

/** 房间状态 */
@property (nonatomic, assign) GCRoomStatus status;

/** 语聊房加入权限 */
@property (nonatomic, assign) GCRoomPermission permission;

/** 语聊房上麦权限 */
@property (nonatomic, assign) GCRoomMicPermission micPermission;

/** 拍拍房状态 */
@property (nonatomic, assign) GCRoomAuctionStatus auctionStatus;

/** 相亲房状态 */
@property (nonatomic, assign) GCRoomMatchMakingStatus matchMakingStatus;

/** 房主Id */
@property (nonatomic, assign) int64_t      ownerId;

/** 房间名称 */
@property (nonatomic, copy) NSString       *name;

/** 房间封面图片，暂时以房主头像做封面，使用RoomVm获取真正展示的封面 */
@property (nonatomic, copy) NSString       *coverUrl;

/** 房间背景图片Id (索引：0开始，取本地图片) */
@property (nonatomic, assign) int64_t      backgroundImageId;

/** 房间公告 */
@property (nonatomic, copy) NSString       *announcement;

/** 官方公告 */
@property (nonatomic, copy) NSString       *systemTip;

/** 房间热度 */
@property (nonatomic, assign) int64_t      hot;

/** 房间在线成员人数 */
//@property (nonatomic, assign) int64_t      memberCount;

/** 麦上成员头像 */
@property (nonatomic, strong) NSArray <NSString *> *onMicAvatars;

/*!
 *  @brief 麦上成员信息
 *
 *  @discussion
 *  用于首次解析服务端返回数据，解析成功后会转化成RoomViewModel的成员数组和麦位数组
 *  此数据不会实时更新，业务逻辑要获取最新麦上成员和麦位数据，请使用 RoomViewModel的数据
 */
@property (nonatomic, strong) NSMutableArray <QX9_GCRoomMember_MY7 *> *onMicMembers;

/** 排行榜前三数据 */
@property (nonatomic, strong) GCRoomTopThreeRankModel *rankInfos;

/// 是否已配对成功环节（心动公布或心动约会)
- (BOOL)isMatched;

@end


#pragma mark - 🌺🌺声网房间模型
@interface GCRoomChannelModel : NSObject

/** 声网token */
@property (nonatomic, copy) NSString            *token;

/** 房间名称 */
@property (nonatomic, copy) NSString            *channelName;

/** 声网用户Id */
@property (nonatomic, assign) int64_t           uid;

@end


#pragma mark - 🌺🌺检查当前所在房间模型
@interface GCCurrentRoomInfo : NSObject

/** 房间Id */
@property (nonatomic, assign) int64_t    roomId;

/** 房主Id */
@property (nonatomic, assign) int64_t    ownerId;

/** 自己所在麦位Id */
@property (nonatomic, assign) int64_t    micId;

/** 所在房间类型 */
@property (nonatomic, assign) GCRoomType type;

- (BOOL)isSameRoomMode:(GCRoomMode)roomMode; 

@end
