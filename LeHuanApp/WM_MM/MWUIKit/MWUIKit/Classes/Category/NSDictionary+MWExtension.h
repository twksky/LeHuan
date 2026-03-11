//
//  NSDictionary+MWExtension.h
//  MWUIKit
//
//  Created by apple on 2022/1/26.
//

#import <Foundation/Foundation.h>

@interface NSDictionary (MWExtension)

/// 字典转Json
- (NSString *)dictionaryToJsonString;


/// Json转字典
/// @param json json
/// @param del 是否删除特殊字符 （空格、换行）
+ (NSDictionary *)dictionaryWithJson:(id)json deleteSpecialChar:(BOOL)del;

@end


