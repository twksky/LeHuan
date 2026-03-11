//
//  GCSocketClient.h
//  GCPublic
//
//  Created by alfie on 2022/1/17.
//
//  Socket通信管理

#import <Foundation/Foundation.h>
#import <GCSocket/GCSocketDefines.h>
#import "GCSocketClientDelegate.h"

@interface GCSocketClient : NSObject

/** 代理 */
@property (nonatomic, weak) id <GCSocketClientDelegate>   delegate;

/// 单例
+ (instancetype)defaultClient;

/// 连接到服务器
- (void)connect;

/// 断开连接
- (void)disconnect;

/**
 * @brief 断开与服务器的连接
 *
 * @param reConnect 断开后，是否重连Socket
 * @param switchUrl 是否切换域名
 */
- (void)disconnect:(BOOL)reConnect switchUrl:(BOOL)switchUrl;

/// 清空Token
- (void)logout;

/// 是否已连接
- (BOOL)isConnected;

/// 是否已登录
- (BOOL)isLogin;

/// 发起Socket请求
- (void)sendRequest:(NSDictionary *)param op:(GCReqOp)op seq:(NSUInteger)seq;

/// 构造Seq
+ (NSUInteger)makeSeq;

/// token认证登录
- (void)loginByToken:(int64_t)token;


@end



