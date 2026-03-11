//
//  BJ7_SDKManager_C9S.m
//  QxReportSDK
//
//  Created by Apple on 2023/3/16.
//

#import "BJ7_SDKManager_C9S.h"
#import "BJ7_DeviceTool_C9S.h"
#import <AdSupport/ASIdentifierManager.h>
#import <AppTrackingTransparency/ATTrackingManager.h>
#import "NSString+StringTool.h"
#import <YYModel/YYModel.h>
@implementation BJ7_SDKManager_C9S


//idfa权限
+(void)G9X_requestIDFAAuthority_A8P:(void (^) (BOOL P2P_didAuth_N2S))P2P_authRet_N2S {
    if (@available(iOS 14.0, *)) {
        
        ATTrackingManagerAuthorizationStatus status = [ATTrackingManager trackingAuthorizationStatus];
        
        if(status == ATTrackingManagerAuthorizationStatusNotDetermined){
            [ATTrackingManager requestTrackingAuthorizationWithCompletionHandler:^(ATTrackingManagerAuthorizationStatus status) {
                if (status == ATTrackingManagerAuthorizationStatusAuthorized) {
                    NSString *P2P_idfaStr_N2S = [[ASIdentifierManager sharedManager] advertisingIdentifier].UUIDString;
                    NSLog(@"已授权，idfa = %@", P2P_idfaStr_N2S);
                    if (P2P_authRet_N2S) {
                        P2P_authRet_N2S(YES);
                    }
                } else {
                    NSLog(@"idfa未授权, ##%lu", (unsigned long)status);
                    if (P2P_authRet_N2S) {
                        P2P_authRet_N2S(NO);
                    }
                }
            }];
        }else if (status == ATTrackingManagerAuthorizationStatusAuthorized){
            P2P_authRet_N2S(YES);
        }else{
            P2P_authRet_N2S(NO);
        }
        
        
    }else {
        if (P2P_authRet_N2S) {
            P2P_authRet_N2S(YES);
        }
    }
}

#pragma mark -初始化相关

+ (NSString *)getReportSdkUid
{
    
    NSString *P2P_uidStr_N2S = [BJ7_DeviceTool_C9S G9X_deviceToolGetDeviceIDFV_A8P];
    return P2P_uidStr_N2S;
}

@end
