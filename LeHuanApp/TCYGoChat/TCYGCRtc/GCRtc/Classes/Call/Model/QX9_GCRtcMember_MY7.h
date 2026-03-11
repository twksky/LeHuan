//
//  GCRtcMember.h
//  GCRtc
//
//  Created by alfie on 2022/2/23.
//
//  音视频通话 成员模型

#import <Foundation/Foundation.h>
#import <GCPublic/GCUserModel.h>
#import <GCPublic/GCVideoRecommendModel.h>

@interface QX9_GCRtcMember_MY7 : NSObject

/** 用户信息 */
@property (nonatomic, strong) GCUserModel  *user;

/** 是否呼叫方，音视频发起方 */
@property (nonatomic, assign) BOOL         isCaller;

/** 是否挂断方，主动结束通话 */
@property (nonatomic, assign) BOOL         isEndder;

/** 通话结束原因 */
@property (nonatomic, assign) GCRtcEvent   endReason;

/** 是否已加入房间 */
@property (nonatomic, assign) BOOL         isJoinRoom;

/** 是否使用扬声器，默认NO */
@property (nonatomic, assign) BOOL         speakerEnable;

/** 是否打开麦克风，默认YES */
@property (nonatomic, assign) BOOL         microphoneEnable;

/** 是否打开摄像头，默认YES */
@property (nonatomic, assign) BOOL         cameraEnable;

/** 是否使用前置摄像头 */
@property (nonatomic, assign) BOOL         isFrontCamera;


/** 是否看对方,只有女性用户才有 NO:默认看对方     Yes :不看对方 */

@property (nonatomic, assign) BOOL         isLookOther;

/** 是否开启美颜  默认开启 */
@property (nonatomic, assign) BOOL         noBeautyEnable;


//@property (nonatomic, assign) BOOL         noBeautyEnable;

/** 对方视频信息 */
@property (nonatomic, strong) GCRecommendApplyModel *video;

/** 对应的视频播放模型 */
@property (nonatomic, strong) AFBrowserVideoItem   *browserItem;





@end



