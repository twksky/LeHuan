//
//  GCLoginThreeAuthModel.h
//  AFBrowser
//
//  Created by pst on 2022/1/24.
//
//  第三方授权model
#import <Foundation/Foundation.h>


@interface GCLoginThreeAuthModel : NSObject
/** 如果是已经绑定的会返回手机号。此字段为0说明需要绑定手机 */
@property (nonatomic, assign) int64_t phone;
/** 是否强绑手机号 */
@property (nonatomic, assign) BOOL forceBind;
@end


