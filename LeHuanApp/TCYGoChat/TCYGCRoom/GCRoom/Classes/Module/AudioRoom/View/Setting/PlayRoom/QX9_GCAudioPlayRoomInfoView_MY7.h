//
//  GCAudioPlayRoomInfoView.h
//  GCRoom
//
//  Created by pst on 2022/6/22.
//
//  娱乐房-房间信息视图

#import <UIKit/UIKit.h>
#import <GCPublic/GCPublic.h>

@class GCAudioRoomViewModel, QX9_GCAudioPlayRoomInfoView_MY7;

@protocol QX9_GCAudioPlayRoomInfoViewDelegate_MY7 <NSObject>

/// 娱乐房更新了房间信息回调
- (void)roomInfoView:(QX9_GCAudioPlayRoomInfoView_MY7 *)roomInfoView didUpdateRoomInfoType:(GCRoomInfoType)type value:(NSString *)value;

@end

@interface QX9_GCAudioPlayRoomInfoView_MY7 : UIView

/** 代理 */
@property (nonatomic, weak) id <QX9_GCAudioPlayRoomInfoViewDelegate_MY7>   delegate;

/// 绑定数据
- (void)attachData:(GCAudioRoomViewModel *)data;

@end


