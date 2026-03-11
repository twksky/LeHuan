//
//  GCRtcInfo.h
//  GCPublic
//
//  Created by alfie on 2022/2/26.
//

#import <Foundation/Foundation.h>
#if __has_include(<GCPublic/GCPublic.h>)
#import <GCPublic/GCPublic.h>
#else
#import "GCPublic.h"
#endif

@interface GCRtcInfo : NSObject

/** 对方的用户信息，外部传进来 */
@property (nonatomic, strong) GCUserModel  *remote;

/** 语音是否免打扰 */
@property (nonatomic, assign) BOOL     audioMute;

/** 视频是否免打扰 */
@property (nonatomic, assign) BOOL     videoMute;

/** 是否相互守护，相互守护则通话不计费 */
@property (nonatomic, assign) BOOL     isGuardEachOther;

/** 是否需要语音签名 */
@property (nonatomic, assign) BOOL     voiceSignSwitch;

/** 是否已完成语音签名 */
@property (nonatomic, assign) BOOL     isVoiceSign;

/** 是否需要真人认证 */
@property (nonatomic, assign) BOOL     realAuthSwitch;

/** 是否已完成真人认证 */
@property (nonatomic, assign) BOOL     isRealAuth;

/** 自己是否拉黑了对方 */
@property (nonatomic, assign) BOOL     isLocalBlock;

/** 对方是否拉黑了我 */
@property (nonatomic, assign) BOOL     isRemoteBlock;

/** 对方是否被封禁 */
@property (nonatomic, assign) BOOL     isRemoteBanned;

/** 对方是否在线 */
@property (nonatomic, assign) BOOL     isRemoteOnline;

/** 自己的钱包金币数 */
@property (nonatomic, assign) int64_t  localCoin;

/** 语音通话每分钟金币数 */
@property (nonatomic, assign) int64_t  audioCoin;

/** 视频通话每分钟金币数 */
@property (nonatomic, assign) int64_t  videoCoin;

/** 视频推荐通话每分钟金币数 */
@property (nonatomic, assign) int64_t  videoRecommendCoin;

/** 剩余未用金币总数,免费金币 */
@property (nonatomic, assign) int64_t notUseCoin;

/** 自己的能量数 */
@property (nonatomic, assign) int64_t  localEnergy;

/** 语音通话每分钟能量数 */
@property (nonatomic, assign) int64_t  audioEnergy;

/** 视频通话每分钟能量数 */
@property (nonatomic, assign) int64_t  videoEnergy;

/** 陪聊用户语音通话每分钟收益 */
@property (nonatomic, copy) NSString   *audioIncome;

/** 陪聊用户视频通话每分钟收益 */
@property (nonatomic, copy) NSString   *videoIncome;

/** 当前双方亲密度 */
@property (nonatomic, assign) int64_t  intimacy;

/** 音视频通话所需亲密度 */
@property (nonatomic, assign) int64_t  callIntimacy;

/** 语音通话是否达到免费亲密度 */
@property (nonatomic, assign) BOOL     isAudioIntimacyFree;

/** 视频通话是否达到免费亲密度 */
@property (nonatomic, assign) BOOL     isVideoIntimacyFree;

/** 是否守护了对方 */
@property (nonatomic, assign) BOOL     isGuard;

/** 守护对方需要多少能量 */
@property (nonatomic, assign) int64_t  guardEnergy;

/// 是否能使用非氪金币
@property (nonatomic, assign) BOOL     useFake;

/// 音视频弹窗的视频标题
- (id)videoAlertTitle;

/// 音视频弹窗的音频标题
- (id)audioAlertTitle;

/// 语音通话埋点的按钮名称
- (NSString *)audioTrackBtnName;

/// 视频通话埋点的按钮名称
- (NSString *)videoTrackBtnName;

@end


