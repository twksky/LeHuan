//
//  GCRtcEngine.h
//  GCRtc
//
//  Created by alfie on 2022/1/29.
//
//  音视频通话引擎类
//  对第三方SDK的封装，防止后期更换SDK实现

#import <Foundation/Foundation.h>

@class QX9_GCRtcEngine_MY7, AgoraRtcEngineKit;

/// 角色
typedef NS_ENUM(NSUInteger, GCRtcRole) {
    GCRtcRoleBroadcaster = 1, ///< 主播
    GCRtcRoleAudience    = 2, ///< 观众
};


/// 场景类型
typedef NS_ENUM(NSUInteger, GCRtcEngineType) {
    GCRtcEngineTypeCall, ///< 音视频通话，音视频速配
    GCRtcEngineTypeAudioRoom, ///< 语聊房
    GCRtcEngineTypeBeauty, ///< 美颜
};

/// 音视频场景模式，不同模式有不同的引擎配置
typedef NS_ENUM(NSUInteger, GCRtcEngineMode) {
    GCRtcEngineModeNone, ///< 释放引擎
    GCRtcEngineModeAudioCall, ///< 语音通话、速配
    GCRtcEngineModeVideoCall, ///< 视频通话、速配
    GCRtcEngineModeAudioRoom, ///< 语聊房
    GCRtcEngineModeBeauty,    ///< 美颜
};


@protocol GCRtcEngineDelegate <NSObject>

/*!
 * @brief 本地加入房间的回调事件
 *
 * @param engine 音视频引擎
 * @param roomId    房间号
 * @param error     NSError实例，加入房间失败时返回错误，如果为空则代表加入房间成功
 */
- (void)rtcEngine:(QX9_GCRtcEngine_MY7 *)engine didReceivedLocalJoinRoom:(NSString *)roomId error:(NSError *)error;

/*!
 * @brief 自己掉线的回调
 *
 * @param engine 音视频引擎
 * @param reason 掉线原因
 */
- (void)rtcEngine:(QX9_GCRtcEngine_MY7 *)engine didReceivedLocalOffline:(int)reason;

/*!
 * @brief 其他用户掉线的回调
 *
 * @param engine 音视频引擎
 * @param userId 用户Id
 * @param reason 掉线原因
 */
- (void)rtcEngine:(QX9_GCRtcEngine_MY7 *)engine didReceivedRemoteOffline:(int64_t)userId reason:(int)reason;

/*!
 * @brief 自己的网络质量变化回调
 *
 * @param engine 音视频引擎
 * @param good   网络是否良好
 */
- (void)rtcEngine:(QX9_GCRtcEngine_MY7 *)engine didReceivedLocalNetworkQuality:(BOOL)good;

/*!
 * @brief 对方的网络质量变化回调
 *
 * @param engine 音视频引擎
 * @param userId 用户Id
 * @param good   网络是否良好
 */
- (void)rtcEngine:(QX9_GCRtcEngine_MY7 *)engine didReceivedRemoteNetworkQuality:(int64_t)userId good:(BOOL)good;

/*!
 *  @brief 拿到远端对象的第一帧画面的回调
 *
 *  @param engine 音视频引擎
 */
- (void)remoteFirstVideoFrameDecodedOnRtcEngine:(QX9_GCRtcEngine_MY7 *)engine;

/*!
 * @brief 对方打开关闭摄像头回调
 *
 * @param engine 音视频引擎
 * @param videoEnable 是否打开视频
 */
- (void)rtcEngine:(QX9_GCRtcEngine_MY7 *)engine didReceivedRemoteVideoStateChange:(int64_t)userId videoEnable:(BOOL)videoEnable;

/*!
 * @brief 用户说话状态变化的回调
 *
 * @param engine 音视频引擎
 * @param isSpeaking 是否正在说话
 * @param userId 用户Id，userId为0则代表自己
 */
- (void)rtcEngine:(QX9_GCRtcEngine_MY7 *)engine didUpdateSpeakStatus:(BOOL)isSpeaking fromUser:(int64_t)userId;

/*!
 * @brief Token即将过期回调（声网为30秒后过期）
 * @note  在这个方法获取新的Token并调用刷新Token的方法
 *
 * @param engine 音视频引擎
 * @param token 即将过期的Token
 */
- (void)rtcEngine:(QX9_GCRtcEngine_MY7 *)engine tokenWillExpire:(NSString *)token;

/*!
 * @brief Token已过期回调
 * @note  在这个方法获取新的Token并重新加入频道
 *
 * @param engine 音视频引擎
 */
- (void)tokenDidExpiredOnRtcEngine:(QX9_GCRtcEngine_MY7 *)engine;

@end


@interface QX9_GCRtcEngine_MY7 : NSObject

/// 单例
+ (instancetype)shareEngine;

/** 模式 */
@property (nonatomic, assign) GCRtcEngineMode mode;

/** 本地视图 */
@property (nonatomic, weak) UIView            *localView;

/** 远端视图 */
@property (nonatomic, weak) UIView            *remoteView;

/** 代理 */
@property (nonatomic, weak) id <GCRtcEngineDelegate> delegate;

/// 构造方法
+ (instancetype)engineWithType:(GCRtcEngineType)type;

/// 销毁
- (void)destroy;

/// 声网引擎
- (AgoraRtcEngineKit *)agoraKit;

/// 启用本地预览视图
- (void)startLocalView:(UIView *)localView;

- (void)startLocalView_old:(UIView *)localView;


/// 停止本地预览
- (void)stopLocalView;

/// 停止本地预览
+ (void)stopLocalView;

/// 加入房间
- (void)joinRoom:(NSString *)roomId token:(NSString *)token userId:(int64_t)userId remoteView:(UIView *)remoteView;

/// 离开房间
- (void)leaveRoom;

/// 切换摄像头（前置后置），返回操作是否成功
- (BOOL)switchCamera;

/// 本地摄像头开关，返回操作是否成功
- (BOOL)enableCamera:(BOOL)enable;

/// 扬声器开关，返回操作是否成功
- (BOOL)enableSpeaker:(BOOL)enable;

/// 本地麦克风开关，返回操作是否成功
- (BOOL)enableMicrophone:(BOOL)enable;

/// 设置角色
- (BOOL)setRole:(GCRtcRole)role;

/// 刷新Token
- (void)renewToken:(NSString *)token;

@property (nonatomic, copy) void(^endCallHandler)(void);

@end


