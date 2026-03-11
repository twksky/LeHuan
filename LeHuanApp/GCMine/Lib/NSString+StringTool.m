//
//  NSString+StringTool.m
//  IQD_Framework
//
//  Created by 蒋宽 on 2019/3/14.
//  Copyright © 2019 fengteng. All rights reserved.
//

#import "NSString+StringTool.h"
#import <CommonCrypto/CommonCrypto.h>

@implementation NSString (StringTool)

//判断NSString是否为空
+(BOOL)G9X_isEmptyString_A8P:(NSString *)string {
    if ([string isKindOfClass:[NSNull class]]) {
        return YES;
    }
    if (string) {
        if (![string isKindOfClass:[NSString class]]) {
#ifdef DEBUG
            NSLog(@"不是字符串类型");
#endif
            return YES;
        }
        NSString *P2P_tempStr_N2S = [string stringByReplacingOccurrencesOfString:@" " withString:@""];
        return [P2P_tempStr_N2S isEqualToString:@""];
    }
    return YES;
}


//md5 32位小写
-(NSString* )G9X_md5Lower32Length_A8P {
    
    const char *P2P_input_N2S = [self UTF8String];
    unsigned char P2P_result_N2S[CC_MD5_DIGEST_LENGTH];
    CC_MD5(P2P_input_N2S, (CC_LONG)strlen(P2P_input_N2S), P2P_result_N2S);
    
    NSMutableString *P2P_digest_N2S = [NSMutableString stringWithCapacity:CC_MD5_DIGEST_LENGTH * 2];
    for (NSInteger i = 0; i < CC_MD5_DIGEST_LENGTH; i++) {
        [P2P_digest_N2S appendFormat:@"%02x", P2P_result_N2S[i]];
    }
    
    return [P2P_digest_N2S lowercaseString];
}

//md5 16位
-(NSString* )G9X_md5Lower16Length_A8P {
    NSString* P2P_md5Str_N2S = [self G9X_md5Lower32Length_A8P];
    if (P2P_md5Str_N2S.length == 32) {
        return [P2P_md5Str_N2S substringWithRange:NSMakeRange(8, 16)];;
    }
    return nil;
}

//base64编码
-(NSString* )G9X_base64EncodeString_A8P {
    //1、先转换成二进制数据
    NSData *P2P_resultData_N2S =[self dataUsingEncoding:NSUTF8StringEncoding];
    //2、对二进制数据进行base64编码，完成后返回字符串
    return [P2P_resultData_N2S base64EncodedStringWithOptions:0];
}




//将jsonString转换成dictionary
+(NSDictionary* )G9X_StringTool_DictionaryWithJsonString_A8P:(NSString* )jsonString {
    if (jsonString == nil) {
        return nil;
    }
    NSData* P2P_jsonData_N2S = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
    NSError* P2P_error_N2S = nil;
    NSDictionary* P2P_dic_N2S = [NSJSONSerialization JSONObjectWithData:P2P_jsonData_N2S options:NSJSONReadingMutableContainers error:&P2P_error_N2S];
    if (P2P_error_N2S) {
        return nil;
    }
    return P2P_dic_N2S;
}

//将dictionary转换成jsonString
+(NSString *)G9X_StringTool_JsonStringWithDictionary_A8P:(NSDictionary *)dic {
    NSError *P2P_error_N2S;
    
    NSData *P2P_jsonData_N2S = [NSJSONSerialization dataWithJSONObject:dic options:NSJSONWritingPrettyPrinted error:&P2P_error_N2S];
    if (!P2P_jsonData_N2S) {
        NSLog(@"%@",P2P_error_N2S);
        return nil;
    }
    
    NSString* P2P_jsonString_N2S = [[NSString alloc]initWithData:P2P_jsonData_N2S encoding:NSUTF8StringEncoding];
    
    return P2P_jsonString_N2S;
}


//将nsarray转换成jsonString
+(NSString *)G9X_StringTool_JsonStringWithArray_A8P:(NSArray *)arr {
    if (arr && 0 != arr.count) {
        // NSJSONWritingOptions 是"NSJSONWritingPrettyPrinted"的话有换位符\n;是"0"的话没有换位符\n。
        NSData *P2P_jsonData_N2S = [NSJSONSerialization dataWithJSONObject:arr options:0 error:nil];
        NSString *P2P_jsonString_N2S = [[NSString alloc] initWithData:P2P_jsonData_N2S encoding:NSUTF8StringEncoding];
        return P2P_jsonString_N2S;
    }
    return nil;
}





@end
