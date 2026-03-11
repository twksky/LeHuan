//
//  GCAudioPlayRoomInfoStyleView.h
//  GCRoom
//
//  Created by pst on 2022/6/22.
//
//  娱乐房-房间信息 - 房间类型视图
#import <UIKit/UIKit.h>
#import <GCPublic/GCPublic.h>
NS_ASSUME_NONNULL_BEGIN

/** protocol */
@protocol QX9_GCAudioPlayRoomInfoStyleViewDelegate_MY7 <NSObject>

@optional

/** 点击确认按钮 */
- (void)didSureClickedWithSelectRoomMode:(GCRoomMode)selectRoomMode;

/** 选中类型 */
- (void)selectStyleWithSelectRoomMode:(GCRoomMode)selectRoomMode;

@end

@interface QX9_GCAudioPlayRoomInfoStyleView_MY7 : UIView

/* 当前选中的房间类型 */
@property(nonatomic,assign)GCRoomMode selectRoomMode;

/** delegate */
@property (nonatomic, weak) id <QX9_GCAudioPlayRoomInfoStyleViewDelegate_MY7> delegate;
@end

NS_ASSUME_NONNULL_END
