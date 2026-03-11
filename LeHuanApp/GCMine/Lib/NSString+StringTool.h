//
//  NSString+StringTool.h
//  IQD_Framework
//
//  Created by 蒋宽 on 2019/3/14.
//  Copyright © 2019 fengteng. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSString (StringTool)

//判断NSString是否为空
+(BOOL )G9X_isEmptyString_A8P:(NSString* )string;

//md5 32位小写
-(NSString* )G9X_md5Lower32Length_A8P;

//md5 16位小写
-(NSString* )G9X_md5Lower16Length_A8P;

//base64编码
-(NSString* )G9X_base64EncodeString_A8P;



//将jsonString转换成dictionary
+(NSDictionary* )G9X_StringTool_DictionaryWithJsonString_A8P:(NSString* )jsonString;

//将dictionary转换成jsonString
+(NSString *)G9X_StringTool_JsonStringWithDictionary_A8P:(NSDictionary *)dic;

//将nsarray转换成jsonString
+(NSString *)G9X_StringTool_JsonStringWithArray_A8P:(NSArray *)arr;


-(NSString* )G9X_md5Lower32Length_A8P;

@end

NS_ASSUME_NONNULL_END
