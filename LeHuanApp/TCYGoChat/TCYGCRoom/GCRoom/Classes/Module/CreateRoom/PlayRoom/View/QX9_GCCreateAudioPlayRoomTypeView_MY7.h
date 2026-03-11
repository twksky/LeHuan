//
//  GCCreateAudioPlayRoomTypeView.h
//  AFBrowser-AFBrowser
//
//  Created by pst on 2022/6/21.
//
//  娱乐房房间类型view
#import <UIKit/UIKit.h>
#import "QX9_GCCreateAudioPlayRoomCustomModel_MY7.h"
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCCreateAudioPlayRoomTypeView_MY7 : UIView
/* data */
@property(nonatomic,strong)QX9_GCCreateAudioPlayRoomCustomModel_MY7 *model;

//点击房间类型回调
@property (nonatomic, copy) void(^selectRoomTypeHandler)(GCRoomMode roomType);
@end

NS_ASSUME_NONNULL_END
