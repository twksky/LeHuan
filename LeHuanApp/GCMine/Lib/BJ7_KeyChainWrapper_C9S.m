//
//  BJ7_KeyChainWrapper_C9S.m
//  QxReportSDK
//
//  Created by Apple on 2023/3/16.
//

#import "BJ7_KeyChainWrapper_C9S.h"
#import "NSString+StringTool.h"
#import "BJ7_DeviceTool_C9S.h"

static NSString* kIDFVKey = @"idfvKey";


@implementation BJ7_KeyChainWrapper_C9S


/**
 *  获取钥匙串的配置信息
 *  @return 配置信息
 */
+ (NSMutableDictionary *)G9X_getKeychainQuery_A8P:(NSString *)key {
    return [NSMutableDictionary dictionaryWithObjectsAndKeys:
            (id)kSecClassGenericPassword,
            (id)kSecClass,
            key,
            (id)kSecAttrService,
            key,
            (id)kSecAttrAccount,
            (id)kSecAttrAccessibleAfterFirstUnlock,
            (__bridge_transfer id)kSecAttrAccessible,
            nil];
}


//根据key取data
+(id)G9X_loadDataWithKey_A8P:(NSString* )key classType:(nonnull Class)classType{
    if (!key || !key.length) {
        NSLog(@"key is nil");
        return nil;
    }
    
    id P2P_ret_N2S = nil;
    NSMutableDictionary *P2P_keychainQuery_N2S = [self G9X_getKeychainQuery_A8P:key];
    //Configure the search setting
    [P2P_keychainQuery_N2S setObject:(id)kCFBooleanTrue forKey:(id)kSecReturnData];
    [P2P_keychainQuery_N2S setObject:(id)kSecMatchLimitOne forKey:(id)kSecMatchLimit];
    CFDataRef P2P_keyData_N2S = NULL;
    if (SecItemCopyMatching((CFDictionaryRef)P2P_keychainQuery_N2S, (CFTypeRef *)&P2P_keyData_N2S) == noErr) {
        @try {
            //NSString* P2P_sysVersionStr_N2S = [BJ7_DeviceTool_C9S G9X_deviceToolGetSystemVersion_A8P];
            
            NSError* P2P_error_N2S = nil;
            if (@available(iOS 11.0, *)) {
               // GCLog(@"loadDataWithKey");
                
                //[NSKeyedUnarchiver unarchivedObjectOfClass] 报错替换成下面的方法
                
                //P2P_ret_N2S = [NSKeyedUnarchiver unarchivedObjectOfClass:classType fromData:(__bridge_transfer NSData *)P2P_keyData_N2S error:&P2P_error_N2S];
                
              
                NSKeyedUnarchiver *unarchiver = [[NSKeyedUnarchiver alloc] initForReadingFromData:(__bridge_transfer NSData *)P2P_keyData_N2S error:&P2P_error_N2S];
                unarchiver.requiresSecureCoding = NO;
                
                P2P_ret_N2S = [unarchiver decodeObjectOfClass:classType forKey:NSKeyedArchiveRootObjectKey];
               // P2P_ret_N2S = [unarchiver decodeTopLevelObjectForKey:NSKeyedArchiveRootObjectKey error:&P2P_error_N2S];
                if (P2P_error_N2S) {
                    NSLog(@"NSKeyedUnarchiver unarchive failed with error: %@", P2P_error_N2S);
                }
                
            } else {
                // Fallback on earlier versions
                P2P_ret_N2S = [NSKeyedUnarchiver unarchiveObjectWithData:(__bridge_transfer NSData *)P2P_keyData_N2S];
            }
            
//            if (P2P_sysVersionStr_N2S.floatValue >= 11.0) {
//                NSError* P2P_error_N2S = nil;
//
//            }else {
//                P2P_ret_N2S = [NSKeyedUnarchiver unarchiveObjectWithData:(__bridge_transfer NSData *)P2P_keyData_N2S];
//            }
            NSLog(@"P2P_ret_N2S:%@",P2P_ret_N2S);
        } @catch (NSException *e) {
            NSLog(@"Unarchive of %@ failed: %@", key, e);
        } @finally {
            
        }
    }
    return P2P_ret_N2S;
}

//获取idfv，与user用户无关
+(NSString* )G9X_loadIDFVString_A8P {
    NSDictionary *dict = [[NSBundle mainBundle] infoDictionary];
    NSString *P2P_appid_N2S = [BJ7_DeviceTool_C9S G9X_deviceToolGetAppId_A8P];
    NSString *P2P_key_N2S = [NSString stringWithFormat:@"%@%@", P2P_appid_N2S, kIDFVKey];
    NSString* P2P_idfvStr_N2S = [BJ7_KeyChainWrapper_C9S G9X_loadDataWithKey_A8P:P2P_key_N2S classType:[NSString class]];
    if ([NSString G9X_isEmptyString_A8P:P2P_idfvStr_N2S]) {
        return nil;
    }
    return P2P_idfvStr_N2S;
}


//保存idfv，与user用户无关
+(BOOL )G9X_saveIDFVString_A8P:(NSString* )idfvStr {
    if ([NSString G9X_isEmptyString_A8P:idfvStr]) {
        NSLog(@"idfv is empty");
        return NO;
    }
    NSDictionary *dict = [[NSBundle mainBundle] infoDictionary];
    NSString *P2P_appid_N2S = [BJ7_DeviceTool_C9S G9X_deviceToolGetAppId_A8P];
    NSString *P2P_key_N2S = [NSString stringWithFormat:@"%@%@", P2P_appid_N2S, kIDFVKey];
    [BJ7_KeyChainWrapper_C9S G9X_saveDataToKeyChain_A8P:idfvStr withKey:P2P_key_N2S];
    
    return YES;
}


+(void)G9X_saveDataToKeyChain_A8P:(id)data withKey:(NSString* )key {
    if (!key || !key.length) {
        NSLog(@"key is nil");
        return;
    }
    
    //Get search dictionary
    NSMutableDictionary *P2P_keychainQuery_N2S = [self G9X_getKeychainQuery_A8P:key];
    //Delete old item before add new item
    SecItemDelete((CFDictionaryRef)P2P_keychainQuery_N2S);
    
   // NSString* P2P_sysVersionStr_N2S = [BJ7_DeviceTool_C9S G9X_deviceToolGetSystemVersion_A8P];
    if (@available(iOS 11.0, *)) {
        NSError* P2P_error_N2S = nil;
        
        [P2P_keychainQuery_N2S setObject:[NSKeyedArchiver archivedDataWithRootObject:data requiringSecureCoding:YES error:&P2P_error_N2S] forKey:(id)kSecValueData];
    }else {
        [P2P_keychainQuery_N2S setObject:[NSKeyedArchiver archivedDataWithRootObject:data] forKey:(id)kSecValueData];
    }
    
    //Add item to keychain with the search dictionary
    SecItemAdd((CFDictionaryRef)P2P_keychainQuery_N2S, NULL);
}



@end
