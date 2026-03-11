//
//  GCAudioRoomRankDetailViewController.h
//  GCRoom
//
//  Created by HuanZheng on 2022/4/6.
//
// 语音房排行榜具体内容控制器

#import "GCBaseTableViewController.h"
#import <GCPublic/GCPublic.h>

/// 语音室排行榜类型
typedef NS_ENUM(NSUInteger, GCAudioRoomRankType) {
    GCAudioRoomRankTypeSend,    //送礼物榜
    GCAudioRoomRankTypeRecieve, //收礼物榜
    GCAudioRoomRankTypeOnline,  //在线榜
};


NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAudioRoomRankDetailViewController_MY7 : GCBaseTableViewController
//排行榜类型
@property (nonatomic, assign) GCAudioRoomRankType rankType;
//语音室id
@property (nonatomic, assign) int64_t roomId;
//房间模式
@property (nonatomic, assign) GCRoomMode roomMode;
//跳转
@property (nonatomic, copy) void(^didSelectHandler)(int64_t userId);
@end

NS_ASSUME_NONNULL_END
