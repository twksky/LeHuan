//
//  GCMessageExt.h
//  GCPublic
//
//  Created by apple on 2022/5/5.
//
//  消息扩展

#import <Foundation/Foundation.h>
#import "TAUserModel.h"

@interface GCMessageExt : NSObject

/// 用户头像，服务端没传头像，这个字段是本地赋值的
@property (nonatomic, copy) NSString        *avatar;

/// 用户昵称
@property (nonatomic, copy) NSString        *nickname;

/// 自己性别
@property(nonatomic, assign) GCGenderType   gender;

/// 财富等级
@property (nonatomic, assign) int64_t     wealthLevel;

/// 魅力等级
@property (nonatomic, assign) int64_t     charmLevel;

/// 获取财富魅力等级Icon图片
- (UIImage *)levelIconImage;

/// 构造方法
+ (instancetype)extWithUser:(TAUserModel *)user;

@end




