//
//  GCChatSquareModel.m
//  AFBrowser
//
//  Created by Yufei on 2022/2/9.
//

#import "QX9_GCChatSquareModel_MY7.h"

@implementation QX9_GCChatSquareModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"items" : [GCChatSquareItem class],
    };
}

@end

@implementation GCChatSquareItem

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"family" : [GCFamilyModel class],
    };
}

@end
