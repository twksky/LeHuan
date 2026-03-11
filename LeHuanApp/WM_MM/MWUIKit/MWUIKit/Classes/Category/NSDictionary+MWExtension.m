//
//  NSDictionary+MWExtension.m
//  MWUIKit
//
//  Created by apple on 2022/1/26.
//

#import "NSDictionary+MWExtension.h"

@implementation NSDictionary (MWExtension)

/// 字典转Json
- (NSString *)dictionaryToJsonString {
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:self options:0 error:NULL];
    return [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
}

/// Json转字典
+ (NSDictionary *)dictionaryWithJson:(id)json deleteSpecialChar:(BOOL)del {
    if (!json || json == (id)kCFNull) return nil;
    if ([json isKindOfClass:NSDictionary.class]) return json;
    NSData *jsonData = nil;
    if ([json isKindOfClass:NSString.class]) {
        if (del) {
            NSString *str = [(NSString *)json stringByReplacingOccurrencesOfString:@"\r" withString:@""];
            str = [str stringByReplacingOccurrencesOfString:@"\n" withString:@""];
            str = [str stringByReplacingOccurrencesOfString:@"\t" withString:@""];
//            str = [str stringByReplacingOccurrencesOfString:@" "  withString:@""];
            jsonData = [str dataUsingEncoding:NSUTF8StringEncoding];
        } else {
            jsonData = [(NSString *)json dataUsingEncoding : NSUTF8StringEncoding];
        }
    } else if ([json isKindOfClass:NSData.class]) {
        jsonData = json;
    }
    if (jsonData) {
        NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:jsonData options:kNilOptions error:NULL];
        if ([dic isKindOfClass:NSDictionary.class]) return dic;
    }
    return nil;
}

@end
