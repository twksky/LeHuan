//
//  GCRtcModuleService+Extension.m
//  GCRtc
//
//  Created by alfie on 2022/2/21.
//

#import "GCRtcModuleService+Extension.h"
#import <AgoraRtcKit/AgoraRtcEngineKit.h>
#import <GCPublic/GCDataSource.h>
#import "GCRtcClient+Message.h"
#import "GCRtcClient+Extension.h"
#import "GCRtcClient+Match.h"
//#import "GCBeautySettingViewController.h"
#import "GCFUBeautySettingViewController.h"
//#import "GCFUBeautySettingViewController.h"
//#import "QX9_GCTiUiBeautySettingViewController_MY7.h"
//#import <GCPublic/FUManager.h>
#import <GCPublic/QX9_GCDataUtils_MY7.h>
#import <GCPublic/FUManager.h>

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

@implementation TCYGCRtcModuleService (Extension)

/// 获取美颜设置控制器
+ (UIViewController *)getBeautySettingViewController {
   // return GCBeautySettingViewController.new;
    return GCFUBeautySettingViewController.new;
//    return QX9_GCTiUiBeautySettingViewController_MY7.new;
}

/// 初始化音视频
+ (void)initRtc {
    [GCRtcClient defaultClient];
}

/// 获取当前通话控制器是否为全屏状态，如果为浮窗或者没有在通话，则返回false
+ (BOOL)isCallVcFullScreen {
    return GCRtcClient.defaultClient.isCallVcFullScreen;
}

/// 如果正在通话且控制器处于全屏状态，将控制器收起到浮窗
+ (void)animateCallVcToFloatView {
    [GCRtcClient.defaultClient animateCallVcToFloatView];
}


/// 更新相芯的美颜参数
/// 适配模拟器使用 beauty类型改为id 实际类型为 FUBeauty
/// 适配模拟器使用 makeup类型改为id 实际类型为 FUMakeup
+ (void)updateBeauty:(id)beauty makeup:(id)makeup {
    [FUManager.shareManager updateBeauty:beauty makeup:makeup];
}
/// 更新相芯的美颜参数
//+ (void)updateBeauty:(FUBeauty *)beauty makeup:(FUMakeup *)makeup {
//    [FUManager.shareManager updateBeauty:beauty makeup:makeup];
//}

#pragma mark - 声网美颜设置
/// 构造美颜设置
AgoraBeautyOptions * makeBeautyOptions(float lightening, float smoothness, float redness, float sharpness) {
    AgoraBeautyOptions *option = AgoraBeautyOptions.new;
    option.smoothnessLevel = smoothness;
    option.lighteningLevel = lightening;
    option.rednessLevel = redness;
    option.sharpnessLevel = sharpness;
    return option;
}

/// 根据Index构造美颜设置
AgoraBeautyOptions * makeBeautyOptionsWithIndex(NSInteger index) {
    switch (index) {
        case 1: return makeBeautyOptions(0.8, 0.6, 0.2, 0.3);
        case 2: return makeBeautyOptions(1.0, 0.5, 0.2, 0.3);
        case 3: return makeBeautyOptions(0.7, 0.4, 0.4, 0.4);
        case 4: return makeBeautyOptions(1.0, 0.7, 0.1, 0.6);
        default: return makeBeautyOptions(0.35, 0.4, 0.1, 0.3);
    }
}

/// 获取默认的美颜设置
+ (NSMutableArray <AgoraBeautyOptions *> *)defaultBeautyOptions {
    return @[makeBeautyOptionsWithIndex(0), makeBeautyOptionsWithIndex(1), makeBeautyOptionsWithIndex(2), makeBeautyOptionsWithIndex(3), makeBeautyOptionsWithIndex(4)].mutableCopy;
}

/// 更新美颜设置
+ (AgoraBeautyOptions *)updateBeautyOptions:(NSInteger)index beautyOptions:(AgoraBeautyOptions *)beautyOptions {
    
    AgoraBeautyOptions *option = beautyOptions;
    if (!option) option = makeBeautyOptionsWithIndex(index);
    NSMutableArray *agoraBeautyOptions = MWCache.agoraBeautyOptions;
    [agoraBeautyOptions replaceObjectAtIndex:index withObject:option];
    MWCache.agoraBeautyOptions = agoraBeautyOptions;
    return option;
}


#pragma mark - 音视频通话
/// 获取通话状态
+ (GCCallStatus)callStatus {
    return GCRtcClient.defaultClient.callStatus;
}

