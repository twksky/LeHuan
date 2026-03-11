//
//  GCAudioRoomPresenter+MatchMaking.h
//  GCRoom
//
//  Created by alfie on 2022/6/21.
//
//  相亲逻辑

#import "GCAudioRoomPresenter.h"

@interface GCAudioRoomPresenter (MatchMaking) <GCAudioRoomMatchMakingDelegate>

/// 相亲房流程发生变更
- (void)didUpdateMatchMakingStatus:(GCRoomMatchMakingStatus)status;

/// 用户A选择心动用户B
- (void)member:(int64_t)fromMemberId didSelectedMatchMakingMember:(int64_t)toMemberId;

/// 收到礼物，心动值更新
- (void)didUpdateMatchMakingHeart:(GCRoomMicModel *)mic;

/// 播放牵手失败特效
- (void)playUnmatchedAnimation;

@end



