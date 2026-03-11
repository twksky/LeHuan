//
//  GCAudioRoomPresenter+Header.h
//  GCRoom
//
//  Created by alfie on 2022/3/31.
//
//  处理头部业务逻辑

#import "GCAudioRoomPresenter.h"

@interface GCAudioRoomPresenter (Header) <QX9_GCAudioRoomHeaderViewDelegate_MY7>

/// 获取榜单前三数据
- (void)getTopThreeRank;

/// 自己赠送礼物后，校验是否触发前三送礼榜单变化
- (void)checkTopThreeChange:(NSNotification *)noti;

@end



