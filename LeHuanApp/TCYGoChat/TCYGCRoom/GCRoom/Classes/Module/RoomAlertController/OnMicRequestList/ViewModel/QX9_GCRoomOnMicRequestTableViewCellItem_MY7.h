//
//  GCRoomOnMicRequestTableViewCellItem.h
//  Pods
//
//  Created by HuanZheng on 2022/6/22.
//
//申请上麦列表cell item

#import <Foundation/Foundation.h>

/// 显示模式
typedef NS_ENUM(NSUInteger, GCRoomOnMicRequestTableViewCellMode) {
    GCRoomOnMicRequestTableViewCellModeNormal,  //普通
    GCRoomOnMicRequestTableViewCellModeAdmin,   //管理员
};


NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCRoomOnMicRequestTableViewCellItem_MY7 : NSObject
//名称
@property (nonatomic, copy) NSString *nickName;
//头像
@property (nonatomic, copy) NSString *avatarUrl;
//贵族icon
@property (nonatomic, copy) NSString *nobleIconUrl;
//是否为男性
@property (nonatomic, assign) BOOL isMan;
//年龄
@property (nonatomic, copy) NSString *age;
//魅力或土豪等级
@property (nonatomic, copy) NSString *level;
//用户id
@property (nonatomic, assign) int64_t userId;
//显示模式
@property (nonatomic, assign) GCRoomOnMicRequestTableViewCellMode mode;
//是否显示取消按钮
@property (nonatomic, assign) BOOL showCancelBtn;
//头像点击回调
@property (nonatomic, copy) void(^avatarClickHandler)(QX9_GCRoomOnMicRequestTableViewCellItem_MY7 *item);
//取消申请回调
@property (nonatomic, copy) void(^cancelClickHandler)(QX9_GCRoomOnMicRequestTableViewCellItem_MY7 *item);
//同意上麦回调
@property (nonatomic, copy) void(^acceptClickHandler)(QX9_GCRoomOnMicRequestTableViewCellItem_MY7 *item);
//拒绝上麦回调
@property (nonatomic, copy) void(^refuseClickHandler)(QX9_GCRoomOnMicRequestTableViewCellItem_MY7 *item);
@end

NS_ASSUME_NONNULL_END
