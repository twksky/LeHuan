//
//  GCAudioPlayRoomInfoStyleItemView.h
//  GCRoom
//
//  Created by pst on 2022/6/22.
//
//  娱乐房-房间信息 - 房间类型视图
#import <UIKit/UIKit.h>
#import <GCPublic/GCPublic.h>
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAudioPlayRoomInfoStyleItemView_MY7 : UIView

- (instancetype)initWithRoomType:(GCRoomMode)roomType;

/* 设置选中状态 */
@property(nonatomic,assign)BOOL isSelectStatus;
@end

NS_ASSUME_NONNULL_END
