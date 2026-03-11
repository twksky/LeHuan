//
//  GCRtcPlayer.h
//  AFBrowser
//
//  Created by alfie on 2022/2/22.
//

#import <Foundation/Foundation.h>
#import "QX9_GCRtcViewModel_MY7.h"

//@class MORtcPlayer;
//@protocol MORtcPlayerDelegate <NSObject>
//
///// 监听静音状态
//- (void)rtcPlayer:(MORtcPlayer *)player didChangeMuteStatus:(BOOL)isMute;
//
//@end

@interface QX9_GCRtcPlayer_MY7 : NSObject


/** MOCallViewModel */
@property (nonatomic, weak) QX9_GCRtcViewModel_MY7           *vm;

/** 代理 */
//@property (nonatomic, weak) id <MORtcPlayerDelegate>            delegate;

// 开始播放
- (void)startCall;

// 接听
- (void)answerAction;

// 结束播放
- (void)endCall;

@end


