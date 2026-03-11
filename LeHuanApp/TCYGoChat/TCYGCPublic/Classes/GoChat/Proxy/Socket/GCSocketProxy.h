//
//  GCSocketProxy.h
//  GCPublic
//
//  Created by alfie on 2022/1/18.
//

#import <Foundation/Foundation.h>
#import "GCSocketClient.h"
#import "GCMessageProxy.h"

@interface GCSocketProxy : NSObject <GCSocketClientDelegate>

/// 单例
+ (instancetype)shareProxy;

/// 处理收到消息的Proxy
@property (nonatomic, strong) GCMessageProxy *msgProxy;

@end
