//
//  QX9_GCKnapsackCommonModel_MY7.h
//  GCMine
//
//  Created by Apple on 2023/7/12.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN
typedef NS_ENUM(NSUInteger, GCKnapsackType){
    GCKnapsackType_Gift      =1,         ///< 礼物
    GCKnapsackType_Prop      =2,        ///< 道具
    GCKnapsackType_Vip       =3,         ///< 会员
    GCKnapsackType_Decoration = 4,       ///< 装扮
};




@class QX9_GCKnapsackVipModel_MY7,QX9_GCKnapsackPropModel_MY7,QX9_GCKnapsackGiftModel_MY7,QX9_GCKnapsackDecorationModel_MY7;

@interface QX9_GCKnapsackCommonModel_MY7 : NSObject

@property (nonatomic, strong) NSString *desc;

@property (nonatomic, assign) int64_t time;

@property (nonatomic ,assign) GCKnapsackType type;

// 会员
@property (nonatomic, strong)QX9_GCKnapsackVipModel_MY7 *vip;

// 道具
@property (nonatomic, strong)QX9_GCKnapsackPropModel_MY7 *item;

//礼物
@property (nonatomic, strong)QX9_GCKnapsackGiftModel_MY7 *gift;

//装扮
@property (nonatomic ,strong)QX9_GCKnapsackDecorationModel_MY7 *decoration;




@end


@interface QX9_GCKnapsackVipModel_MY7 : NSObject

// 天数
@property (nonatomic, assign)int32_t days;

@property (nonatomic, copy)NSString *icon;

// 过期时间
@property (nonatomic ,assign)int64_t vip_expire;

@end


// 道具
@interface QX9_GCKnapsackPropModel_MY7 : NSObject

@property (nonatomic ,assign) int32_t count;

@property (nonatomic, copy)NSString *icon;

// 道具类型
@property (nonatomic, assign)int32_t kind;

// 过期时间
@property (nonatomic ,assign)int64_t expireTime;

@property (nonatomic, copy) NSString *time;

//描述语句
@property (nonatomic, copy)NSString *desp;

@property (nonatomic, copy)NSString *function;

@end


@interface QX9_GCKnapsackGiftModel_MY7 : NSObject


// 是否命中
@property (nonatomic, copy)NSString *get;


// 金币
@property (nonatomic ,assign) int32_t coin;

@property (nonatomic ,assign) int64_t gift_id;

@property (nonatomic ,copy) NSString* name;

//金币数量 ，要/100
@property (nonatomic ,assign) int64_t num;

@property (nonatomic ,copy) NSString* dynamic_src;

@property (nonatomic ,copy) NSString* static_src;

//未开启，剩余个数
@property (nonatomic, assign)int64_t unOpen;

//描述语句
@property (nonatomic, copy)NSString *desp;

@end

@interface QX9_GCKnapsackDecorationModel_MY7 : NSObject

@property (nonatomic, strong)NSString *createTime;

@property (nonatomic, assign)int64_t expireTime;

@property (nonatomic, strong)NSString *icon;
@property (nonatomic, assign)int64_t decorationId;

@property (nonatomic, assign)BOOL inUse;

// 装扮类型 10：头像框 11:气泡框
@property (nonatomic, assign)int32_t kind;

@property (nonatomic, assign)int32_t num;

// 用户id
@property (nonatomic ,assign)int32_t userId;

@end


@interface QX9_GCKnapsackResponseData_MY7 : NSObject

@property (nonatomic, strong) NSArray <QX9_GCKnapsackCommonModel_MY7*> *item;

@end




NS_ASSUME_NONNULL_END
