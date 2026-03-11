//
//  GCAudioRoomPaipaiMicView.h
//  GCRoom
//
//  Created by xqh on 2022/6/20.
//
// 拍拍房 1-8 号麦位

#import <UIKit/UIKit.h>


@class QX9_GCAudioRoomPaipaiMicView_MY7,GCAudioRoomViewModel,GCRoomMicModel;
@protocol GCAudioRoomPaipaiMicViewDelegate <NSObject>

/// 点击麦位
- (void)paipaiMicView:(QX9_GCAudioRoomPaipaiMicView_MY7 *)micView didSelectedItemOnMic:(GCRoomMicModel *)mic;

@end


@interface QX9_GCAudioRoomPaipaiMicView_MY7 : UIView


/** 代理 */
@property (nonatomic, weak) id <GCAudioRoomPaipaiMicViewDelegate> delegate;

- (void)attachData:(GCAudioRoomViewModel *)data;

@end

