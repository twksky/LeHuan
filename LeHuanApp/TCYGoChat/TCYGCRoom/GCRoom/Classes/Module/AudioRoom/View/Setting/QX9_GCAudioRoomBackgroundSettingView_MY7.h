//
//  GCAudioRoomBackgroundSettingView.h
//  GCRoom
//
//  Created by 麦迪逊 on 2022/4/2.
//
//  房间背景设置弹窗

#import <UIKit/UIKit.h>

@class QX9_GCAudioRoomBackgroundSettingView_MY7;

@protocol QX9_GCAudioRoomBackgroundSettingViewDelegate_MY7 <NSObject>

/// 选中某张背景图片
- (void)backgroundSettingView:(QX9_GCAudioRoomBackgroundSettingView_MY7 *)backgroundSettingView didSelectedBackgroundImage:(NSString *)imageUrl imageIndex:(NSInteger)imageIndex originIndex:(NSInteger)originIndex;

/// 更新背景图片(点击保存)
- (void)backgroundSettingView:(QX9_GCAudioRoomBackgroundSettingView_MY7 *)backgroundSettingView saveBackgroundImage:(NSString *)imageUrl imageIndex:(NSInteger)imageIndex originIndex:(NSInteger)originIndex;

@end

@interface QX9_GCAudioRoomBackgroundSettingView_MY7 : UIView

/** 代理 */
@property (nonatomic, weak) id <QX9_GCAudioRoomBackgroundSettingViewDelegate_MY7> delegate;

/// 设置默认选中图片索引
- (void)attachDataWithImageIndex:(NSInteger)imageIndex;

@end



