//
//  GCVipPrivilegeModel.h
//  GCMine
//
//  Created by Apple on 2023/4/7.
//

#import <Foundation/Foundation.h>

/// Tabbar
typedef NS_ENUM(NSUInteger, GCVipPrivilegeType) {
    GCVipPrivilegeTypeChat,   ///< 聊天5折
    GCVipPrivilegeTypeVideo, ///< 视频8折
    GCVipPrivilegeTypeDaShan,   ///< 免费搭讪
    GCVipPrivilegeTypeVisitHistory,   ///< 访客记录
    GCVipPrivilegeTypeRecommend,   ///< 优先推荐
    GCVipPrivilegeTypeHotMoment,///<  热门动态
    GCVipPrivilegeTypeSpecialColor,///< 昵称变色
    GCVipPrivilegeTypeSpecialTag, ///< 特殊标识
};

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCVipPrivilegeModel_MY7 : NSObject

@property (nonatomic, copy)NSString *name;
@property (nonatomic, copy)NSString *subName;

@property (nonatomic, copy)NSString *imgIcon;
@property (nonatomic, assign)GCVipPrivilegeType type;



- (NSString *)getTitle;
- (NSString *)getDes;
- (NSString *)getIcon;




@end

NS_ASSUME_NONNULL_END
