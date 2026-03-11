//
//  GCHotChatGfitViewModel.m
//  Pods
//
//  Created by HuanZheng on 2022/4/14.
//

#import "QX9_GCHotChatGiftViewModel_MY7.h"
#import <GCPublic/GCPublic.h>

@implementation QX9_GCHotChatGiftViewModel_MY7

#pragma mark - Getter

- (NSString *)showText {
    if (self.isActivated) {
        return @"已唤醒";
    }
    return @"添加礼物唤醒";
}

@end

@implementation GCShiwuGiftModel

#pragma mark - Getter

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"rId" : @"id"};
}

//-(NSString *)remark{
//    return @"11111";
//}

@end

