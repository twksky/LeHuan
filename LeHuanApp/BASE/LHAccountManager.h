//
//  LHAccountManager.h
//  LeHuanApp
//
//  Created by twksky on 2025/2/17.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface LHAccountManager : NSObject

+(void)lh_config_login:(NSString *)str;
+(void)lh_config_logout;

@end

NS_ASSUME_NONNULL_END
