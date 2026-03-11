//
//  GCRoomSettingItemModel.h
//  GCRoom
//
//  Created by alfie on 2022/3/29.
//
//  房间设置模型

#import <Foundation/Foundation.h>

/// item类型
typedef NS_ENUM(NSUInteger, GCRoomSettingItemType) {
    GCRoomSettingItemTypeInfo, ///< 房间信息
    GCRoomSettingItemTypeInviteFriend, ///< 邀请好友
    GCRoomSettingItemTypeCloseSpecialEffects, ///< 关闭特效
    GCRoomSettingItemTypeCloseEffects, ///< 关闭效果
    GCRoomSettingItemTypeClearHot, ///< 清空热度
};

@interface QX9_GCRoomSettingItemModel_MY7 : NSObject

/** 类型 */
@property (nonatomic, assign) GCRoomSettingItemType type;

/** 图片 */
@property (nonatomic, strong) UIImage  *image;

/** 标题 */
@property (nonatomic, copy) NSString   *title;

/// 构造方法
+ (instancetype)modelWithType:(GCRoomSettingItemType)type image:(UIImage *)image title:(NSString *)title;

@end



