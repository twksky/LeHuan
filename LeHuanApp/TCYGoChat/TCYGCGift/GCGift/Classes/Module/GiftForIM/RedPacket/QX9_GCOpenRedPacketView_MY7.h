//
//  GCOpenRedPacketView.h
//  GCIM
//
//  Created by xqh on 2022/1/30.
//

#import <UIKit/UIKit.h>
#import <GCPublic/GCDefines_Enum.h>


typedef NS_ENUM(NSUInteger, GCOpenRedPacketViewActionType) {
    GCOpenRedPacketViewActionType_Open = 1,///<打开红包
};

typedef NS_ENUM(NSUInteger, GCOpenRedPacketViewType) {
    GCOpenRedPacketViewType_Open = 1,///<打开红包
    GCOpenRedPacketViewType_Wait,///<等待对方领取
    GCOpenRedPacketViewType_BeRecived, ///<已经被领取
    GCOpenRedPacketViewType_Recived,///<自己已经领取
    GCOpenRedPacketViewType_Over,///<已经全部被领取
    GCOpenRedPacketViewType_Expired,///<过期
};

NS_ASSUME_NONNULL_BEGIN

@class GCRedPacketInfo;
@interface QX9_GCOpenRedPacketView_MY7 : UIView
///红包状态
@property (nonatomic, assign) GCOpenRedPacketViewType viewType;

///领取的金额，领取完赋值
@property (nonatomic, assign) int64_t goldNum;
///需领取完刷新
@property (nonatomic, strong) GCRedPacketInfo *packetInfo;

@property (nonatomic, copy) void (^openViewHide)(void);

/// 显示领取红包界面
/// @param redPacket GCRedPacketInfo
/// @param view 父视图
/// @param complete actionType 事件类型
+ (void)showWithRedPacket:(GCRedPacketInfo *)redPacket inView:(UIView *)view actionComplete:(void(^)(QX9_GCOpenRedPacketView_MY7 *view,GCOpenRedPacketViewActionType actionType))complete closeHandle:(void(^)(void))closeHandle;

/// 红包状态转试图状态
/// @param status 红包状态
/// @param packetType 红包类型、单聊、群聊
/// @param sendId 红包发送者id
/// @param coin 领取的金币（判断自己是否领取）
+ (GCOpenRedPacketViewType)viewTypeWithRedPacketStatus:(GCRedPacketStatus)status redPacketType:(GCRedPacketType)packetType sendId:(int64_t)sendId reciveCoin:(int64_t)coin;
@end

NS_ASSUME_NONNULL_END
