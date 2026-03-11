//
//  GCRtcModuleService.h
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//
//  音视频模块组件服务

#import <Foundation/Foundation.h>
#import <MWAssets/MWAssets.h>
#import "GCDefines_Enum.h"
#import "GCApi.h"

@class GCMessage, GCRtcInfo, AgoraBeautyOptions;
@class FUBeauty, FUMakeup;

@interface GCRtcModuleService : NSObject <MWAssetsProtocol>

/// 初始化音视频
+ (void)initRtc;

/// 发起单聊音视频通话
+ (void)startCallWithType:(GCCallType)callType remoteUserId:(int64_t)remoteUserId entrance:(GCRtcEntrance)entrance rtcInfo:(GCRtcInfo *)rtcInfo completion:(MWResponseBlock)completion;

/// 发起语音速配
+ (void)startAudioMatch;

/// 如果当前正在通话，则结束通话
+ (void)endCall;

/// 发起视频速配
+ (void)startVideoMatch;

/// 获取正在通话的类型，如果没有在通话，返回 GCCallTypeNone
+ (GCCallType)callType;

/// 获取正在通话的类型是否为语音类型（语音通话/语音能量通话/语音速配）
+ (BOOL)isAudioCallType;

/// 获取通话状态
+ (GCCallStatus)callStatus;

/// 获取当前通话控制器是否为全屏状态，如果为浮窗或者没有在通话，则返回false
+ (BOOL)isCallVcFullScreen;

/*!
 * @brief 返回是否正在通话
 *
 * @param shouldTip 如果正在通话，是否toast提示
 */
+ (BOOL)tipRtcIfHasCall:(BOOL)shouldTip;

/// 获取正在通话的对象Id，如果没有在通话，返回0
+ (int64_t)remoteId;

/// 收到音视频消息处理
+ (BOOL)didReceivedRtcMessage:(GCMessage *)msg isOffline:(BOOL)isOffline;

/// 如果正在通话且控制器处于全屏状态，将控制器收起到浮窗
+ (void)animateCallVcToFloatView;

/// window添加了子视图，需要将浮窗重新添加到最前，避免被遮挡
+ (void)windowDidAddSubView:(UIView *)view;

/*!
 * @brief 更新美颜设置
 *
 * @param index 要更新的index（用户自定义的美颜设置)
 * @param beautyOptions 更新的设置，如果为nil，则重置为默认设置
 * @return 返回更新后的设置
 */
+ (AgoraBeautyOptions *)updateBeautyOptions:(NSInteger)index beautyOptions:(AgoraBeautyOptions *)beautyOptions;

/// 获取默认的美颜设置
+ (NSMutableArray <AgoraBeautyOptions *> *)defaultBeautyOptions;

/// 获取美颜设置控制器
+ (UIViewController *)getBeautySettingViewController;

/// 更新相芯的美颜参数
+ (void)updateBeauty:(FUBeauty *)beauty makeup:(FUMakeup *)makeup;

@end


