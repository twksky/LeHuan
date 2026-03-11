//
//  GCGiftModel.h
//  GCPublic
//
//  Created by HuanZheng on 2022/1/24.
//
// 礼物数据Model

#import <Foundation/Foundation.h>
#if __has_include(<GCPublic/GCDefines_Enum.h>)
#import <GCPublic/GCDefines_Enum.h>
#else
#import "GCDefines_Enum.h"
#endif

NS_ASSUME_NONNULL_BEGIN

@class GCGiftMicUser,GCUserModel;

@interface GCGiftModel : NSObject <NSCoding>
//礼物分组类型
@property (nonatomic, assign) int32_t category;
//所属栏目名称
@property (nonatomic, copy) NSString *categoryName;
//礼物类型
@property (nonatomic, assign) GCGiftType type;
//所属背包类型
@property (nonatomic, assign)  GCGiftBagType bagType;
//礼物id
@property (nonatomic, assign) int64_t gId;
//名称
@property (nonatomic, copy) NSString *name;
//静态图
@property (nonatomic, copy) NSString *staticSrc;
//动态图
@property (nonatomic, copy) NSString *dynamicSrc;
//金币
@property (nonatomic, assign) int64_t coin;
//积分
@property (nonatomic, assign) int64_t point;
//更新时间
@property (nonatomic, assign) int64_t updateTime;
//排序值
@property (nonatomic, assign) int32_t rank;
//获得亲密度
@property (nonatomic, assign) int32_t intimacyProportion;
//礼物状态
@property (nonatomic, assign)  GCGiftStatus status;
//礼物格式
@property (nonatomic, assign) GCGiftFormatType format;
///自己背包中礼物数量
@property (nonatomic, assign) int64_t bagNum;

///盲盒发送中真实礼物
@property (nonatomic, strong) GCGiftModel *realGift;


//自定义参数，拓展使用
@property (nonatomic, copy) NSString *exParam;
@property (nonatomic, copy) NSString *greeting;
@property (nonatomic, copy) NSString *thanks;

//
@property (nonatomic, copy) NSString *avatar;
@property (nonatomic, copy) NSString *nickname;
@property (nonatomic, copy) NSString *giftId;
@property (nonatomic, copy) NSString *giftUrl;

//bagType = 7的时候要区分男女
@property (nonatomic, assign) int64_t gender;//1是男，11是女

@end


@interface GCGiftGroupModel : NSObject
//组id
@property (nonatomic, assign) int64_t gId;
//组名称
@property (nonatomic, copy) NSString *groupName;
//排序值
@property (nonatomic, assign) int32_t rank;
//更新时间
@property (nonatomic, assign) int64_t updateTime;
//分类状态
@property (nonatomic, assign)  GCGiftStatus status;

@end

@interface GCGiftCountConfigModel : NSObject
//个数
@property (nonatomic, assign) int32_t num;
//名称
@property (nonatomic, copy) NSString *name;


@end

@interface GCGiftListModel : NSObject
//礼物表
@property (nonatomic, copy) NSArray<GCGiftModel *> *giftList;
//礼物分组表
@property (nonatomic, copy) NSArray<GCGiftGroupModel *> *groupList;
//发送个数表
@property (nonatomic, copy) NSArray<GCGiftCountConfigModel *> *sendConfig;
//上次同步礼物数据事件
@property (nonatomic, assign) int64_t lastSyncTime;

@end

@interface GCGiftWallGiftModel: NSObject
//礼物信息
@property (nonatomic, assign) int64_t giftId;
//个数
@property (nonatomic, assign) int64_t count;
@end

@interface GCGiftWallListModel: NSObject
//是否还有数据
@property (nonatomic, assign) BOOL hasNext;
//下个分页位置
@property (nonatomic, assign) int64_t nextPos;
//总得到的礼物个数
@property (nonatomic, assign) int64_t total;
//礼物表
@property (nonatomic, copy) NSArray<GCGiftWallGiftModel *> *gifts;


@end



#pragma mark - 发送礼物请求model


@interface GCGiftSendReqModel : NSObject

///礼物模型
@property (nonatomic, strong) GCGiftModel *giftModel;
///礼物数量
@property (nonatomic, assign) int32_t count;
///接收者ids
@property (nonatomic, strong) NSArray *userIds;
///附言，暂时没用
@property (nonatomic, copy)   NSString *comment;
///连击数
@property (nonatomic, assign) int32_t combo;
///排序
@property (nonatomic, assign) int32_t rank;
///会话id
@property (nonatomic, assign) int64_t conversationId;
///会话类型
@property (nonatomic, assign) int64_t conversationType;
///语聊房Id
@property (nonatomic, assign) int64_t roomId;

///房间类型
@property (nonatomic, assign) GCRoomMode roomModel;
///房间类型 1 ：娱乐房 2:家族临时房
@property (nonatomic, assign) GCRoomType roomType;


///背包类型
@property (nonatomic, assign) GCGiftBagType bagType;

@property (nonatomic, strong) NSArray <GCGiftMicUser *>*micUsers;

// 0 送礼 1vip 2 背包
@property (nonatomic, assign) NSInteger coloumType;


+ (GCGiftSendReqModel *)modelWithGift:(GCGiftModel *)giftModel count:(int32_t)count conversationId:(int64_t)conversationId conversationType:(GCConversationType)conversationType userIds:(NSArray *)userIds;

@end


@interface GCGiftMicUser : NSObject

///麦位
@property (nonatomic, assign) int32_t pos;
///
@property (nonatomic, assign) int64_t userId;
///收到的礼物
@property (nonatomic, strong) GCGiftModel *gift;
///昵称
@property (nonatomic, copy) NSString *nickname;

/// 贵族等级
@property (nonatomic, assign) int64_t     nobleId;

+ (GCGiftMicUser *)modelWithUser:(GCUserModel *)user;

@end


NS_ASSUME_NONNULL_END
