//
//  GCAudioRoomSettingView.h
//  GCRoom
//
//  Created by alfie on 2022/3/29.
//
//  语音房-房间设置弹窗

#import <UIKit/UIKit.h>
#import "GCAudioRoomViewModel.h"

@class QX9_GCAudioRoomSettingView_MY7;

@protocol QX9_GCAudioRoomSettingViewDelegate_MY7 <NSObject>

/// 选中Item
- (void)roomSettingView:(QX9_GCAudioRoomSettingView_MY7 *)roomSettingView didSelectedItem:(QX9_GCRoomSettingItemModel_MY7 *)item;

@end


@interface QX9_GCAudioRoomSettingView_MY7 : UIView

/** 代理 */
@property (nonatomic, weak) id <QX9_GCAudioRoomSettingViewDelegate_MY7> delegate;

/// 绑定数据
- (void)attachData:(NSArray *)data mode:(GCRoomMode)mode;

@end



