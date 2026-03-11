//
//  GCMessageExt.m
//  GCPublic
//
//  Created by apple on 2022/5/5.
//

#import "GCMessageExt.h"




@implementation GCMessageExt

/// 构造方法
+ (instancetype)extWithUser:(TAUserModel *)user {
    GCMessageExt *ext = GCMessageExt.new;
    ext.avatar = user.avatar;
    ext.nickname = user.nickname;
    ext.gender = user.gender;

    ext.wealthLevel = user.wealth.level;
    ext.charmLevel = user.charm.level;

    return ext;
}


#pragma mark - Getter

@end
