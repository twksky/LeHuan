//
//  GCAudioRoomListHeaderView.h
//  AFBrowser
//
//  Created by pst on 2022/4/25.
//
//  语聊房列表 headerView
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

//操作类型
typedef NS_ENUM(NSUInteger, GCAudioRoomListHeaderViewType) {
    GCAudioRoomListHeaderViewTypeNone,
    GCAudioRoomListHeaderViewTypeRefresh,       ///<刷新
    GCAudioRoomListHeaderViewTypeAdd,       ///<创建
};

@interface QX9_GCAudioRoomListHeaderView_MY7 : UIView

//点击刷新/创建
@property (nonatomic, copy) void(^headerViewClickActionHandler)(GCAudioRoomListHeaderViewType opType);

/* 是否显示刷新按钮 */
@property(nonatomic,assign)BOOL isShowRefreshBtn;
/* 是否显示添加按钮 */
@property(nonatomic,assign)BOOL isShowAddBtn;
@end

NS_ASSUME_NONNULL_END
