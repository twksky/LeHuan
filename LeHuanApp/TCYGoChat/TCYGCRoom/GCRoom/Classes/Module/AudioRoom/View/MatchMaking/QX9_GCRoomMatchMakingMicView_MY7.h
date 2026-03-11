//
//  GCRoomMatchMakingMicView.h
//  GCRoom
//
//  Created by alfie on 2022/6/22.
//
//  相亲麦位视图

#import <UIKit/UIKit.h>
#import "GCAudioRoomMicViewProtocol.h"
#import "QX9_GCAudioRoomMicViewDelegate_MY7.h"
#import "GCAudioRoomViewModel.h"

@interface QX9_GCRoomMatchMakingMicView_MY7 : UIView <GCAudioRoomMicViewProtocol>

/** 代理 */
@property (nonatomic, weak) id <QX9_GCAudioRoomMicViewDelegate_MY7>  delegate;

@end



