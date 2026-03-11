//
//  GCHotChatEnergyCheckModel.h
//  GCIM
//
//  Created by pst on 2022/4/19.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHotChatEnergyCheckModel_MY7 : NSObject
/** 语音是否免打扰 */
@property (nonatomic, assign) BOOL     audioMute;

/** 视频是否免打扰 */
@property (nonatomic, assign) BOOL     videoMute;

/** 是否相互守护，相互守护则通话不计费 */
@property (nonatomic, assign) BOOL     isGuardEachOther;

/** 自己的能量数 */
@property (nonatomic, assign) int64_t  localEnergy;

/** 语音通话每分钟能量数 */
@property (nonatomic, assign) int64_t  audioEnergy;

/** 视频通话每分钟能量数 */
@property (nonatomic, assign) int64_t  videoEnergy;

/** 是否守护了对方 */
@property (nonatomic, assign) BOOL  isGuard;

/** 守护对方需要多少能量 */
@property (nonatomic, assign) int64_t  guardEnergy;
@end

NS_ASSUME_NONNULL_END
