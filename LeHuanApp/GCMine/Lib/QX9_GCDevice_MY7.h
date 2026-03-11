//
//  GCDevice.h
//  GCPublic
//
//  Created by apple on 2022/1/18.
//
//  获取设备信息


#import <Foundation/Foundation.h>

@interface QX9_GCDevice_MY7 : NSObject

/// 获取设备Id，不是推送Token!
/// 该方法是MWCache设备Id的默认值，不要修改方法名
+ (NSString *)deviceId;

+ (long)getSystemUptime;

+ (NSString *)qxReportSDKUID;

+ (NSString *)phoneModel;

@end



