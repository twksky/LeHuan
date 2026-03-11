//
//  GCMatchMakingModel.h
//  GCRoom
//
//  Created by alfie on 2022/6/27.
//
//  相亲房信息模型
//  仅用于服务端数据转化，请求数据后会将数据同步到GCRoomMember中

#import <Foundation/Foundation.h>

@class GCMatchMakingInfoModel;

@interface QX9_GCMatchMakingModel_MY7 : NSObject

/** 配对信息，这里的数据是有几个用户选择就传几个，互相选择的情况会产生两条数据 */
@property (nonatomic, strong) NSArray <GCMatchMakingInfoModel *>  *infos;

/** 心动公布播放动画的过期时间 */
@property (nonatomic, assign) int64_t            animationTime;

@end


@interface GCMatchMakingInfoModel : NSObject

/** 用户Id */
@property (nonatomic, assign) int64_t            userId;

/** 选择的用户Id */
@property (nonatomic, assign) int64_t            targetId;

/** 是否配对成功，只在心动约会的情况下为true */
@property (nonatomic, assign) BOOL               success;

@end



