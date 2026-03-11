//
//  GCAudioRoomPresenter+Engine.h
//  GCRoom
//
//  Created by alfie on 2022/4/21.
//
//  处理音视频引擎逻辑

#import "GCAudioRoomPresenter.h"

@interface GCAudioRoomPresenter (Engine) <GCRtcEngineDelegate>

/// 设置声网房间开关
- (void)enableEngineRoom:(BOOL)enabel;

@end



