//
//  GCChatBarModel.h
//  GCIM
//
//  Created by alfie on 2022/3/29.
//
//  ChatBar数据源模型

#import <Foundation/Foundation.h>
#import "QX9_GCChatActivityModel_MY7.h"

@class GCChatBarMoreItem;

/// 更多item类型枚举
typedef NS_ENUM(NSUInteger, GCChatBarMoreItemType) {
    GCChatBarMoreItemTypeFamilyInvite, ///< 单聊 - 家族邀请
    GCChatBarMoreItemTypeGuide,        ///< 单聊 - 守护他
    GCChatBarMoreItemTypePresentNoble, ///< 单聊 - 赠送贵族
    GCChatBarMoreItemTypeActivity,       ///< 群聊 - 活动
    GCChatBarMoreItemTypeDice,           ///< 群聊 - 骰子
    GCChatBarMoreItemTypeFingerGuessing, ///< 群聊 - 猜拳
};


@interface QX9_GCChatBarModel_MY7 : NSObject

/** 记录是否成功获取到数据 */
@property (nonatomic, assign) BOOL            isUpdateSuccess;

/** 单行最多的元素个数，单聊是3个，群聊是4个 */
@property (nonatomic, assign) int             maxLineItems;

/** 更多栏目的数据源 */
@property (nonatomic, strong) NSMutableArray <GCChatBarMoreItem *> *moreItems;

/// 更多栏目的高度
- (CGFloat)more_H;

@end


#pragma mark - 🌺🌺 更多item模型
@interface GCChatBarMoreItem : UIView

/** 类型 */
@property (nonatomic, assign) GCChatBarMoreItemType type;

/** 图片 */
@property (nonatomic, strong) UIImage               *image;

/** 标题 */
@property (nonatomic, copy) NSString                *title;

/** 活动数据 */
@property (nonatomic, strong) QX9_GCChatActivityModel_MY7   *activity;

/// 构造方法
+ (instancetype)itemWithType:(GCChatBarMoreItemType)type title:(NSString *)title image:(UIImage *)image;

/// 活动数据构造方法
+ (instancetype)itemWithActivity:(QX9_GCChatActivityModel_MY7 *)activity;


@end




