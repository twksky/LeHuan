//
//  GCRtcChannelModel.h
//  GCRtc
//
//  Created by alfie on 2022/2/21.
//
//  音视频房间信息

#import <Foundation/Foundation.h>

@interface QX9_GCRtcChannelModel_MY7 : NSObject

/** 房间名称 */
@property (nonatomic, copy) NSString            *roomId;

/** 通话Id */
@property (nonatomic, assign) int64_t           rtcId;

/** 自己的token */
@property (nonatomic, copy) NSString            *token;

/** 单聊通话，对方的token */
@property (nonatomic, copy) NSString            *remoteToken;

/** 自己的Id */
//@property (nonatomic, assign) int64_t           uid;

/** 对方的Id */
//@property (nonatomic, assign) int64_t           remoteId;

@end



