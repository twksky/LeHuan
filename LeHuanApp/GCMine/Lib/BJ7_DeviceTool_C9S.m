//
//  BJ7_DeviceTool_C9S.m
//  QxReportSDK
//
//  Created by Apple on 2023/3/16.
//

#import "BJ7_DeviceTool_C9S.h"
#import "NSString+StringTool.h"
#import <CommonCrypto/CommonCrypto.h>
#import "BJ7_KeyChainWrapper_C9S.h"
#import <AdSupport/AdSupport.h>
#import <sys/utsname.h>
#import <WebKit/WebKit.h>

@implementation BJ7_DeviceTool_C9S


+ (void)G9X_departShoot_A8P:(UInt8 *)data cipher:(UInt8 *)cipher cipherLength:(int)cipherLength key:(UInt8 *)key keyLength:(int)keyLength {
    [self G9X_encraft_A8P:data data:cipher dataLength:cipherLength key:key keyLength:keyLength];
}

+ (void)G9X_keyScheduler_A8P:(UInt8 *)iS key:(UInt8 *)key keyLength:(int)keyLength {
    UInt8 iK[256];
    int i;
    for (i = 0; i < 256; i++) {
        iS[i] = i;
        iK[i] = key[i % keyLength];
    }
    
    int j = 0;
    for (i = 0; i < 256; i++) {
        int is = iS[i];
        int ik = iK[i];
        j = (j + is + ik) % 256;
        [self G9X_swapCut_A8P:iS forIndex:i andIndex:j];
    }
}


+ (void)G9X_createCipher_A8P:(UInt8 *)cipher data:(UInt8 *)data dataLength:(int)dataLength iS:(UInt8 *)iS {
    int i = 0;
    int j = 0;
    for (int x = 0; x < dataLength; x++) {
        i = (i + 1) % 256;
        j = (j + iS[i]) % 256;
        
        int k = iS[j];
        iS[j] = iS[i];
        iS[i] = k;
        
        k = iS[(iS[i] + iS[j]) % 256];
        cipher[x] = data[x] ^ k;
    }
}


+ (void)G9X_swapCut_A8P:(UInt8 *)a forIndex:(int)firstIndex andIndex:(int)secondIndex {
    UInt8 temp = a[firstIndex];
    a[firstIndex] = a[secondIndex];
    a[secondIndex] = temp;
}


+ (void)G9X_encraft_A8P:(UInt8 *)cipher data:(UInt8 *)data dataLength:(int)dataLength key:(UInt8 *)key keyLength:(int)keyLength {
    UInt8 iS[256];
    [self G9X_keyScheduler_A8P:iS key:key keyLength:keyLength];
    [self G9X_createCipher_A8P:cipher data:data dataLength:dataLength iS:iS];
}


//将NSString加密成NSData
+ (NSData *)G9X_criptInDataWithString_A8P:(NSString *)str key:(NSString* )key {
    if ([NSString G9X_isEmptyString_A8P:str]) {
        return [NSData new];
    }
    
    NSData *dData = [str dataUsingEncoding:NSUTF8StringEncoding];
    int dataLength = (int)dData.length;
    UInt8 *dBytes = malloc(dData.length);
    [dData getBytes:dBytes length:dData.length];
    
    NSData *kData = [key dataUsingEncoding:NSUTF8StringEncoding];
    int keyLength = (int)kData.length;
    UInt8 *kBytes = malloc(kData.length);
    [kData getBytes:kBytes length:kData.length];
    
    UInt8 *cipher = malloc(dData.length);
    [self G9X_encraft_A8P:cipher data:dBytes dataLength:dataLength key:kBytes keyLength:keyLength];
    
    free(dBytes);
    free(kBytes);
    NSData *data1 = [NSData dataWithBytes:cipher length:dataLength];
    free(cipher);
    
    return data1;
}


