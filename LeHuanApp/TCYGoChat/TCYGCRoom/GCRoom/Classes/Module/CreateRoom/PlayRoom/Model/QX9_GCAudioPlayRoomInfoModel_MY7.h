//
//  GCAudioPlayRoomInfoModel.h
//  GCRoom
//
//  Created by pst on 2022/6/22.
//
//  娱乐房房间信息model
#import <Foundation/Foundation.h>
#import <GCPublic/GCPublic.h>
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAudioPlayRoomInfoModel_MY7 : NSObject
/* 房间id */
@property (nonatomic, assign) int64_t roomId;
/* 房间类型 */
@property (nonatomic, assign)GCRoomMode type;
/* 房间名 */
@property(nonatomic,strong)NSString *name;
/* 公告 */
@property(nonatomic,strong)NSString *announcement;
/* 房主id */
@property (nonatomic, assign) int64_t ownerId;
/* 房间状态 */
@property (nonatomic, assign)GCRoomStatus status;
/* 加入权限 */
@property (nonatomic, assign)GCRoomPermission joinPerm;
/* 麦位权限 */
@property (nonatomic, assign)GCRoomMicPermission micPerm;
/* createTime */
@property (nonatomic, assign) int64_t createTime;
/* 热度值 */
@property (nonatomic, assign) int64_t hot;
/* 用户信息 */
@property(nonatomic,strong)GCUserModel *owner;

@end


@interface GCAudioPlayRoomDataInfoModel : NSObject
/* 外层 */
@property(nonatomic,strong)QX9_GCAudioPlayRoomInfoModel_MY7 *info;

@end
NS_ASSUME_NONNULL_END
