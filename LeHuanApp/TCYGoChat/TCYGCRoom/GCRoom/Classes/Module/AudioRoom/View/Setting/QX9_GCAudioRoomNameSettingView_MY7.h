//
//  GCAudioRoomNameSettingView.h
//  GCRoom
//
//  Created by pst on 2022/4/25.
//
//  房间名字编辑弹窗
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class QX9_GCAudioRoomNameSettingView_MY7;
/** protocol */
@protocol QX9_GCAudioRoomNameSettingViewDelegate_MY7 <NSObject>

@optional

/** 关闭弹窗 */
- (void)roomNameViewActionCloseWithView:(QX9_GCAudioRoomNameSettingView_MY7 *)view;

/** 点击保存 */
- (void)roomNameViewActionSaveWithView:(QX9_GCAudioRoomNameSettingView_MY7 *)view roomName:(NSString *)roomName;

@end

@interface QX9_GCAudioRoomNameSettingView_MY7 : UIView

// 展示页面
-(instancetype)showEditRoomNameWithRooName:(NSString *)roomName withFullBackgroundColor:(UIColor *)color;


/** delegate */
@property (nonatomic, weak) id <QX9_GCAudioRoomNameSettingViewDelegate_MY7> delegate;
@end

NS_ASSUME_NONNULL_END
