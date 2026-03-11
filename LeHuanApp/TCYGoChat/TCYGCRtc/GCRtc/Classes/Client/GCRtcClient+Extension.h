//
//  GCRtcClient+Extension.h
//  GCRtc
//
//  Created by alfie on 2022/2/23.
//
//  GCRtcClient扩展
//  GCRtcClient中不想暴露给外部的方法和属性，同时分类又需要依赖的方法，在这里进行声明和实现

#import "GCRtcClient.h"
#import <AFModule/AFTimer.h>
#import <GCPublic/QX9_GCRtcEngine_MY7.h>
#import "QX9_GCRtcPlayer_MY7.h"
#import "QX9_GCRtcViewModel_MY7.h"
#import "QX9_GCCallViewController_MY7.h"
#import "QX9_GCRtcMatchViewController_MY7.h"

typedef void (^GCRequestPermissionBlock)(BOOL granted, BOOL open);

static NSTimeInterval NoReplyToastInterval = 20.f; // 对方无应答提示的时间
static NSTimeInterval ReplyTimeoutInterval = 60.f; // 对方无应答的超时时间 60s
static NSTimeInterval ConnectTimeoutInterval = 60.f; // 连接的超时时间 60s
static NSTimeInterval PingTimeinterval = 9.f; // 心跳的时间间隔 9s，服务端20s没收到Ping就挂断

@interface GCRtcClient () {
    AFTimer *_timer;
    NSMutableArray *_msgs;
}

/** 音视频引擎 */
@property (nonatomic, strong) QX9_GCRtcEngine_MY7    *engine;

/** 通话时长定时器 */
@property (nonatomic, strong) AFTimer        *timer;



/** 铃声播放器 */
@property (nonatomic, strong) QX9_GCRtcPlayer_MY7    *player;

/** 通话控制器 */
@property (nonatomic, strong) QX9_GCCallViewController_MY7   *callVc;

/** 音视频速配控制器 */
@property (nonatomic, weak) QX9_GCRtcMatchViewController_MY7 *matchVc;

/** 请求权限回调 */
@property (nonatomic, copy) GCRequestPermissionBlock requestPermissionBlock;

/** ViewModel */
@property (nonatomic, strong) QX9_GCRtcViewModel_MY7 *vm;

/** 保存消息队列（如果正在拉取离线，则所有消息都进入队列，等待离线拉取结束再统一处理） */
@property (nonatomic, strong) NSMutableArray <GCMessage *> *msgs;

/// 发起通话
- (void)startCall:(QX9_GCRtcViewModel_MY7 *)vm completion:(MWResponseBlock)completion;

/// 弹出通话控制器
- (void)showCallVc;

/// 双方都加入房间成功，开始通话
- (void)joinedRoomSuccess;

/// 结束通话
- (void)endCall:(GCRtcEvent)event isEndder:(BOOL)isEndder;

/// Toast
- (void)toastMsg:(NSString *)message priority:(MWToastPriority)priority;

- (void)startMatchCallVc:(QX9_GCRtcViewModel_MY7 *)vm completion:(MWResponseBlock)completion;



- (void)endCallMatchFake;

@end


