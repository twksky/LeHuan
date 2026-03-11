//
//  GCChargeSettingListModel.h
//  GCMine
//
//  Created by Yufei on 2022/2/7.
//
// 收费配置

#import <Foundation/Foundation.h>

@class GCChargeRuleItem;
@class ChargeIntimRule;

NS_ASSUME_NONNULL_BEGIN

/// 设置收费金币配置
@interface QX9_GCChargeRuleModel_MY7 : NSObject

/// 消息收费规则
@property (nonatomic, strong) NSMutableArray <GCChargeRuleItem *> * msg;

/// 语音收费规则
@property (nonatomic, strong) NSMutableArray <GCChargeRuleItem *> * voice;

/// 视频收费规则
@property (nonatomic, strong) NSMutableArray <GCChargeRuleItem *> * video;

@property (nonatomic, assign) int32_t kind;
@property (nonatomic, assign) int32_t lave;

//智能
@property (nonatomic, strong) NSMutableArray <ChargeIntimRule *> * intim;

@end

/// 收费项
@interface GCChargeRuleItem : NSObject

/// type<int32>, 金币
@property (nonatomic, assign) int32_t coin;

/// type<string>, 描述
@property (nonatomic, copy) NSString * desc;

@property (nonatomic, assign) int32_t ruleId;

/// 对应的魅力等级
@property (nonatomic, assign) int32_t level;
/// 默认档位
@property (nonatomic, assign) BOOL defaultItem;

@end

/// 收费项
@interface ChargeIntimRule : NSObject


@property (nonatomic, assign) int32_t minScope;
@property (nonatomic, assign) int32_t maxScope;
@property (nonatomic, assign) int32_t chatCoin;
@property (nonatomic, assign) int32_t voiceCoin;
@property (nonatomic, assign) int32_t videoCoin;
//@property (nonatomic, assign) int32_t playletCoin;




@end

NS_ASSUME_NONNULL_END
