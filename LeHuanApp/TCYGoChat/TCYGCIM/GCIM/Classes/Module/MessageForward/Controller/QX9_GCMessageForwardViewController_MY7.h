//
//  GCMessageForwardViewController.h
//  GCIM
//
//  Created by 桓征 on 2022/1/12.
//
//  消息转发 控制器

#import "GCBaseViewController.h"
#import "GCFriendDataInteractPotocol.h"

#import <GCPublic/GCUserModel.h>
#import <GCPublic/GCFamilyModel.h>

/// 转发消息业务类型
typedef NS_ENUM(NSUInteger, GCForwardBusinessType) {
    GCForwardBusinessTypeDefault,         // 默认类型，需要传入被转发的消息，选中后弹窗预览消息
    GCForwardBusinessTypeAudioRoomInvite, // 语聊房发送邀请
    GCForwardBusinessTypePlayRoomInvite,  // 娱乐房发送邀请
};


@class GCMessageContent;
@interface QX9_GCMessageForwardViewController_MY7 : GCBaseViewController<GCFriendDataInteractPotocol>
//业务类型
@property (nonatomic, assign) GCForwardBusinessType businessType;
//被转发的消息
@property (nonatomic, strong) GCMessageContent *forwardMsg;
//选择回调
@property (nonatomic, copy) void(^selectUserOrFamilyHandler)(GCUserModel *user,GCFamilyModel *family);


@end


