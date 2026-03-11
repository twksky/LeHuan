//
//  GCRoomUnmatchedMicView.h
//  GCRoom
//
//  Created by alfie on 2022/6/27.
//
//  相亲房-未匹配成功的麦位列表

#import <UIKit/UIKit.h>

@class GCAudioRoomViewModel, QX9_GCRoomUnmatchedMicView_MY7;

@protocol QX9_GCRoomUnmatchedMicViewDelegate_MY7 <NSObject>

/// 点击未配对麦位
- (void)micView:(QX9_GCRoomUnmatchedMicView_MY7 *)micView didSelectedItemAtIndex:(NSInteger)index;

@end

@interface QX9_GCRoomUnmatchedMicView_MY7 : UIView

/** 代理 */
@property (nonatomic, weak) id <QX9_GCRoomUnmatchedMicViewDelegate_MY7> delegate;

/// 绑定数据
- (void)attachData:(GCAudioRoomViewModel *)data;


@end


