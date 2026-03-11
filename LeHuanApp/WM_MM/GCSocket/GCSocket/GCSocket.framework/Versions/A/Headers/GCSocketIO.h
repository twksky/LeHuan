//
//  GCSocketIO.h
//  GCSocket
//
//  Created by alfie on 2022/1/17.
//
//  提供Socket基础通讯能力
//  V1.0.21，header新增source字段

#import <Foundation/Foundation.h>
#import "GCSocketDefines.h"
#import <AFNetworking/AFHTTPSessionManager.h>

@class GCSocketIO;

@protocol GCSocketIODelegate <NSObject>

/// socket网络状态变化
- (void)socketIO:(GCSocketIO *)socketIO reachabilityStatusChange:(AFNetworkReachabilityStatus)status;

/// socket连接状态变化
- (void)socketIO:(GCSocketIO *)socketIO connectionState:(GCConnectionState)oldState didChangeState:(GCConnectionState)newState;

/// socketIO收到数据
- (void)socketIO:(GCSocketIO *)socketIO didReceivedDataWithHeader:(NSDictionary *)header body:(id)body;

/// 返回连接地址，如果badUrl不为空，则切换下一个Url继续连接
- (NSString *)connectUrlForSocketIO:(GCSocketIO *)socketIO badUrl:(NSString *)badUrl;

@optional
- (NSString *)securityKeyForSocketIO:(GCSocketIO *)socketIO;

@end


@interface GCSocketIO : NSObject {
    GCConnectionState _connectionState;
}

/** 代理 */
@property (nonatomic, weak) id <GCSocketIODelegate> delegate;

/** 服务器连接状态 */
@property (nonatomic, assign) GCConnectionState     connectionState;

/** 版本号 */
@property (nonatomic, assign) int                   version;

/** App语言 */
@property (nonatomic, copy) NSString                *language;

/** source */
@property (nonatomic, copy) NSString                *source;

/**
 * @brief 连接到服务器
 */
- (void)connect;

/**
 * @brief 断开与服务器的连接
 *
 * @param reConnect 断开后，是否重连Socket
 * @param switchUrl 是否切换域名
 */
- (void)disconnect:(BOOL)reConnect switchUrl:(BOOL)switchUrl;

/**
 * @brief 清空Token
 */
- (void)logout;

/**
 * @brief 构造一个新的seq并返回，seq内部是自动递增的
 */
+ (NSUInteger)makeSeq;

/**
 * @brief 发送数据
 */
- (void)sendData:(id)data option:(NSUInteger)option seq:(NSUInteger)seq;

/**
 * @brief token登录
 */
- (void)loginByToken:(int64_t)token data:(id)data seq:(NSUInteger)seq;

@end


