//
//  QX9_GCUserActiveStatics_MY7.h
//  GCPublic
//
//  Created by Apple on 2024/2/20.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCUserActiveStatics_MY7 : NSObject

// 私信接收总次数
@property (nonatomic, assign)int32_t chatAcceptNum;

//// 私信有效回复次数
@property (nonatomic, assign)int32_t chatTakeValid;

/// 私信正常回复次数
@property (nonatomic, assign)int32_t chatTakeReply;

///私信发送总次数
@property (nonatomic, assign)int32_t chatSendCount;

/// 私信有效被回复次数
@property (nonatomic, assign)int32_t chatBeenValid;


// 搭讪接收总次数
@property (nonatomic, assign)int32_t likeAcceptNum;

// 搭讪有效回复次数
@property (nonatomic, assign)int32_t likeTakeValid;

// 搭讪正常回复次数
@property (nonatomic, assign)int32_t likeTakeReply;

// 搭讪发送总次数
@property (nonatomic, assign)int32_t likeSendCount;

// 搭讪有效被回复次数
@property (nonatomic, assign)int32_t likeBeenValid;

//搭讪有效被回复次数
@property (nonatomic, assign)int32_t likeBeenReply;


/// 收到爱神推送主动回复率
// 爱神接收总次数
@property (nonatomic, assign)int32_t loveAcceptNum;

//// 爱神有效回复次数
@property (nonatomic, assign)int32_t loveTakeValid;

///爱神正常回复次数
@property (nonatomic, assign)int32_t loveTakeReply;

///爱神发送总次数
@property (nonatomic, assign)int32_t loveSendCount;

/// 爱神有效被回复次数
@property (nonatomic, assign)int32_t loveBeenValid;

///// 爱神有效被回复次数
@property (nonatomic, assign)int32_t loveBeenReply;


/// // 拨打视频接通率
///  视频拨打次数
@property (nonatomic, assign)int32_t videoCallNum;

// 视频被接通次数
@property (nonatomic, assign)int32_t videoCallSucc;

// 视频收到次数
@property (nonatomic, assign)int32_t videoBeenNum;

// 视频接通次数
@property (nonatomic, assign)int32_t videoBeenSucc;


/// // 拨打语音接通率
///  // 语音拨打次数
@property (nonatomic, assign)int32_t audioCallNum;

// // 语音被接通次数
@property (nonatomic, assign)int32_t audioCallSucc;

// 语音收到次数
@property (nonatomic, assign)int32_t audioBeenNum;

//语音接通次数
@property (nonatomic, assign)int32_t audioBeenSucc;

//视频通话时长
@property (nonatomic, assign)int32_t videoCallDuration;

//语音通话时长
@property (nonatomic, assign)int32_t audioCallDuration;


// 在线时长
@property (nonatomic, assign)int32_t onlineDuration;
@end

NS_ASSUME_NONNULL_END