+(NSData* )G9X_criptOutDataWithData_A8P:(NSData* )data key:(NSString* )key {
    NSLog(@"G9X_criptOutDataWithData_A8P :data:%@",data);
    NSData *P2P_raw_N2S = [[NSData alloc] initWithBase64EncodedData:data options:NSDataBase64DecodingIgnoreUnknownCharacters];
    
    int P2P_cipherLength_N2S = (int)P2P_raw_N2S.length;
    UInt8 *P2P_cipher_N2S = malloc(P2P_cipherLength_N2S);
    [P2P_raw_N2S getBytes:P2P_cipher_N2S length:P2P_cipherLength_N2S];
    
    NSData *P2P_kData_N2S = [key dataUsingEncoding:NSUTF8StringEncoding];
    int P2P_keyLength_N2S = (int)P2P_kData_N2S.length;
    UInt8 *P2P_kBytes_N2S = malloc(P2P_kData_N2S.length);
    [P2P_kData_N2S getBytes:P2P_kBytes_N2S length:P2P_kData_N2S.length];
    
    UInt8 *P2P_decipher_N2S = malloc(P2P_cipherLength_N2S);
    [self G9X_departShoot_A8P:P2P_decipher_N2S cipher:P2P_cipher_N2S cipherLength:P2P_cipherLength_N2S key:P2P_kBytes_N2S keyLength:P2P_keyLength_N2S];
    
    free(P2P_cipher_N2S);
    free(P2P_kBytes_N2S);
    NSData *P2P_ret_N2S = [NSData dataWithBytes:P2P_decipher_N2S length:P2P_cipherLength_N2S];
    free(P2P_decipher_N2S);
    
    return P2P_ret_N2S;
}




//deviceId，即idfv
+(NSString* )G9X_deviceToolGetDeviceIDFV_A8P {
    NSString* P2P_idfvStr_N2S = [BJ7_KeyChainWrapper_C9S G9X_loadIDFVString_A8P];
   // NSString* P2P_idfvStr_N2S = @"";
    
    NSLog(@"deviceToolGetDeviceIDFV_1:%@",P2P_idfvStr_N2S);
//    [BJ7_KeyChainWrapper_C9S G9X_deleteIDFVString_A8P];
    if (![NSString G9X_isEmptyString_A8P:P2P_idfvStr_N2S]) {
        return P2P_idfvStr_N2S;
    }
    
//uid生成规则：idfv = [[UIDevice currentDevice] identifierForVendor].UUIDString;
//    md5str = md5(idfv); //16个字符
//    //添加校验位
//    key = [10, 6, 10, 3, 5, 8, 6, 4, 6, 7, 7, 8, 4, 5, 9, 4];
//    sum = 0;
//    for (int i = 0; i < 16; i++) {
//        sum += key[i] * md5str[i];
//    }
//    sum = sum % 255;
//    md5str = md5str + sum; //字符串拼接
//    base64str = base64_encode(md5str);
//    replacestr1 = str_replace(base64str, '+', '-');
//    replacestr2 = str_replace(base64str, '/', '_');
//    最终字符串 = 'a' + str_replace(base64str, '=', '');
    
    NSString* P2P_uuidStr_N2S = [[[UIDevice currentDevice] identifierForVendor] UUIDString];
    NSDictionary *dict = [[NSBundle mainBundle] infoDictionary];
    NSString *P2P_appid_N2S = [BJ7_DeviceTool_C9S G9X_deviceToolGetAppId_A8P];;
    NSString *P2P_uuidWithAppid_N2S = [NSString stringWithFormat:@"%@%@", P2P_uuidStr_N2S, P2P_appid_N2S];
    const char *P2P_input_N2S = [P2P_uuidWithAppid_N2S UTF8String];
    unsigned char P2P_result_N2S[CC_MD5_DIGEST_LENGTH + 1];
    CC_MD5(P2P_input_N2S, (CC_LONG)strlen(P2P_input_N2S), P2P_result_N2S);
    
    NSInteger P2P_sumInt_N2S = 0;
    NSArray* P2P_keyArr_N2S = @[@(10), @(6), @(10), @(3), @(5), @(8), @(6), @(4), @(6), @(7), @(7), @(8), @(4), @(5), @(9), @(4)];
    for (NSInteger i = 0; i < CC_MD5_DIGEST_LENGTH; i++) {
        NSInteger P2P_keyInteger_N2S = [[P2P_keyArr_N2S objectAtIndex:i] integerValue];
        P2P_sumInt_N2S += P2P_keyInteger_N2S * P2P_result_N2S[i];
    }
    P2P_result_N2S[CC_MD5_DIGEST_LENGTH] = P2P_sumInt_N2S % 255;
    NSData *P2P_ccData_N2S = [NSData dataWithBytes:P2P_result_N2S length:CC_MD5_DIGEST_LENGTH + 1];
    
    NSString* P2P_base64Str_N2S = [P2P_ccData_N2S base64EncodedStringWithOptions:0];
    P2P_base64Str_N2S = [P2P_base64Str_N2S stringByReplacingOccurrencesOfString:@"+" withString:@"-"];
    P2P_base64Str_N2S = [P2P_base64Str_N2S stringByReplacingOccurrencesOfString:@"/" withString:@"_"];
    P2P_base64Str_N2S = [P2P_base64Str_N2S stringByReplacingOccurrencesOfString:@"=" withString:@""];
    P2P_idfvStr_N2S = [@"a" stringByAppendingString:P2P_base64Str_N2S];
    
    //保存到keyChain中
    [BJ7_KeyChainWrapper_C9S G9X_saveIDFVString_A8P:P2P_idfvStr_N2S];
    
    NSLog(@"deviceToolGetDeviceIDFV_2:%@",P2P_idfvStr_N2S);
    return P2P_idfvStr_N2S;
}


