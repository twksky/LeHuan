//
//  GCAudioRoomMicViewProtocol.h
//  GCRoom
//
//  Created by alfie on 2022/6/22.
//
//  麦位视图协议

#import <UIKit/UIKit.h>

@class GCAudioRoomViewModel;
@protocol QX9_GCAudioRoomMicViewDelegate_MY7;

#pragma mark - 麦位视图协议，micView实现
@protocol GCAudioRoomMicViewProtocol <NSObject>

/** 代理 */
@property (nonatomic, weak) id <QX9_GCAudioRoomMicViewDelegate_MY7> delegate;

/// 绑定数据
- (void)attachData:(GCAudioRoomViewModel *)data;

@end





