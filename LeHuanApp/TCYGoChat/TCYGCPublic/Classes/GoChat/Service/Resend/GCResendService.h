//
//  GCResendService.h
//  GCPublic
//
//  Created by alfie on 2022/2/17.
//
//  处理重新发送相关的服务类
//  包括重新发送消息已读、 重新发送 未发送完成的消息

#import <Foundation/Foundation.h>

@interface GCResendService : NSObject

/// 请求域名配置，如果请求失败，会自动尝试重新请求
- (void)getUrlConfig;

/// 自动查找，将所有需要标记已读的消息置为已读
- (void)markMsgsAsReadIfNeeded;

/// 重新发送消息
- (void)resendMsgsIfNeeded;

- (void)getBaseConfig:(void(^)(BOOL isS))block;
@end



