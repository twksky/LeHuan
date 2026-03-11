//
//  GCRoomModuleService.h
//  AFBrowser
//
//  Created by alfie on 2022/1/6.
//
//  房间组件服务

#import <Foundation/Foundation.h>
#import <MWAssets/MWAssets.h>
#import <MWApi/MWApi.h>
#import "GCDefines_Enum.h"

@interface GCRoomModuleService : NSObject <MWAssetsProtocol>

/// 获取当前语聊房控制器
@property (class) UIViewController *currentRoomVc;

/// 跳转语聊房并加入房间
+ (void)enterAudioRoom:(int64_t)roomId mode:(GCRoomMode)mode completion:(MWResponseBlock)completion;

+ (void)enterAudioRoom:(int64_t)roomId mode:(GCRoomMode)mode param:(NSDictionary *)param completion:(MWResponseBlock)completion;

/// 如果当前存在语聊房控制器，则离开语聊房
+ (void)leaveRoom:(GCLeaveRoomOption)option;

/// 获取语聊房列表控制器
/// @param familyId 家族id
/// @param createRoomHandler 创建房间
/// @param enterRoomHandler 进入房间
+ (UIViewController *)getAudioRoomListViewControllerWithFamilyId:(int64_t)familyId createRoomHandler:(void (^)(void))createRoomHandler enterRoomHandler:(void(^)(int64_t roomId))enterRoomHandler;

/// 获取语聊房创建房间
/// @param familyId 家族id
+ (UIViewController *)getCreateAudioRoomViewControllerWithFamilyId:(int64_t)familyId;

+ (UIView *)getFamilyDetailRoomListView;

/// 获取娱乐房控制器
+ (UIViewController *)getRoomViewController;

+ (void)enterMyRoom;

/// 获取语音娱乐房列表容器
+ (UIViewController *)getAudioRoomListContainController;

@end



