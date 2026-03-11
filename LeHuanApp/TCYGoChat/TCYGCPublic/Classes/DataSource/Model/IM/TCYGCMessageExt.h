//
//  GCMessageExt.h
//  GCPublic
//
//  Created by alfie on 2022/5/5.
//
//  消息扩展

#import <Foundation/Foundation.h>
#import "GCUserModel.h"

@interface TCYGCMessageExt : NSObject

/// 用户头像，服务端没传头像，这个字段是本地赋值的
@property (nonatomic, copy) NSString        *avatar;

/// 用户昵称
@property (nonatomic, copy) NSString        *nickname;

/// 自己性别
@property(nonatomic, assign) GCGenderType   gender;

/// 家族角色
@property (nonatomic, assign) GCFamilyMemberRoleType familyRole;

///家族名称
@property (nonatomic, copy) NSString *familyName;

/// 房间角色
@property (nonatomic, assign) GCRoomRole  roomRole;

/// 财富等级
@property (nonatomic, assign) int64_t     wealthLevel;

/// 魅力等级
@property (nonatomic, assign) int64_t     charmLevel;

/// 贵族等级
@property (nonatomic, assign) int64_t     nobleLevel;

/// 贵族等级icon
@property (nonatomic, copy) NSString  *nobleIcon;

/// 获取财富魅力等级Icon图片
- (UIImage *)levelIconImage;

/// 构造方法
+ (instancetype)extWithUser:(GCUserModel *)user;

@end




