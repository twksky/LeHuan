//
//  GCLoginAcountExistModel.h
//  GCPublic
//
//  Created by pst on 2022/1/24.
//
//  账号是否存在model
#import <Foundation/Foundation.h>
#import "GCApi+Login.h"
NS_ASSUME_NONNULL_BEGIN

@interface GCLoginAcountExistModel : NSObject
/** 账号是否存在 */
@property (nonatomic, assign) BOOL exist;
/** 是否为gochat账号 */
@property (nonatomic, assign) BOOL isAccount;
/** 是否设置过密码 */
@property (nonatomic, assign) BOOL setPwd;
/** 登录类型 */
@property (nonatomic, assign) GCLoginType loginType;
@end

NS_ASSUME_NONNULL_END
