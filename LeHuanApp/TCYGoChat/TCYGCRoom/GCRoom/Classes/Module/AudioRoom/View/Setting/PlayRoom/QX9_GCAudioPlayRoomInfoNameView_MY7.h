//
//  GCAudioPlayRoomInfoNameView.h
//  GCRoom
//
//  Created by pst on 2022/6/22.
//
//  娱乐房-房间信息 - 房间名视图
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class QX9_GCAudioPlayRoomInfoNameView_MY7;
/** protocol */
@protocol QX9_GCAudioPlayRoomInfoNameViewDelegate_MY7 <NSObject>

@optional

/** 关闭弹窗 */
- (void)roomNameViewActionCloseWithView:(QX9_GCAudioPlayRoomInfoNameView_MY7 *)view;

/** 点击保存 */
- (void)roomNameViewActionSaveWithView:(QX9_GCAudioPlayRoomInfoNameView_MY7 *)view roomName:(NSString *)roomName;

@end

@interface QX9_GCAudioPlayRoomInfoNameView_MY7 : UIView
// 展示页面
-(instancetype)showEditRoomNameWithRooName:(NSString *)roomName withFullBackgroundColor:(UIColor *)color;


/** delegate */
@property (nonatomic, weak) id <QX9_GCAudioPlayRoomInfoNameViewDelegate_MY7> delegate;
@end

NS_ASSUME_NONNULL_END