/// 返回是否正在通话
+ (BOOL)tipRtcIfHasCall:(BOOL)shouldTip {
    switch (GCRtcClient.defaultClient.callType) {
            // 语音通话
        case GCCallTypeAudio:
        case GCCallTypeAudioEnergy:
            if (shouldTip) {
                MWSafePerformOnMainThead(^{
                    MWToast.showMsg(GCKey_AudioCallingTip);
                });
            }
            return YES;
            
            // 视频通话
        case GCCallTypeVideo:
        case GCCallTypeVideoRecommend:
        case GCCallTypeVideoEnergy:
            if (shouldTip) {
                MWSafePerformOnMainThead(^{
                    MWToast.showMsg(GCKey_VideoCallingTip);
                });
            }
            return YES;
            
            // 语音速配
        case GCCallTypeAudioMatch:
            // 匹配过程不影响音视频播放，匹配成功，才算是通话中
            if (GCRtcClient.defaultClient.vm.matchStatus == GCRtcMatchStatusSuccess) {
                if (shouldTip) {
                    MWSafePerformOnMainThead(^{
                        MWToast.showMsg(GCKey_AudioMatchTip);
                    });
                }
                return YES;
            }
            break;

            // 视频速配
        case GCCallTypeVideoMatch:
            // 匹配过程不影响音视频播放，匹配成功，才算是通话中
            if (GCRtcClient.defaultClient.vm.matchStatus == GCRtcMatchStatusSuccess) {
                if (shouldTip) {
                    MWSafePerformOnMainThead(^{
                        MWToast.showMsg(GCKey_VideoMatchTip);
                    });
                }
                return YES;
            }
            break;

        default:
            break;
    }
    return NO;
}

/// 获取正在通话的类型，如果没有在通话，返回 GCCallTypeNone
+ (GCCallType)callType {
    return GCRtcClient.defaultClient.callType;
}

/// 获取正在通话的类型是否为语音类型（语音通话/语音能量通话/语音速配）
+ (BOOL)isAudioCallType {
    return [QX9_GCRtcViewModel_MY7 isAudioCallType:GCRtcClient.defaultClient.callType];
}

/// 获取正在通话的对象Id，如果没有在通话，返回0
+ (int64_t)remoteId {
    return GCRtcClient.defaultClient.remoteId;
}

/// 收到音视频消息处理
+ (BOOL)didReceivedRtcMessage:(GCMessage *)msg isOffline:(BOOL)isOffline {
    return [GCRtcClient.defaultClient didReceivedRtcMessage:msg isOffline:isOffline];
}




#pragma mark - video-call-report

+ (void)reportVideoCallEvent:(GCCallType)callType entrance:(GCRtcEntrance)entrance remoteUserId:(int64_t)remoteUserId
{
    if(callType == GCCallTypeNone ||
       callType == GCCallTypeAudio ||
       callType == GCCallTypeAudioMatch ||
       callType == GCCallTypeAudioEnergy){
        return;
    }
    
    switch (entrance) {
        case GCRtcEntranceCell:
        case GCRtcEntranceChatBar:
        case GCRtcEntranceTips:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Chat_Video_Click targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoMatch:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Match_Video_Click targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoRecommend:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Recommend_Video_Click targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoListShow:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Video_Show_Click targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceAppMainHome:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Video_Home_Click targetId:remoteUserId];
        }
            
            break;
            
        default:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Other_Video_Click targetId:remoteUserId];
        }
            break;
    }
    
}



#pragma mark - 发起/结束通话
/// 发起单聊音视频通话
+ (void)startCallWithType:(GCCallType)callType remoteUserId:(int64_t)remoteUserId entrance:(GCRtcEntrance)entrance rtcInfo:(GCRtcInfo *)rtcInfo completion:(MWResponseBlock)completion{
    
    [GCRtcClient.defaultClient startCallWithType:callType remoteUserId:remoteUserId entrance:entrance rtcInfo:rtcInfo completion:(MWResponseBlock)completion];
    
    //视频埋点
    [self reportVideoCallEvent:callType entrance:entrance remoteUserId:remoteUserId];
}




/// 如果当前正在通话，则结束通话
+ (void)endCall {
    [GCRtcClient.defaultClient endCall];
}


#pragma mark - 速配通话
/// 发起语音速配
+ (void)startAudioMatch {
    [GCRtcClient.defaultClient startAudioMatch];
}

/// 发起视频速配
+ (void)startVideoMatch {
    [GCRtcClient.defaultClient startVideoMatch];
}


#pragma mark - 其他
/// window添加了子视图，需要将浮窗重新添加到最前，避免被遮挡
+ (void)windowDidAddSubView:(UIView *)view {
    if (!GCRtcClient.defaultClient.hasCall) return;
    UIView *floatView = GCRtcClient.defaultClient.callVc.callView.floatView;
    if (view != floatView && floatView.superview == UIApplication.sharedApplication.delegate.window) {
        [UIApplication.sharedApplication.delegate.window addSubview:floatView];
    }
}


@end
#pragma clang diagnostic pop
