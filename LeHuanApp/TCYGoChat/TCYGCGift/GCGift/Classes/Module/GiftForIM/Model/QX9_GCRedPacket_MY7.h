//
//  GCRedPacket.h
//  GCIM
//
//  Created by xqh on 2022/2/7.
//
// 红包

#import <Foundation/Foundation.h>
#import <GCPublic/GCPublic.h>


@class GCUserModel,GCRedPacketReciver;
@interface QX9_GCRedPacket_MY7 : NSObject

/// id
@property (nonatomic, assign) int64_t rId;
///总金币数
@property (nonatomic, assign) int64_t totalCoinNum;
///剩余金币数
@property (nonatomic, assign) int64_t leftCoinNum;
///总红包数
@property (nonatomic, assign) int64_t totalNum;
///剩余红包数
@property (nonatomic, assign) int64_t leftNum;
///红包状态
@property (nonatomic, assign) GCRedPacketStatus status;
///过期时间
@property (nonatomic, assign) int64_t expireTime;
///创建时间
@property (nonatomic, assign) int64_t createTime;
///更新时间
@property (nonatomic, assign) int64_t updateTime;
/// 发红包的人
@property (nonatomic, strong) GCUserModel *sender;
/// 红包类型
@property (nonatomic, assign) GCRedPacketType type;
/// 附言
@property (nonatomic, copy) NSString *attach;


@end


@interface GCRedPacketInfo : NSObject

@property (nonatomic, strong) QX9_GCRedPacket_MY7 *redPacket;

@property (nonatomic, strong) NSArray <GCRedPacketReciver *>*receivers;

///领取到金额(用来判断是否领过)
@property (nonatomic, assign) int64_t receivedCoinNum;


@end


@interface GCRedPacketReciver : NSObject

@property (nonatomic, strong) GCUserModel *user;

@property (nonatomic, assign) int64_t reciverId;
///领取金额
@property (nonatomic, assign) int64_t coinNum;
///领取时间
@property (nonatomic, assign) int64_t receiveTime;
///最佳
@property (nonatomic, assign) BOOL luck;

@end


@interface GCReciveRedPacketInfo : NSObject

@property (nonatomic, strong) GCRedPacketInfo *info;
///领取到金额
@property (nonatomic, assign) int64_t receivedCoinNum;
///领取成功
@property (nonatomic, assign) BOOL success;

@end
