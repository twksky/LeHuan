//
//  GCCreateAudioPlayRoomTypeImteView.h
//  AFBrowser-AFBrowser
//
//  Created by pst on 2022/6/21.
//
//  娱乐房类型item view
#import <UIKit/UIKit.h>
#import <GCPublic/GCPublic.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCCreateAudioPlayRoomTypeImteView_MY7 : UIView

- (instancetype)initWithRoomType:(GCRoomMode)roomType;

/* 设置选中状态 */
@property(nonatomic,assign)BOOL isSelectStatus;
@end

NS_ASSUME_NONNULL_END
