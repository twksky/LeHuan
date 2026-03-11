//
//  GCRoomEntranceView.h
//  GCRoom
//
//  Created by HuanZheng on 2022/6/20.
//
// 娱乐房入口View

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCRoomEntranceView_MY7 : UIView
//是否已经创建过房间
@property (nonatomic, assign) BOOL hasMyRoom;
//显示文案
@property (nonatomic, copy, readonly) NSString *showText;

//点击回调
@property (nonatomic, copy) void(^didClickHandler)(void);

@end

NS_ASSUME_NONNULL_END
