//
//  GCHotChatCompondModel.m
//  Pods
//
//  Created by HuanZheng on 2022/4/13.
//

#import "QX9_GCHotChatCompondModel_MY7.h"
#import <GCPublic/GCPublic.h>

@implementation QX9_GCHotChatCompondModel_MY7

@end

@implementation GCHotChatCompondConfigModel

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath(GCHotChatCompondConfigModel.new, energyGiftConfig) : [QX9_GCHotChatCompondModel_MY7 class],
    };
}

@end

@implementation GCHotChatAddGiftModel

@end

@implementation GCHotChatCompondSuccessModel

@end

@implementation GCHotChatAddedGiftsModel
+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath(GCHotChatAddedGiftsModel.new, gift) : [GCHotChatAddGiftModel class],
    };
}
@end
