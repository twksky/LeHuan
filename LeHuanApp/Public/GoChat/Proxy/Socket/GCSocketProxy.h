//
//  GCSocketProxy.h
//  GCPublic
//
//  Created by apple on 2022/1/18.
//

#import <Foundation/Foundation.h>

#import "GCMessageProxy.h"

@interface GCSocketProxy : NSObject 

/// 单例
+ (instancetype)shareProxy;

/// 处理收到消息的Proxy
@property (nonatomic, strong) GCMessageProxy *msgProxy;



@end
