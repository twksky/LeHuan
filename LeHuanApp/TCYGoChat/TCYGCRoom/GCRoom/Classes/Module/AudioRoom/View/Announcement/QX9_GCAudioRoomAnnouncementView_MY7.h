//
//  GCAudioRoomAnnouncementView.h
//  GCRoom
//
//  Created by 麦迪逊 on 2022/4/2.
//
//  房间公告视图

#import <UIKit/UIKit.h>
@class GCAudioRoomViewModel;

@protocol QX9_GCAudioRoomAnnouncementViewDelegate_MY7 <NSObject>

@end

@interface QX9_GCAudioRoomAnnouncementView_MY7 : UIView

// 展示页面
-(instancetype)showRoomAnnouncementViewWithRoomVM:(GCAudioRoomViewModel *)roomVM;

/** 代理 */
@property (nonatomic, weak) id <QX9_GCAudioRoomAnnouncementViewDelegate_MY7>            delegate;

@end



