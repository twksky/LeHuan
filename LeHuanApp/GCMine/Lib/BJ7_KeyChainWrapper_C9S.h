//
//  BJ7_KeyChainWrapper_C9S.h
//  QxReportSDK
//
//  Created by Apple on 2023/3/16.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface BJ7_KeyChainWrapper_C9S : NSObject


//获取idfv，与user用户无关
+(NSString* )G9X_loadIDFVString_A8P;


//保存idfv，与user用户无关
+(BOOL )G9X_saveIDFVString_A8P:(NSString* )idfvStr;

@end

NS_ASSUME_NONNULL_END
