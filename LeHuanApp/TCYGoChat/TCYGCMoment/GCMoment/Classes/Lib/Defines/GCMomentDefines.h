//
//  GCMomentDefines.h
//  Pods
//
//  Created by HuanZheng on 2022/2/17.
//
// 动态模块通用定义

#ifndef GCMomentDefines_h
#define GCMomentDefines_h

#if 0
//是否开启同城tab
#define ENABLE_THE_SAME_CITY  YES
#endif

/// 图片浏览模式
typedef NS_ENUM(NSUInteger, GCMomentBrowserType) {
    GCMomentBrowserTypePhoto, //图片浏览模式
    GCMomentBrowserTypeVideo, //视频浏览模式
};

/// 动态数据同步事件
typedef NS_ENUM(NSUInteger, GCMomentSyncEvent) {
    GCMomentSyncEventNone,
    GCMomentSyncEventPraise, //点赞个数变化
    GCMomentSyncEventComment, //评论个数变化
    GCMomentSyncEventBlock,   //屏蔽某条动态
    GCMomentSyncEventDelete,  //删除某条动态
};

/// 动态通知类型
typedef NS_ENUM(NSUInteger, GCMomentNotifyType) {
    GCMomentNotifyTypeNone = 0,
    GCMomentNotifyTypeComment = 1,  //评论
    GCMomentNotifyTypePraise = 2,   //点赞
    GCMomentNotifyTypeReply = 3,    //回复
};

/// 动态通知源数据类型
typedef NS_ENUM(NSUInteger, GCMomentNotifySrcType) {
    GCMomentNotifySrcTypeNone = 0,
    GCMomentNotifySrcTypeMoment = 1,   //动态
    GCMomentNotifySrcTypeComment = 2,   //评论
};

/// 动态状态
typedef NS_ENUM(NSUInteger, GCMomentStatus) {
    GCMomentStatusNone = 0,
    GCMomentStatusNormal = 1,   //正常
    GCMomentStatusHide = 2,   //隐藏
    GCMomentStatusDelete = 3,  //删除
};

#endif /* GCMomentDefines_h */
