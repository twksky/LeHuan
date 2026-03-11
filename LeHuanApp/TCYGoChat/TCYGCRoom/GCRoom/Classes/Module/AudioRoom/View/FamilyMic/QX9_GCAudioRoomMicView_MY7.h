//
//  GCAudioRoomMicView.h
//  GCRoom
//
//  Created by alfie on 2022/3/27.
//
//  语音房-麦位视图

#import <UIKit/UIKit.h>
#import "GCAudioRoomViewModel.h"
#import "GCAudioRoomMicViewProtocol.h"
#import "QX9_GCAudioRoomMicViewDelegate_MY7.h"

@interface QX9_GCAudioRoomMicView_MY7 : UIView <GCAudioRoomMicViewProtocol>

/** 代理 */
@property (nonatomic, weak) id <QX9_GCAudioRoomMicViewDelegate_MY7>  delegate;

@end