/// 获取plist文件信息
/// - Parameter plistKey: key
+ (NSString *)plistInfoWithKey:(NSString *)plistKey {
    
    if(plistKey == nil || plistKey.length <= 0){
        return @"";
    }
    NSDictionary *infoDictionary = [[NSBundle mainBundle] infoDictionary];
    NSString *plistInfo = [infoDictionary objectForKey:plistKey];
    return plistInfo ?: @"";
}

//appId
+(NSString* )G9X_deviceToolGetAppId_A8P {
    
    NSString *appId = [self plistInfoWithKey:@"qx_report_sdk_appid"];
    
    return appId;
}


+(NSString* )G9X_deviceToolGetAppSecrect_A8P{
    NSString *appSecrect = [self plistInfoWithKey:@"qx_report_sdk_appsecrect"];
    return appSecrect;
}


+(NSString* )G9X_deviceTool_GetSubPackageId_A8P{
    NSString *subId = [self plistInfoWithKey:@"qx_report_sdk_subpackageid"];
    return subId;
}

//idfa
+(NSString* )G9X_deviceToolGetDeviceIDFA_A8P {
    if ([[ASIdentifierManager sharedManager] isAdvertisingTrackingEnabled]) {
        NSString* P2P_idfaStr_N2S = [[[ASIdentifierManager sharedManager] advertisingIdentifier] UUIDString];
        return P2P_idfaStr_N2S;
    }
    NSString* P2P_idfaStr_N2S = [[[ASIdentifierManager sharedManager] advertisingIdentifier] UUIDString];
    return P2P_idfaStr_N2S;
}


// 获取app版本号
+ (NSString* )G9X_deviceToolGetAppVersion_A8P {
    NSString *appVersion = [self plistInfoWithKey:@"CFBundleShortVersionString"];
    
    return appVersion;
}


//设备型号，例如iPhone6，iPhone6S等
+(NSString* )G9X_deviceToolGetDeviceModel_A8P {
    struct utsname P2P_systemInfo_N2S;
    uname(&P2P_systemInfo_N2S);
    NSString* P2P_deviceModel_N2S = [NSString stringWithCString:P2P_systemInfo_N2S.machine encoding:NSUTF8StringEncoding];
    
    return P2P_deviceModel_N2S;
}


@end
