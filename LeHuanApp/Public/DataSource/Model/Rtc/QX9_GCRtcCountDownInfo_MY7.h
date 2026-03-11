//
//  QX9_GCRtcCountDownInfo_MY7.h
//  GCPublic
//
//  Created by Apple on 2023/7/8.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCRtcCountDownInfo_MY7 : NSObject

// 每分钟语音花金币
@property (nonatomic, assign)int64_t voiceCoin;

// 每分钟视频花的金币
@property (nonatomic, assign)int64_t videoCoin;

@property (nonatomic, assign)int64_t videoMatch;
@property (nonatomic, assign)int64_t voiceMatch;
// 语音剩余时间
@property (nonatomic, assign)int64_t voiceTime;

// 视频剩余时间
@property (nonatomic, assign)int64_t videoTime;


@end

NS_ASSUME_NONNULL_END
