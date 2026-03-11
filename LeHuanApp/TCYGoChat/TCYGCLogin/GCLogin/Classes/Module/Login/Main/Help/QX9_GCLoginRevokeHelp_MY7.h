//
//  GCLoginRevokeHelp.h
//  AFBrowser
//
//  Created by pst on 2022/6/8.
//
//  登录接口返回用户注销中处理逻辑
#import <Foundation/Foundation.h>
@class GCLoginReplyModel;
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCLoginRevokeHelp_MY7 : NSObject

// 注销处理逻辑
+(void)revokeLogicWithLoginModel:(GCLoginReplyModel *)loginReplyModel;
@end

NS_ASSUME_NONNULL_END
