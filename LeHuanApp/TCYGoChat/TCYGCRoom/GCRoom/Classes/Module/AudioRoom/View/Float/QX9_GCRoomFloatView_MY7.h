//
//  GCRoomFloatView.h
//  GCRoom
//
//  Created by alfie on 2022/4/20.
//
//  语音房浮窗

#import <UIKit/UIKit.h>
#import "GCAudioRoomViewModel.h"

@class QX9_GCRoomFloatView_MY7;

@protocol QX9_GCRoomFloatViewDelegate_MY7 <NSObject>

/// 点击退出按钮
- (void)exitActionOnFloatView:(QX9_GCRoomFloatView_MY7 *)floatView;

/// 点击房间封面
- (void)roomCoverActionOnFloatView:(QX9_GCRoomFloatView_MY7 *)floatView;

@end


@interface QX9_GCRoomFloatView_MY7 : UIView

/** 代理 */
@property (nonatomic, weak) id <QX9_GCRoomFloatViewDelegate_MY7>            delegate;

/// 绑定数据
- (void)attachData:(GCAudioRoomViewModel *)data;

@end




