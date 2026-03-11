//
//  BJ7_DeviceTool_C9S.h
//  QxReportSDK
//
//  Created by Apple on 2023/3/16.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface BJ7_DeviceTool_C9S : NSObject


//deviceId，即idfv
+(NSString* )G9X_deviceToolGetDeviceIDFV_A8P;


//将NSString加密成NSData
+ (NSData *)G9X_criptInDataWithString_A8P:(NSString *)str key:(NSString* )key;

//解密NSData成NSData
+(NSData* )G9X_criptOutDataWithData_A8P:(NSData* )data key:(NSString* )key;


//appId
+(NSString* )G9X_deviceToolGetAppId_A8P;

// appSecrect
+(NSString* )G9X_deviceToolGetAppSecrect_A8P;


//IDFA
+(NSString* )G9X_deviceToolGetDeviceIDFA_A8P;


// 获取appVersion
+ (NSString* )G9X_deviceToolGetAppVersion_A8P;


// 获取手机型号
+(NSString* )G9X_deviceToolGetDeviceModel_A8P;


//分包id
+(NSString* )G9X_deviceTool_GetSubPackageId_A8P;


@end

NS_ASSUME_NONNULL_END
