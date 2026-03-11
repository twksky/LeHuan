//
//  GCAudioRoomPaipaiView.h
//  GCRoom
//
//  Created by xqh on 2022/6/17.
//
// 语聊房-拍拍房

#import <UIKit/UIKit.h>
#import "GCAudioRoomViewModel.h"
#import "GCAudioRoomMicViewProtocol.h"
#import "QX9_GCAudioRoomMicViewDelegate_MY7.h"

@interface QX9_GCAudioRoomPaipaiView_MY7 : UIView <GCAudioRoomMicViewProtocol>

/** 代理 */
@property (nonatomic, weak) id <QX9_GCAudioRoomMicViewDelegate_MY7>  delegate;




@end
