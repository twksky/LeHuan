//
//  GCSocketDefines.h
//  Pods
//
//  Created by alfie on 2022/1/17.
//

#ifndef GCSocketDefines_h
#define GCSocketDefines_h

/// Socket连接状态
typedef NS_ENUM(NSUInteger, GCConnectionState){
    /// 未连接
    GCConnectionStateDisconnected,
    /// 连接中
    GCConnectionStateConnecting,
    /// 已连接，未登录
    GCConnectionStateConnected,
    /// 已连接，已登录
    GCConnectionStateLoggedIn,
};


/// Op
typedef NS_ENUM(NSUInteger, GCSocketOp){
    GCSocketOp_LoginByToken = 6, /// Token登录
    GCSocketOp_HeartBeat = 888,  /// 心跳
};


/// code
typedef NS_ENUM(NSUInteger, GCSocketCode){
    
    GCSocketCodeSuccess = 200, ///< 成功
    GCSocketCodeFailed  = 400, ///< 失败
    GCSocketCodeNeedsLogin = 9999, ///< 需要重新登录

    // 本地自定义Code，80000 - 90000
    GCSocketCodeNetworkUnavailable = 80001,  ///< 网络不可用
    GCSocketCodeServiceUnreachable = 80002,  ///< 服务器不可达，未连接
    GCSocketCodeServerTimeout      = 80003,  ///< 请求超时
    
};

#endif /* GCSocketDefines_h */

